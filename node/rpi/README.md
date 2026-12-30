# FarmLens node server (`node/rpi`)

FastAPI server that runs a capture, infer, fuse and log cycle every 30 seconds
and serves the results to the app and a web dashboard.

All three inputs have a mock mode, and mock is the default, so the server runs
on a laptop with no hardware:

| Input | Default | Real option |
|---|---|---|
| Sensors | `SENSOR_MODE=mock` (simulated readings, `mock_sensor.py`) | `esp32`: wait for `POST /api/sensor` from the firmware |
| Inference | `AI_MODE=mock` (random-walk score) | `tflite`: classifier in `models/`. No model is shipped |
| Camera | `CAMERA_BACKEND=mock` (synthetic frames) | `picamera2` or `opencv` |

## Run locally

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements-dev.txt
python main.py
```

Dashboard at `http://127.0.0.1:8000`. Settings are read from environment
variables, then from `.env` (copy `.env.example`).

## Test

```bash
pytest
```

The tests use a temporary SQLite database and image folder, force all mock
modes, and cover fusion scoring, the logger, the mock sensor, inference (mock
mode, missing model, missing runtime, bad output shapes, post-processing, and
one run of a dummy model) and the API through FastAPI's TestClient, including
the API key, the MJPEG stream and one full cycle end to end.

`tests/fixtures/dummy_classifier.tflite` is a 3 KB untrained network made by
`tests/fixtures/make_dummy_model.py`. It only proves the TFLite code path runs;
its predictions mean nothing.

## Install or update on a Raspberry Pi

Raspberry Pi OS Bookworm or newer (it uses NetworkManager). On the Pi, as your
normal user:

```bash
curl -fsSL https://raw.githubusercontent.com/Ma7moud-Hatem/farmlens/main/node/rpi/bootstrap.sh | bash
```

or, from a clone, `./setup.sh`. The step-by-step guide for a demo over a phone
hotspot is in the [main README](../../README.md#demo-with-a-raspberry-pi-and-a-phone-hotspot).

`setup.sh` is safe to run again; that is how the node is updated. It:

1. runs `git pull` and restarts itself if the script changed
2. stops an older `farmlens` service and copies its `.env` and `farmlens.db`
   (also from the old `~/farmlens-rpi` location)
3. installs apt packages (python3-picamera2, OpenCV, avahi) and the venv
4. finds the camera (`picamera2`, then a USB webcam, else `mock`) and writes
   `.env` with `API_HOST=0.0.0.0`
5. sets the hostname to `farmlens`, so the node answers at `farmlens.local`
6. saves the phone hotspot as the NetworkManager connection
   `farmlens-hotspot` with priority 100, so the Pi joins it at every boot.
   The default hotspot is name `FarmLens`, password `00000000`. A
   `farmlens-wifi.timer` (from the next boot) moves the Pi to the hotspot within
   about 30 s whenever it is in range and the Pi is on another network
7. installs and starts the `farmlens` systemd service

| Option | Meaning |
|---|---|
| `--ssid NAME --password PASS` | A hotspot other than the default `FarmLens` / `00000000` |
| `--ask-wifi` | Ask for the hotspot name and password |
| `--skip-wifi` | Leave Wi-Fi settings alone |
| `--connect-now` | Switch to the hotspot now. Without it, a Pi already on Wi-Fi switches at the next boot, so an SSH session over that Wi-Fi is not cut |
| `--country CC` | Wi-Fi country (default `EG`) |
| `--hostname NAME` | Hostname (default `farmlens`) |
| `--camera MODE` | `auto` (default), `picamera2`, `opencv` or `mock` |
| `--no-pull`, `--no-apt` | Skip `git pull` or apt, for quick re-runs |

Health check: `./status.sh` shows the service, camera, Wi-Fi and last log lines on one screen.

Useful commands: `journalctl -u farmlens -f` (live log),
`sudo systemctl restart farmlens`, `nmcli connection show` (saved networks).

## Configuration

| Variable | Default | Description |
|---|---|---|
| `NODE_ID` | `FL-001` | Node identifier, also used in cycle ids |
| `API_HOST` | `127.0.0.1` | Use `0.0.0.0` on the Pi so phones can connect |
| `API_PORT` | `8000` | HTTP port |
| `API_KEY` | empty | If set, write endpoints need `X-API-Key` (see `SECURITY.md`) |
| `SENSOR_MODE` | `mock` | `mock` or `esp32` |
| `SENSOR_INTERVAL_S` | `5` | Mock sensor update interval |
| `AI_MODE` | `mock` | `mock`, `heuristic` (OpenCV HSV/Lab leaf analysis), `tflite`, or `auto` (tries `tflite`, falls back to `heuristic`) |
| `AI_INPUT_NORM` | `auto` | `auto`, `0_1`, or `-1_1` normalization for TFLite float/quantized inputs |
| `MODEL_FILE` | `plant_disease.tflite` | Model file name inside `models/` |
| `LABELS_FILE` | `labels.txt` | Optional class label file inside `models/` (overrides `DISEASE_CLASSES`) |
| `CONFIDENCE_THRESHOLD` | `0.25` | Below this top probability the result is `none` |
| `CAMERA_BACKEND` | `mock` | `auto` (Pi camera, else USB webcam, else mock, decided at each start; `setup.sh` writes this), `mock`, `picamera2` or `opencv`. `/api/status` reports the one in use in `camera_backend` and why it fell back in `camera_note` |
| `STREAM_FPS` | `10` | Frames per second of `/api/stream` |
| `STREAM_QUALITY` | `70` | JPEG quality of `/api/stream` (1 to 100) |
| `CYCLE_INTERVAL_S` | `30` | Seconds between cycles |
| `DEFAULT_W1`, `DEFAULT_W2`, `DEFAULT_THETA` | `0.6`, `0.4`, `0.5` | Fusion defaults |
| `MOISTURE_STRESS_THRESHOLD`, `WATER_STRESS_THRESHOLD` | `30`, `20` | Stress thresholds in % |

## Using a TFLite or Prototype AI model

No model binary is committed to this repository, so two zero-setup modes work out of the box:

- `AI_MODE=heuristic`: real-frame OpenCV HSV/Lab analysis (<30 ms) measuring green ratio, chlorosis (yellowing), dark necrotic spots, and blur/brightness quality.
- `AI_MODE=auto`: loads `models/plant_disease.tflite` + `models/labels.txt` when present, and falls back to `heuristic` otherwise.

To fetch and verify a quantized PlantVillage MobileNetV2 prototype model offline:

1. `pip install ai-edge-litert` (or `tflite-runtime`).
2. Run the helper script (while connected to internet during setup):
   ```bash
   cd node/rpi
   .venv/bin/python scripts/fetch_prototype_model.py
   ```
   This downloads `models/plant_disease.tflite` and `models/labels.txt` and validates the `[1, H, W, 3]` input and `[1, N]` output tensors.
3. Or place your own classifier `.tflite` in `models/plant_disease.tflite` with a matching `models/labels.txt` (one class per line, or `0 ClassName`).
4. Set `AI_MODE=auto` (or `AI_MODE=tflite`) in `.env` and restart. `/api/status` reports `ai_mode: tflite` only if the model loaded; otherwise it logs why it fell back.

## Files

| File | Role |
|---|---|
| `main.py` | Entry point, cycle loop, starts the mock sensor |
| `config.py` | Settings from environment and `.env` |
| `mock_sensor.py` | Simulated sensor readings |
| `inference.py` | Mock, OpenCV heuristic, and TFLite inference |
| `fusion.py` | Sensor store and fusion scoring |
| `arabic_speech.py` | 18-class Arabic/English labels, clinical guidance, speech normalizer |
| `tts.py` | Offline Piper TTS (`POST /api/tts`) with SHA-256 WAV disk cache |
| `camera.py` | Camera backends, overlay, JPEG helpers |
| `logger.py` | SQLite history, image paths |
| `api.py` | REST API, on-demand scan/upload, TTS, MJPEG stream and web dashboard |
| `schema.py` | Response and request models |
| `setup.sh` | Raspberry Pi install and update |
| `bootstrap.sh` | Clones or updates the repo, then runs `setup.sh` |
| `install.sh` | Old name, runs `setup.sh` |
| `status.sh` | Health check: service, API, camera, Wi-Fi, log |
