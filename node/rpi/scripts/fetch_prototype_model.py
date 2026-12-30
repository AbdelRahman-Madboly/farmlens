#!/usr/bin/env python3
"""
Download and verify a lightweight quantized PlantVillage MobileNetV2 TFLite model
and its matching labels.txt into node/rpi/models/ for offline edge inference.

Usage:
  cd node/rpi
  .venv/bin/python scripts/fetch_prototype_model.py
  .venv/bin/python scripts/fetch_prototype_model.py --verify-only
"""
import argparse
import hashlib
import json
import os
import sys
import tempfile
import urllib.request

RPI_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if RPI_DIR not in sys.path:
    sys.path.insert(0, RPI_DIR)

from config import MODEL_DIR  # noqa: E402
from inference import load_interpreter_class, load_labels  # noqa: E402

DEFAULT_MODEL_URL = (
    "https://huggingface.co/peachbotAI/agrivision-mobilenetv2-edge-tpu/"
    "resolve/main/plant_health_int8.tflite"
)
DEFAULT_LABELS_URL = (
    "https://huggingface.co/peachbotAI/agrivision-mobilenetv2-edge-tpu/"
    "resolve/main/labels.txt"
)


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def download_file(url: str, dest_path: str, timeout: int = 60) -> str:
    os.makedirs(os.path.dirname(dest_path) or ".", exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "FarmLens-Setup/0.3"})
    fd, tmp_path = tempfile.mkstemp(
        prefix=".tmp_", dir=os.path.dirname(dest_path) or "."
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp, os.fdopen(fd, "wb") as out:
            while True:
                chunk = resp.read(65536)
                if not chunk:
                    break
                out.write(chunk)
        os.replace(tmp_path, dest_path)
    except Exception:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)
        raise
    return dest_path


def verify_model(model_path: str, labels_path: str | None = None) -> dict:
    """Validate a TFLite classifier model and optional labels.txt file."""
    if not os.path.isfile(model_path) or os.path.getsize(model_path) < 128:
        raise ValueError(f"Model file missing or too small: {model_path}")

    interpreter_cls = load_interpreter_class()
    if interpreter_cls is None:
        raise RuntimeError(
            "No TFLite runtime installed (install ai-edge-litert or tflite-runtime)"
        )

    interp = interpreter_cls(model_path=model_path)
    interp.allocate_tensors()
    inp = interp.get_input_details()[0]
    out = interp.get_output_details()[0]

    in_shape = [int(x) for x in inp["shape"]]
    out_shape = [int(x) for x in out["shape"]]
    if len(in_shape) != 4 or in_shape[0] != 1 or in_shape[3] != 3:
        raise ValueError(f"Expected input shape [1, H, W, 3], got {in_shape}")
    if len(out_shape) != 2 or out_shape[0] != 1 or out_shape[1] < 2:
        raise ValueError(f"Expected output shape [1, N] (N>=2), got {out_shape}")

    labels_count = None
    if labels_path and os.path.isfile(labels_path):
        labels = load_labels(labels_path)
        labels_count = len(labels)
        if labels_count != out_shape[1]:
            raise ValueError(
                f"Label count mismatch: labels.txt has {labels_count} classes, "
                f"model outputs {out_shape[1]}"
            )

    in_quant = tuple(float(v) if i == 0 else int(v) for i, v in enumerate(inp.get("quantization", (0.0, 0))))
    return {
        "model_path": model_path,
        "labels_path": labels_path if labels_path and os.path.isfile(labels_path) else None,
        "input_shape": in_shape,
        "input_dtype": str(inp["dtype"].__name__ if hasattr(inp["dtype"], "__name__") else inp["dtype"]),
        "input_quantization": list(in_quant),
        "output_shape": out_shape,
        "output_dtype": str(out["dtype"].__name__ if hasattr(out["dtype"], "__name__") else out["dtype"]),
        "num_classes": out_shape[1],
        "labels_count": labels_count,
        "sha256": sha256_file(model_path),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Fetch and verify a prototype PlantVillage MobileNetV2 TFLite model."
    )
    parser.add_argument("--model-url", default=DEFAULT_MODEL_URL)
    parser.add_argument("--labels-url", default=DEFAULT_LABELS_URL)
    parser.add_argument("--output-dir", default=MODEL_DIR)
    parser.add_argument("--model-name", default="plant_disease.tflite")
    parser.add_argument("--labels-name", default="labels.txt")
    parser.add_argument(
        "--input-norm", default="auto", choices=["auto", "0_1", "-1_1"],
        help="Optional normalization hint written to model_meta.json",
    )
    parser.add_argument("--verify-only", action="store_true")
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args(argv)

    model_path = os.path.join(args.output_dir, args.model_name)
    labels_path = os.path.join(args.output_dir, args.labels_name)

    if not args.verify_only:
        if args.force or not os.path.isfile(model_path):
            print(f"Downloading model -> {model_path}")
            download_file(args.model_url, model_path)
        else:
            print(f"Model already exists: {model_path} (use --force to overwrite)")

        if args.force or not os.path.isfile(labels_path):
            print(f"Downloading labels -> {labels_path}")
            download_file(args.labels_url, labels_path)
        else:
            print(f"Labels already exist: {labels_path} (use --force to overwrite)")

    info = verify_model(model_path, labels_path)
    meta_path = os.path.join(args.output_dir, "model_meta.json")
    with open(meta_path, "w", encoding="utf-8") as f:
        json.dump(
            {
                "input_norm": args.input_norm,
                "num_classes": info["num_classes"],
                "sha256": info["sha256"],
            },
            f,
            indent=2,
        )
        f.write("\n")

    print("Verified prototype TFLite model:")
    print(json.dumps(info, indent=2))
    print("\nNext step: set AI_MODE=auto (or AI_MODE=tflite) in node/rpi/.env and restart FarmLens.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
