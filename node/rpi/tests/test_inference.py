import os

import numpy as np
import pytest

import inference
from config import DISEASE_CLASSES, HEALTHY_CLASS
from inference import InferenceEngine, is_healthy

FIXTURE_MODEL = os.path.join(os.path.dirname(__file__), "fixtures", "dummy_classifier.tflite")
FRAME = np.zeros((480, 640, 3), dtype=np.uint8)


# ── Mock mode ────────────────────────────────────────────────────────────────

def test_default_mode_is_mock():
    engine = InferenceEngine()
    assert engine.mode() == "mock"
    assert engine.fallback_reason == ""


def test_mock_is_deterministic_with_seed():
    e1, e2 = InferenceEngine(seed=7), InferenceEngine(seed=7)
    assert [e1.run(FRAME) for _ in range(20)] == [e2.run(FRAME) for _ in range(20)]


def test_mock_scores_and_labels_are_consistent():
    engine = InferenceEngine(seed=3)
    for _ in range(500):
        cls, cv, latency = engine.run(FRAME)
        assert 0.10 <= cv <= 0.95
        assert latency == 0.0
        if cv > inference.MOCK_DISEASE_THRESHOLD:
            assert not is_healthy(cls), "mock must not raise a high score on a healthy label"
        else:
            assert cls == HEALTHY_CLASS


# ── Fallbacks when no model is available ─────────────────────────────────────

def test_tflite_without_model_file_falls_back(tmp_path):
    engine = InferenceEngine(mode="tflite", model_path=str(tmp_path / "nope.tflite"))
    assert engine.mode() == "mock"
    assert engine.requested_mode() == "tflite"
    assert "not found" in engine.fallback_reason
    cls, cv, _ = engine.run(FRAME)
    assert isinstance(cls, str) and 0 <= cv <= 1


def test_tflite_without_runtime_falls_back(tmp_path, monkeypatch):
    model = tmp_path / "m.tflite"
    model.write_bytes(b"not a model")
    monkeypatch.setattr(inference, "load_interpreter_class", lambda: None)
    engine = InferenceEngine(mode="tflite", model_path=str(model))
    assert engine.mode() == "mock"
    assert "runtime" in engine.fallback_reason


def test_corrupt_model_falls_back(tmp_path):
    if inference.load_interpreter_class() is None:
        pytest.skip("no TFLite runtime installed")
    model = tmp_path / "m.tflite"
    model.write_bytes(b"\x00" * 64)
    engine = InferenceEngine(mode="tflite", model_path=str(model))
    assert engine.mode() == "mock"
    assert "failed to load" in engine.fallback_reason


def test_unknown_mode_falls_back():
    engine = InferenceEngine(mode="gpu")
    assert engine.mode() == "mock"
    assert "unknown" in engine.fallback_reason


# ── TFLite path logic, with a fake interpreter ───────────────────────────────

class FakeInterpreter:
    """Stands in for a TFLite Interpreter so the post-processing can be tested
    without a runtime. `probs` is what the model 'outputs'."""
    probs = None
    out_shape = None

    def __init__(self, model_path):
        self.model_path = model_path
        n = len(DISEASE_CLASSES)
        self._out_shape = self.out_shape or [1, n]
        self.last_input = None

    def allocate_tensors(self):
        pass

    def get_input_details(self):
        return [{"index": 0, "shape": np.array([1, 32, 32, 3]), "dtype": np.float32,
                 "quantization": (0.0, 0)}]

    def get_output_details(self):
        return [{"index": 1, "shape": np.array(self._out_shape), "dtype": np.float32,
                 "quantization": (0.0, 0)}]

    def set_tensor(self, index, value):
        self.last_input = value

    def invoke(self):
        assert self.last_input.shape == (1, 32, 32, 3)
        assert 0.0 <= self.last_input.min() and self.last_input.max() <= 1.0

    def get_tensor(self, index):
        return np.array([type(self).probs], dtype=np.float32)


def _engine_with(monkeypatch, tmp_path, probs, out_shape=None):
    model = tmp_path / "fake.tflite"
    model.write_bytes(b"fake")
    FakeInterpreter.probs = probs
    FakeInterpreter.out_shape = out_shape
    monkeypatch.setattr(inference, "load_interpreter_class", lambda: FakeInterpreter)
    return InferenceEngine(mode="tflite", model_path=str(model))


def _one_hot(idx, p):
    n = len(DISEASE_CLASSES)
    probs = np.full(n, (1 - p) / (n - 1), dtype=np.float32)
    probs[idx] = p
    return probs


def test_disease_class_score_is_its_probability(monkeypatch, tmp_path):
    idx = DISEASE_CLASSES.index("Tomato_Late_blight")
    engine = _engine_with(monkeypatch, tmp_path, _one_hot(idx, 0.8))
    assert engine.mode() == "tflite"
    cls, cv, latency = engine.run(FRAME)
    assert cls == "Tomato_Late_blight"
    assert cv == pytest.approx(0.8, abs=1e-3)
    assert latency >= 0


def test_confident_healthy_gives_low_score(monkeypatch, tmp_path):
    idx = DISEASE_CLASSES.index("Tomato_healthy")
    engine = _engine_with(monkeypatch, tmp_path, _one_hot(idx, 0.9))
    cls, cv, _ = engine.run(FRAME)
    assert cls == "Tomato_healthy"
    assert cv == pytest.approx(0.1, abs=1e-3)


def test_low_confidence_is_no_detection(monkeypatch, tmp_path):
    n = len(DISEASE_CLASSES)
    engine = _engine_with(monkeypatch, tmp_path, np.full(n, 1.0 / n, dtype=np.float32))
    assert engine.run(FRAME)[:2] == ("none", 0.0)


def test_logits_are_softmaxed(monkeypatch, tmp_path):
    logits = np.zeros(len(DISEASE_CLASSES), dtype=np.float32)
    logits[0] = 10.0
    engine = _engine_with(monkeypatch, tmp_path, logits)
    cls, cv, _ = engine.run(FRAME)
    assert cls == DISEASE_CLASSES[0]
    assert 0.99 < cv <= 1.0


def test_wrong_output_shape_falls_back(monkeypatch, tmp_path):
    engine = _engine_with(monkeypatch, tmp_path, np.zeros(4), out_shape=[1, 10, 4])
    assert engine.mode() == "mock"
    assert "expected output" in engine.fallback_reason


# ── Real runtime with a dummy model ──────────────────────────────────────────

@pytest.mark.skipif(not os.path.isfile(FIXTURE_MODEL), reason="dummy model fixture missing")
def test_dummy_tflite_model_runs():
    """tests/fixtures/dummy_classifier.tflite is a tiny untrained network made
    only to exercise the runtime path. Its predictions mean nothing."""
    if inference.load_interpreter_class() is None:
        pytest.skip("no TFLite runtime installed")
    engine = InferenceEngine(mode="tflite", model_path=FIXTURE_MODEL)
    assert engine.mode() == "tflite", engine.fallback_reason
    frame = np.random.default_rng(0).integers(0, 255, (480, 640, 3), dtype=np.uint8)
    cls, cv, latency = engine.run(frame)
    assert cls == "none" or cls in DISEASE_CLASSES
    assert 0.0 <= cv <= 1.0
    assert latency > 0


# ── OpenCV Heuristic mode & prototype upgrades ──────────────────────────────

def _make_leaf_frame(leaf_rgb, bg_rgb=(34, 52, 30), spots=None):
    import cv2
    frame = np.zeros((240, 320, 3), dtype=np.uint8)
    frame[:] = bg_rgb
    cv2.ellipse(frame, (160, 120), (95, 70), 15, 0, 360, leaf_rgb, -1)
    if spots:
        for cx, cy, r, col in spots:
            cv2.circle(frame, (cx, cy), r, col, -1)
    return frame


def test_auto_mode_falls_back_to_heuristic(tmp_path):
    engine = InferenceEngine(mode="auto", model_path=str(tmp_path / "missing.tflite"))
    assert engine.mode() == "heuristic"
    assert engine.requested_mode() == "auto"
    assert "not found" in engine.fallback_reason


def test_heuristic_on_healthy_green_leaf():
    engine = InferenceEngine(mode="heuristic")
    assert engine.mode() == "heuristic"
    frame = _make_leaf_frame((60, 165, 55))
    cls, cv, latency = engine.run(frame, smooth=False)
    assert cls == "Leaf_healthy"
    assert cv < 0.25
    assert latency < 30.0
    assert engine.last_metrics()["green_ratio"] > 0.75
    preds = engine.top_predictions()
    assert len(preds) == 3 and preds[0]["class"] == "Leaf_healthy"


def test_heuristic_on_chlorotic_yellow_leaf():
    engine = InferenceEngine(mode="heuristic")
    frame = _make_leaf_frame((215, 195, 40))
    cls, cv, _ = engine.run(frame, smooth=False)
    assert cls == "Leaf_chlorosis"
    assert cv > 0.5
    assert engine.last_metrics()["yellow_ratio"] > 0.75


def test_heuristic_on_spotted_necrotic_leaf():
    engine = InferenceEngine(mode="heuristic")
    spots = [
        (130, 105, 16, (30, 22, 18)),
        (175, 115, 18, (25, 20, 15)),
        (155, 145, 15, (140, 60, 30)),
        (195, 130, 14, (35, 25, 20)),
        (120, 135, 14, (130, 55, 28)),
    ]
    frame = _make_leaf_frame((65, 155, 55), spots=spots)
    cls, cv, _ = engine.run(frame, smooth=False)
    assert cls in ("Leaf_spot_blight", "Leaf_necrosis")
    assert cv > 0.35


def test_heuristic_on_blank_frame_returns_none():
    engine = InferenceEngine(mode="heuristic")
    blank = np.full((240, 320, 3), 25, dtype=np.uint8)
    cls, cv, _ = engine.run(blank, smooth=False)
    assert cls == "none" and cv == 0.0


def test_tflite_loads_labels_txt_and_top_predictions(monkeypatch, tmp_path):
    labels_file = tmp_path / "labels.txt"
    labels_file.write_text("0 Tomato_Late_blight\n1 Tomato_healthy\n2 Grape_Esca\n", encoding="utf-8")
    engine = _engine_with(monkeypatch, tmp_path, np.array([0.70, 0.20, 0.10], dtype=np.float32), out_shape=[1, 3])
    assert engine.labels() == ["Tomato_Late_blight", "Tomato_healthy", "Grape_Esca"]
    cls, cv, _ = engine.run(FRAME)
    assert cls == "Tomato_Late_blight"
    assert cv == pytest.approx(0.7, abs=1e-3)
    preds = engine.top_predictions()
    assert [p["class"] for p in preds] == ["Tomato_Late_blight", "Tomato_healthy", "Grape_Esca"]
    assert preds[0]["prob"] == pytest.approx(0.7, abs=1e-3)


def test_tflite_minus_one_to_one_and_quantized_uint8(monkeypatch, tmp_path):
    class QuantFakeInterpreter:
        def __init__(self, model_path):
            self.last_input = None

        def allocate_tensors(self):
            pass

        def get_input_details(self):
            return [{
                "index": 0,
                "shape": np.array([1, 16, 16, 3]),
                "dtype": np.uint8,
                "quantization": (1.0 / 127.5, 128),
            }]

        def get_output_details(self):
            return [{
                "index": 1,
                "shape": np.array([1, 2]),
                "dtype": np.uint8,
                "quantization": (1.0 / 255.0, 0),
            }]

        def set_tensor(self, index, value):
            self.last_input = value

        def invoke(self):
            assert self.last_input.dtype == np.uint8
            assert self.last_input.shape == (1, 16, 16, 3)
            # White frame (255) -> +1.0 -> 1.0*127.5 + 128 = 255
            assert self.last_input.min() == 255

        def get_tensor(self, index):
            return np.array([[204, 51]], dtype=np.uint8)  # 0.8, 0.2

    model = tmp_path / "q.tflite"
    model.write_bytes(b"q")
    monkeypatch.setattr(inference, "load_interpreter_class", lambda: QuantFakeInterpreter)
    engine = InferenceEngine(
        mode="tflite", model_path=str(model),
        labels=["Tomato_Early_blight", "Tomato_healthy"],
    )
    white = np.full((32, 32, 3), 255, dtype=np.uint8)
    cls, cv, _ = engine.run(white)
    assert cls == "Tomato_Early_blight"
    assert cv == pytest.approx(0.8, abs=0.01)


def test_draw_overlay_supports_heuristic_rgb_to_bgr():
    import cv2
    from camera import draw_overlay
    frame_rgb = _make_leaf_frame((60, 165, 55))
    bgr = draw_overlay(frame_rgb, "Leaf_healthy", 0.08, 0.05, "FL-001-1", ai_mode="heuristic")
    assert bgr.shape == frame_rgb.shape
    ok, buf = cv2.imencode(".jpg", bgr)
    assert ok and len(buf) > 500
