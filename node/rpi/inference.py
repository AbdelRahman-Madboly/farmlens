"""
FarmLens Inference Engine
==========================
AI_MODE = "mock"      -> random-walk disease score, no model file needed (default)
AI_MODE = "heuristic" -> real-frame OpenCV HSV/Lab leaf analysis (<30 ms)
AI_MODE = "tflite"    -> TFLite image classifier at MODEL_PATH (falls back to mock)
AI_MODE = "auto"      -> TFLite if available, else OpenCV heuristic (prototype mode)

run(frame_rgb) returns (detection_class, cv, latency_ms) where `cv` is the
visual disease score in [0, 1] that fusion.compute() expects:
  - top class is a disease  -> cv = probability of that class
  - top class is healthy    -> cv = 1 - probability of that class
  - top probability below CONFIDENCE_THRESHOLD -> ("none", 0.0)
"""
import json
import logging
import os
import random
import time

import numpy as np

from config import (
    AI_INPUT_NORM,
    AI_MODE,
    CONFIDENCE_THRESHOLD,
    DISEASE_CLASSES,
    HEALTHY_CLASS,
    HEURISTIC_CLASSES,
    LABELS_PATH,
    MODEL_PATH,
    NO_DETECTION,
)

log = logging.getLogger("farmlens.inference")

MODE_MOCK = "mock"
MODE_HEURISTIC = "heuristic"
MODE_TFLITE = "tflite"
MODE_AUTO = "auto"


def is_healthy(cls: str) -> bool:
    return "healthy" in cls.lower()


# Labels the mock may report when its score crosses the disease threshold
MOCK_DISEASE_CLASSES = [c for c in DISEASE_CLASSES if not is_healthy(c)]
MOCK_DISEASE_THRESHOLD = 0.60


def load_interpreter_class():
    """Return a TFLite Interpreter class, or None if no runtime is installed."""
    try:
        from ai_edge_litert.interpreter import Interpreter
        return Interpreter
    except ImportError:
        pass
    try:
        from tflite_runtime.interpreter import Interpreter
        return Interpreter
    except ImportError:
        pass
    try:
        import tensorflow as tf
        return tf.lite.Interpreter
    except ImportError:
        return None


def load_labels(path: str) -> list[str]:
    """Load class labels from a labels.txt file (supports optional index prefix)."""
    labels: list[str] = []
    with open(path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(maxsplit=1)
            if len(parts) == 2 and parts[0].rstrip(":").isdigit():
                labels.append(parts[1].strip())
            else:
                labels.append(line)
    return labels


def _softmax(x: np.ndarray) -> np.ndarray:
    e = np.exp(x - np.max(x))
    return e / e.sum()


class InferenceEngine:
    """
    Unified inference interface.
    run(frame_rgb) -> (detection_class: str, cv: float, latency_ms: float)
    """

    def __init__(
        self,
        mode: str | None = None,
        model_path: str | None = None,
        labels: list[str] | None = None,
        labels_path: str | None = None,
        seed: int | None = None,
        input_norm: str | None = None,
    ):
        self._requested = (mode or AI_MODE).lower()
        self._model_path = model_path or MODEL_PATH
        self._labels = self._resolve_labels(labels, labels_path)
        self._input_norm = (input_norm or self._resolve_meta_norm() or AI_INPUT_NORM).lower()
        self._rng = random.Random(seed)
        self._interpreter = None
        self._cv_state = 0.35
        self._heuristic_ema: float | None = None
        self._cycle = 0
        self._mode = MODE_MOCK
        self.fallback_reason = ""
        self._last_top_predictions: list[dict] = []
        self._last_metrics: dict = {}

        if self._requested == MODE_TFLITE:
            self._load_tflite(fallback_mode=MODE_MOCK)
        elif self._requested in (MODE_AUTO, "prototype"):
            self._load_tflite(fallback_mode=MODE_HEURISTIC)
        elif self._requested == MODE_HEURISTIC:
            self._mode = MODE_HEURISTIC
        elif self._requested != MODE_MOCK:
            self._fallback(f"unknown AI_MODE {self._requested!r}", target=MODE_MOCK)
        log.info("Inference engine: %s MODE", self._mode.upper())

    def _resolve_labels(
        self, labels: list[str] | None, labels_path: str | None
    ) -> list[str]:
        if labels is not None:
            return list(labels)
        candidates = []
        if labels_path:
            candidates.append(labels_path)
        sibling = os.path.join(os.path.dirname(self._model_path), "labels.txt")
        candidates.append(sibling)
        if os.path.abspath(self._model_path) == os.path.abspath(MODEL_PATH):
            candidates.append(LABELS_PATH)
        for cand in candidates:
            if cand and os.path.isfile(cand):
                loaded = load_labels(cand)
                if loaded:
                    log.info("Loaded %d class labels from %s", len(loaded), cand)
                    return loaded
        return list(DISEASE_CLASSES)

    def _resolve_meta_norm(self) -> str | None:
        meta_path = os.path.join(os.path.dirname(self._model_path), "model_meta.json")
        if os.path.isfile(meta_path):
            try:
                with open(meta_path, "r", encoding="utf-8") as f:
                    meta = json.load(f)
                norm = meta.get("input_norm")
                if isinstance(norm, str) and norm.lower() in ("auto", "0_1", "-1_1"):
                    return norm.lower()
            except Exception as e:
                log.warning("Could not read model_meta.json: %s", e)
        return None

    # ── Setup ────────────────────────────────────────────────────────────────

    def _fallback(self, reason: str, target: str = MODE_MOCK):
        self.fallback_reason = reason
        self._mode = target
        self._interpreter = None
        log.warning("%s; using %s inference", reason, target)

    def _load_tflite(self, fallback_mode: str = MODE_MOCK):
        if not os.path.isfile(self._model_path):
            return self._fallback(
                f"model file not found: {self._model_path}", target=fallback_mode
            )
        interpreter_cls = load_interpreter_class()
        if interpreter_cls is None:
            return self._fallback("no TFLite runtime installed", target=fallback_mode)
        try:
            interp = interpreter_cls(model_path=self._model_path)
            interp.allocate_tensors()
        except Exception as e:
            return self._fallback(f"failed to load model: {e}", target=fallback_mode)

        inp = interp.get_input_details()[0]
        out = interp.get_output_details()[0]
        if len(inp["shape"]) != 4 or inp["shape"][3] != 3:
            return self._fallback(
                f"expected input [1,H,W,3], got {list(inp['shape'])}",
                target=fallback_mode,
            )
        if len(out["shape"]) != 2 or out["shape"][0] != 1:
            return self._fallback(
                f"expected output [1,N], got {list(out['shape'])}",
                target=fallback_mode,
            )
        if out["shape"][1] != len(self._labels):
            log.warning(
                "model has %d outputs but %d labels are configured",
                out["shape"][1], len(self._labels),
            )

        self._interpreter = interp
        self._input = inp
        self._output = out
        self._mode = MODE_TFLITE
        log.info("TFLite model loaded: %s", self._model_path)

    # ── Public ───────────────────────────────────────────────────────────────

    def mode(self) -> str:
        return self._mode

    def requested_mode(self) -> str:
        return self._requested

    def labels(self) -> list[str]:
        return list(self._labels)

    def top_predictions(self) -> list[dict]:
        return [dict(p) for p in self._last_top_predictions]

    def last_metrics(self) -> dict:
        return dict(self._last_metrics)

    def run(self, frame_rgb: np.ndarray, smooth: bool = True) -> tuple[str, float, float]:
        if self._mode == MODE_TFLITE and self._interpreter is not None:
            return self._run_tflite(frame_rgb)
        if self._mode == MODE_HEURISTIC:
            return self._run_heuristic(frame_rgb, smooth=smooth)
        return self._run_mock()

    # ── Mock ─────────────────────────────────────────────────────────────────

    def _run_mock(self) -> tuple[str, float, float]:
        self._cycle += 1
        self._cv_state = max(
            0.10,
            min(0.95, self._cv_state + self._rng.uniform(-0.07, 0.07)),
        )
        cv = round(self._cv_state, 3)
        if cv > MOCK_DISEASE_THRESHOLD:
            cls = MOCK_DISEASE_CLASSES[(self._cycle - 1) % len(MOCK_DISEASE_CLASSES)]
            primary_prob = cv
        else:
            cls = HEALTHY_CLASS
            primary_prob = round(1.0 - cv, 3)

        rem = max(0.0, 1.0 - primary_prob)
        alt1 = MOCK_DISEASE_CLASSES[self._cycle % len(MOCK_DISEASE_CLASSES)]
        alt2 = MOCK_DISEASE_CLASSES[(self._cycle + 1) % len(MOCK_DISEASE_CLASSES)]
        if alt1 == cls:
            alt1 = HEALTHY_CLASS
        if alt2 == cls or alt2 == alt1:
            alt2 = "Tomato_Early_blight" if cls != "Tomato_Early_blight" else "Tomato_Leaf_Mold"
        self._last_top_predictions = [
            {"class": cls, "prob": round(primary_prob, 3)},
            {"class": alt1, "prob": round(rem * 0.65, 3)},
            {"class": alt2, "prob": round(rem * 0.35, 3)},
        ]
        self._last_metrics = {}
        return cls, cv, 0.0

    # ── OpenCV Heuristic (HSV + Lab) ─────────────────────────────────────────

    def _run_heuristic(
        self, frame_rgb: np.ndarray, smooth: bool = True
    ) -> tuple[str, float, float]:
        import cv2

        if frame_rgb is None or frame_rgb.ndim != 3 or frame_rgb.shape[2] != 3:
            self._last_top_predictions = []
            self._last_metrics = {}
            return NO_DETECTION, 0.0, 0.0

        t0 = time.perf_counter()
        small = cv2.resize(frame_rgb, (224, 224), interpolation=cv2.INTER_AREA)
        hsv = cv2.cvtColor(small, cv2.COLOR_RGB2HSV)
        lab = cv2.cvtColor(small, cv2.COLOR_RGB2Lab)
        gray = cv2.cvtColor(small, cv2.COLOR_RGB2GRAY)

        H = hsv[:, :, 0]
        S = hsv[:, :, 1]
        V = hsv[:, :, 2]
        L = lab[:, :, 0]

        brightness = float(np.mean(V)) / 255.0
        blur_var = float(cv2.Laplacian(gray, cv2.CV_64F).var())
        blur_score = min(1.0, blur_var / 150.0)

        green_mask = (H >= 35) & (H <= 85) & (S >= 40) & (V >= 55)
        yellow_mask = (H >= 20) & (H <= 34) & (S >= 55) & (V >= 70)
        necrotic_mask = ((H <= 19) | (H >= 160)) & (S >= 45) & (V >= 20) & (V <= 210)

        foliage = (green_mask | yellow_mask | necrotic_mask).astype(np.uint8) * 255
        if cv2.countNonZero(foliage) < int(0.02 * small.shape[0] * small.shape[1]):
            # Retry dim-light green threshold before concluding no leaf is visible
            green_mask = (H >= 35) & (H <= 85) & (S >= 40) & (V >= 30)
            foliage = (green_mask | yellow_mask | necrotic_mask).astype(np.uint8) * 255

        kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7))
        closed = cv2.morphologyEx(foliage, cv2.MORPH_CLOSE, kernel)
        contours, _ = cv2.findContours(closed, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)

        total_px = small.shape[0] * small.shape[1]
        if not contours:
            latency_ms = round((time.perf_counter() - t0) * 1000, 1)
            self._last_top_predictions = []
            self._last_metrics = {
                "leaf_coverage": 0.0,
                "green_ratio": 0.0,
                "yellow_ratio": 0.0,
                "necrotic_ratio": 0.0,
                "spot_ratio": 0.0,
                "brightness": round(brightness, 3),
                "blur_score": round(blur_score, 3),
            }
            return NO_DETECTION, 0.0, latency_ms

        largest_area = max(cv2.contourArea(c) for c in contours)
        if largest_area < 0.02 * total_px:
            latency_ms = round((time.perf_counter() - t0) * 1000, 1)
            self._last_top_predictions = []
            self._last_metrics = {
                "leaf_coverage": round(largest_area / total_px, 3),
                "green_ratio": 0.0,
                "yellow_ratio": 0.0,
                "necrotic_ratio": 0.0,
                "spot_ratio": 0.0,
                "brightness": round(brightness, 3),
                "blur_score": round(blur_score, 3),
            }
            return NO_DETECTION, 0.0, latency_ms

        leaf_mask = np.zeros(small.shape[:2], dtype=np.uint8)
        kept = [c for c in contours if cv2.contourArea(c) >= 0.15 * largest_area]
        cv2.drawContours(leaf_mask, kept, -1, 255, thickness=cv2.FILLED)
        leaf_bool = leaf_mask > 0
        leaf_pixels = max(1, int(np.count_nonzero(leaf_bool)))

        green_px = int(np.count_nonzero(green_mask & leaf_bool))
        yellow_px = int(np.count_nonzero(yellow_mask & leaf_bool))
        necrotic_px = int(np.count_nonzero(necrotic_mask & leaf_bool))
        dark_spot_mask = leaf_bool & (~green_mask) & (~yellow_mask) & ((V < 85) | (L < 95))
        spot_px = int(np.count_nonzero(dark_spot_mask))

        green_ratio = green_px / leaf_pixels
        yellow_ratio = yellow_px / leaf_pixels
        necrotic_ratio = necrotic_px / leaf_pixels
        spot_ratio = spot_px / leaf_pixels

        unhealthy_ratio = max(0.0, 1.0 - green_ratio)
        symptom_boost = min(
            1.0,
            0.85 * yellow_ratio + 1.6 * necrotic_ratio + 1.8 * spot_ratio,
        )
        raw_cv = max(0.03, min(0.96, 0.45 * unhealthy_ratio + 0.55 * symptom_boost))

        if smooth:
            if self._heuristic_ema is None:
                self._heuristic_ema = raw_cv
            else:
                self._heuristic_ema = 0.65 * raw_cv + 0.35 * self._heuristic_ema
            cv = round(max(0.0, min(1.0, self._heuristic_ema)), 3)
        else:
            cv = round(raw_cv, 3)

        # Class scores across HEURISTIC_CLASSES
        scores = {
            "Leaf_healthy": max(
                0.01,
                green_ratio * (1.0 - min(0.95, spot_ratio * 2.0 + necrotic_ratio * 1.5)),
            ),
            "Leaf_chlorosis": max(0.01, yellow_ratio * 1.25),
            "Leaf_necrosis": max(0.01, necrotic_ratio * 1.55),
            "Leaf_spot_blight": max(0.01, spot_ratio * 1.80),
        }
        if cv < 0.25:
            cls = "Leaf_healthy"
            scores["Leaf_healthy"] = max(scores["Leaf_healthy"], 1.0 - cv)
        else:
            disease_keys = [k for k in HEURISTIC_CLASSES if k != "Leaf_healthy"]
            cls = max(disease_keys, key=lambda k: scores[k])
            scores[cls] = max(scores[cls], cv)

        total_score = sum(scores.values()) or 1.0
        sorted_preds = sorted(
            (
                {"class": k, "prob": round(v / total_score, 3)}
                for k, v in scores.items()
            ),
            key=lambda item: (-item["prob"], item["class"]),
        )
        # Keep chosen class first in top_predictions when consistent
        if sorted_preds[0]["class"] != cls:
            sorted_preds = sorted(
                sorted_preds,
                key=lambda item: (item["class"] != cls, -item["prob"]),
            )
        self._last_top_predictions = sorted_preds[:3]
        self._last_metrics = {
            "leaf_coverage": round(leaf_pixels / total_px, 3),
            "green_ratio": round(green_ratio, 3),
            "yellow_ratio": round(yellow_ratio, 3),
            "necrotic_ratio": round(necrotic_ratio, 3),
            "spot_ratio": round(spot_ratio, 3),
            "brightness": round(brightness, 3),
            "blur_score": round(blur_score, 3),
        }
        latency_ms = round((time.perf_counter() - t0) * 1000, 1)
        return cls, cv, latency_ms

    # ── TFLite ───────────────────────────────────────────────────────────────

    def _effective_input_norm(self) -> str:
        if self._input_norm in ("0_1", "-1_1"):
            return self._input_norm
        dtype = self._input["dtype"]
        scale, zero = self._input.get("quantization", (0.0, 0))
        if dtype == np.uint8 and scale and zero >= 64:
            return "-1_1"
        if dtype == np.int8 and scale and abs(zero) < 32 and scale > 0.006:
            return "-1_1"
        return "0_1"

    def _prepare_input(self, frame_rgb: np.ndarray) -> np.ndarray:
        import cv2

        h, w = int(self._input["shape"][1]), int(self._input["shape"][2])
        resized = cv2.resize(frame_rgb, (w, h))
        norm = self._effective_input_norm()
        img = (
            resized.astype(np.float32) / 127.5 - 1.0
            if norm == "-1_1"
            else resized.astype(np.float32) / 255.0
        )
        dtype = self._input["dtype"]
        if dtype == np.float32:
            data = img
        else:
            scale, zero = self._input.get("quantization", (0.0, 0))
            if scale:
                data = np.round(img / scale + zero)
            else:
                data = resized.astype(np.float32)
            info = np.iinfo(dtype)
            data = np.clip(data, info.min, info.max).astype(dtype)
        return data[np.newaxis]

    def _read_probabilities(self) -> np.ndarray:
        raw = self._interpreter.get_tensor(self._output["index"])[0]
        out = raw.astype(np.float32)
        if self._output["dtype"] != np.float32:
            scale, zero = self._output.get("quantization", (0.0, 0))
            if scale:
                out = (out - zero) * scale
        if out.min() < 0 or abs(float(out.sum()) - 1.0) > 0.05:
            out = _softmax(out)
        return out

    def _run_tflite(self, frame_rgb: np.ndarray) -> tuple[str, float, float]:
        t0 = time.perf_counter()
        try:
            self._interpreter.set_tensor(
                self._input["index"], self._prepare_input(frame_rgb)
            )
            self._interpreter.invoke()
            probs = self._read_probabilities()
        except Exception as e:
            log.error("TFLite inference error: %s", e)
            self._last_top_predictions = []
            return NO_DETECTION, 0.0, 0.0

        latency_ms = round((time.perf_counter() - t0) * 1000, 1)
        valid_count = min(len(probs), len(self._labels))
        if valid_count == 0:
            self._last_top_predictions = []
            return NO_DETECTION, 0.0, latency_ms

        top_indices = np.argsort(probs[:valid_count])[::-1][:3]
        self._last_top_predictions = [
            {"class": self._labels[int(idx)], "prob": round(float(probs[int(idx)]), 3)}
            for idx in top_indices
        ]
        self._last_metrics = {}

        best = int(np.argmax(probs))
        p = float(probs[best])
        if p < CONFIDENCE_THRESHOLD or best >= len(self._labels):
            return NO_DETECTION, 0.0, latency_ms
        cls = self._labels[best]
        cv = (1.0 - p) if is_healthy(cls) else p
        return cls, round(cv, 3), latency_ms
