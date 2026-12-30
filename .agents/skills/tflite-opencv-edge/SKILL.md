---
name: tflite-opencv-edge
description: "Implements and debugs FarmLens on-device vision: TFLite inference, OpenCV heuristic disease scoring, RGB/BGR correctness, uint8/float32 quantization, camera thread safety, and graceful tflite->heuristic->mock fallback on Raspberry Pi. Use when touching node/rpi/inference.py, camera.py, model loading, image preprocessing, or scan endpoints. Don't use for Flutter UI or Arabic TTS."
---

# Edge AI & Computer Vision (FarmLens node)

## Channel contract — memorize this

| Producer / consumer | Color order | Shape / dtype |
|---|---|---|
| `Camera.capture()` | **RGB** | `H x W x 3`, `uint8` |
| OpenCV webcam read | BGR | `cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)` before returning |
| picamera2 | configured `"BGR888"` which actually yields **RGB** | do not convert again |
| `InferenceEngine.run(frame_rgb)` | **RGB** | resize/model-specific |
| `draw_overlay()` | returns **BGR** | ready for `cv2.imencode('.jpg', ...)` |
| JPEG bytes on wire | encoded BGR | decoded by Flutter as normal image |

Never call `cv2.cvtColor` twice on the same frame. If a model was trained with
BGR input, convert inside the preprocessing function and document it there.

## Threading and camera safety

- `Camera` owns a `threading.Lock`; all captures go through `capture()`.
- Do not grab frames from API handlers, the MJPEG generator, and the inference
  loop concurrently without using `snapshot()`/the lock.
- Never `release()` the camera from one thread while another captures.
- Keep the MJPEG stream and inference loop independent; a slow model must not
  stall `/api/stream`.

## InferenceEngine fallback chain (target state)

```
requested AI_MODE=tflite
  -> runtime + model + valid output?  yes -> tflite
  -> no  -> heuristic (OpenCV) if enabled
  -> never crash -> mock (random walk, always available)
```

- Keep `run(frame_rgb) -> (detection_class: str, cv: float, latency_ms: float)`.
  Existing callers depend on this signature.
- `cv` is the visual disease score in `[0, 1]`:
  - top class is a disease -> probability of that class
  - top class is healthy -> `1 - probability`
  - below `CONFIDENCE_THRESHOLD` -> `("none", 0.0)`
- Log the fallback reason once at WARNING, not per frame. Never leak a
  traceback into an API response.

## TFLite correctness (ai-edge-litert)

```python
interp = interpreter_cls(model_path=MODEL_PATH, num_threads=2)
interp.allocate_tensors()
inp = interp.get_input_details()[0]
out = interp.get_output_details()[0]

# shape and dtype must match the model, e.g. (1,224,224,3)
x = preprocess(frame_rgb, inp["shape"], inp["dtype"])
if inp["dtype"] == np.uint8:
    x = np.clip(x, 0, 255).astype(np.uint8)
else:
    x = (x.astype(np.float32) / 255.0)
    if inp.get("quantization") and inp["quantization"][0] != 0:
        scale, zero = inp["quantization"]
        x = (x / scale + zero).astype(inp["dtype"])
interp.set_tensor(inp["index"], x)
interp.invoke()
y = interp.get_tensor(out["index"])[0]
if out["dtype"] == np.uint8:
    scale, zero = out["quantization"]
    y = (y.astype(np.float32) - zero) * scale
probs = _softmax(y) if y.ndim == 1 else y
```

- Validate `out` is a `[1, N]` class vector and `N` matches the label list.
  Otherwise fall back — do not index blindly.
- Never download a model at runtime. `MODEL_DIR` is local; missing file means
  fallback, not an exception.
- Keep tests on `AI_MODE=mock` (see `node/rpi/tests/conftest.py`); a separate
  test may exercise TFLite with the dummy fixture only.

## OpenCV heuristic (no model required)

Goal: a meaningful score on real leaves using only OpenCV, so the demo reacts
to green / yellow / spotted leaves.

1. Convert RGB -> HSV and RGB -> Lab once each.
2. Build masks:
   - green healthy: `H ∈ [35, 85]`, `S >= 40`, `V >= 30`
   - yellow/chlorosis: `H ∈ [20, 34]`, `S >= 60`, `V >= 80`
   - brown/necrotic: `H ∈ [0, 19]` or `H ∈ [160, 179]`, `S >= 50`, `V` low/mid
   - dark spots: low `V` inside the leaf mask (morphological open/close)
3. Restrict all masks to the leaf region (largest green+yellow contour) to avoid
   scoring soil/background.
4. Score: `cv = 1 - healthy_pixels / leaf_pixels`, then blend spot density and
   yellow ratio (e.g. `0.5*yellow + 0.3*necrotic + 0.2*spots`). Clamp `[0,1]`.
5. Smooth over a few frames (EMA) before returning, so the UI does not flicker.
6. Return a class label from the existing `DISEASE_CLASSES` naming style and a
   confidence equal to the score. Keep it deterministic for tests.

All HSV bounds are OpenCV ranges (`H: 0-179`, `S/V: 0-255`). Never pass RGB
arrays into `cv2.cvtColor(..., COLOR_BGR2HSV)` — that silently corrupts hues.

## API and performance

- Image capture/save stays outside the request path where possible; `/api/live`
  must remain responsive.
- Downscale frames for inference (e.g. 224x224 or 320x320); keep a full-size
  copy only for the saved JPEG/overlay.
- Bound latency: if inference exceeds the cycle budget, reuse the last score and
  log at DEBUG. Do not queue unbounded frames.
- Any new field in the JSON response must be optional and additive; existing
  tests and the Flutter `CycleResult` parser must keep working.

## Verification

```bash
cd node/rpi
.venv/bin/python -m pytest
```

Add focused tests for: RGB/BGR round-trip, uint8/float32 preprocessing,
quantized output dequantization, invalid model output fallback, and the
heuristic on synthetic green/yellow/spotted images. No network access in tests.
