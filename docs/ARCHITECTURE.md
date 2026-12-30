# Architecture

## Components

```
+------------------+  POST /api/sensor   +-------------------+   REST + MJPEG (:8000)   +--------------------+
| node/firmware    | ------------------> | node/rpi          | <----------------------> | app (Flutter)      |
| ESP32 bridge     |  every 5 s          | FastAPI server    |                          | Bilingual AR / EN  |
| (optional)       |                     | AI + Fusion + TTS |                          | Light / Dark + TTS |
+------------------+                     +-------------------+                          +--------------------+
```

The ESP32 is optional. With `SENSOR_MODE=mock` (default), the Pi node generates
smooth simulated readings and the whole stack runs standalone on one device.

## Data flow inside `node/rpi`

```
SENSOR_MODE=mock:  mock_sensor.py thread  --+
                                            +--> fusion.update_sensor(reading, source)
SENSOR_MODE=esp32: POST /api/sensor -------+         (lock-protected store)
                                                          |
Trigger: 30 s cycle loop OR POST /api/scan OR /upload     v
  camera.capture() / uploaded image
    -> InferenceEngine.run() (tflite -> heuristic -> mock)
    -> fusion.compute(cv, cs)
    -> arabic_speech.diagnose_and_guide(cycle)
    -> camera.draw_overlay() -> logger.save_cycle() (SQLite + JPEG)
    -> api.update_latest()   -> GET /api/live, /api/logs, POST /api/tts (Piper WAV)
```

All cycle runs acquire `_cycle_lock` so background 30 s cycles and immediate
`POST /api/scan` or `POST /api/scan/upload` requests never corrupt state.

## Modes

| Setting | Default | Options | Notes |
|---|---|---|---|
| `SENSOR_MODE` | `mock` | `mock`, `esp32` | `mock` runs `mock_sensor.py`: moisture 20–80 % on a 300 s sine, water 20–70 % on a 240 s sine. |
| `AI_MODE` | `mock` | `mock`, `heuristic`, `tflite`, `auto` | `heuristic` runs fast (<30 ms) OpenCV HSV/Lab green, chlorosis & necrosis scoring; `tflite` runs quantized/float models with `models/labels.txt`; `auto` tries `tflite` and falls back to `heuristic`, then `mock`. |
| `AI_INPUT_NORM` | `auto` | `auto`, `0_1`, `-1_1` | Input tensor normalization for float TFLite models (quantized `uint8`/`int8` models adapt automatically). |
| `CAMERA_BACKEND` | `mock` | `auto`, `mock`, `picamera2`, `opencv` | `auto` probes CSI `picamera2` -> USB `opencv` -> synthetic `mock` frame. |

## Visual score Cv & Clinical Guidance

`InferenceEngine.run()` returns `(label, cv, latency_ms, top_predictions)`, where `cv` is a disease/stress score in `[0, 1]` and `top_predictions` lists up to the top 3 `{class, prob}` items:

| Outcome | `detection_class` | `cv` |
|---|---|---|
| Top class is a disease (`prob >= CONFIDENCE_THRESHOLD`) | that class | `prob` |
| Top class is healthy (`*healthy*`, `prob >= CONFIDENCE_THRESHOLD`) | that class | `1 - prob` |
| Top probability below `CONFIDENCE_THRESHOLD` | `none` | `0.0` |

`arabic_speech.diagnose_and_guide(cycle)` combines `cv`, `cs`, `moisture_stress`, and `water_stress` to emit `diagnosis_code` (`HEALTHY`, `BIOTIC_CONCERN`, `WATER_STRESS`, `COMBINED_STRESS`, `RESERVOIR_LOW`), bilingual field guidance (`guidance_ar`, `guidance_en`), and speech-normalized text (`speech_text_ar`, `speech_text_en`) with Arabic diacritics and spoken numbers.

## Fusion formula

```
moisture_stress = 1 if moisture_pct < MOISTURE_STRESS_THRESHOLD (30) else 0
water_stress    = 1 if water_pct    < WATER_STRESS_THRESHOLD (20)    else 0
Cs              = 0.6 * moisture_stress + 0.4 * water_stress
Ccombined       = clamp(w1 * Cv + w2 * Cs, 0, 1)      defaults w1 = 0.6, w2 = 0.4
Alert           = Ccombined > theta                    default theta = 0.5
```

`w1`, `w2`, `theta`, and `crop_type` can be updated at runtime via `POST /api/settings`.

## API contract

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Web dashboard |
| GET | `/api/status` | Service identity (`service: farmlens`), node id/name, version, `ai_mode`, `ai_requested_mode`, `has_tflite_model`, `labels_count`, `tts_piper_available`, `camera_backend`, `esp32_connected`, `auth_required` |
| POST | `/api/sensor` | Sensor reading from ESP32 (`X-API-Key` if configured) |
| GET | `/api/live` | Latest cycle (`schema.CycleResult`), including `top_predictions`, `diagnosis_code`, `guidance_ar/en`, `speech_text_ar/en` |
| POST | `/api/scan` | Trigger an immediate camera capture + inference + fusion cycle (`scan_source: "manual"`) |
| POST | `/api/scan/upload` | Analyze an uploaded JPEG/PNG image (`multipart/form-data` or raw bytes) (`scan_source: "upload"`) |
| GET | `/api/logs?limit=50` | Cycle history, newest first, limit clamped to 1–200 |
| GET | `/api/image/{cycle_id}` | JPEG for a cycle; 400 for malformed id, 404 if missing |
| GET | `/api/snapshot` | Fresh camera frame as JPEG |
| GET | `/api/stream` | Live MJPEG stream (`multipart/x-mixed-replace`), `STREAM_FPS` (default 10) |
| GET | `/api/settings` | Fusion weights and crop type |
| POST | `/api/settings` | Partial update of `w1`, `w2`, `theta` (0–1) and `crop_type` (`X-API-Key` if configured) |
| POST | `/api/tts` | Offline Piper Arabic/English synthesis (`{"text", "lang"}`) returning cached `audio/wav`, or `501` if Piper/voice model is not installed |

All cycle response fields are backward-compatible and documented in `node/rpi/schema.py`.

## App structure (`app/`)

```
ApiService (http, optional X-API-Key, timeout guards)
   |
   +-- ConnectionProvider   GET /api/status on connect + node discovery
   +-- LiveProvider         polls /api/live every 5 s, triggerScan, uploadScan, unread alert counter
   +-- LogProvider          loads /api/logs, feeds TrendSparkline + LogDetailScreen
   +-- SettingsProvider     node URL, API key, locale (ar/en), themeMode (light/dark), TTS preferences, fusion settings
   +-- VoiceoverProvider    3-layer offline TTS stack (Pi Piper WAV -> bundled AR cues -> flutter_tts)

Screens: Splash, Connection, Dashboard, Camera, Alerts, Log, LogDetail, Settings
```

## Firmware structure (`node/firmware/`)

| File | Role |
|---|---|
| `lib/sensor_model/sensor_model.h` | Pure logic: mock curves, ADC to percent conversion, stress flags, `Cs`. Host unit-tested (`pio test -e native`). |
| `src/main.cpp` | Wi-Fi, LED, JSON and HTTP POST to the Pi every 5 s. |
| `include/secrets.h` | Wi-Fi credentials, Pi address, node id, API key (gitignored; copy from `secrets.h.example`). |
