<div align="center">

<img src="docs/readme-icon.png" width="110" alt="FarmLens icon">

# FarmLens `v0.3.0`

**Offline-first bilingual crop-health monitoring node: Raspberry Pi edge vision (`TFLite` + `OpenCV`), optional ESP32 soil/reservoir sensing, local Piper Arabic voiceover, and an RTL/LTR Flutter companion app over your phone hotspot.**

[![CI](https://github.com/Ma7moud-Hatem/farmlens/actions/workflows/ci.yml/badge.svg)](https://github.com/Ma7moud-Hatem/farmlens/actions/workflows/ci.yml)
[![Release APK](https://github.com/Ma7moud-Hatem/farmlens/actions/workflows/release-apk.yml/badge.svg)](https://github.com/Ma7moud-Hatem/farmlens/releases/latest)
![Version](https://img.shields.io/badge/version-v0.3.0-0D5C46)
![License](https://img.shields.io/badge/license-MIT-blue)
![Raspberry Pi](https://img.shields.io/badge/node-Raspberry%20Pi-A22846?logo=raspberrypi&logoColor=white)
![FastAPI](https://img.shields.io/badge/API-FastAPI-009688?logo=fastapi&logoColor=white)
![ESP32](https://img.shields.io/badge/sensors-ESP32-E7352C?logo=espressif&logoColor=white)
![Flutter](https://img.shields.io/badge/app-Flutter%20RTL%2FLTR-02569B?logo=flutter&logoColor=white)

[Download APK](https://github.com/Ma7moud-Hatem/farmlens/releases/latest/download/farmlens.apk) · [App Showcase](#bilingual-flutter-app--voiceover-v030) · [Quick Start](#quick-start) · [AI & Arabic TTS](#edge-ai--offline-arabic-voiceover) · [Architecture](docs/ARCHITECTURE.md) · [Hardware](#hardware)

<img src="presentation/00_showcase_grid_4k.png" width="900" alt="FarmLens v0.3.0 Bilingual Mobile UI Showcase">

<sub>Real rendered interfaces across Arabic (RTL) & English (LTR), Field Light & Showcase Dark modes, live TFLite/OpenCV leaf analysis, and active Arabic Piper voiceover. See [`presentation/`](presentation/) for full-res screens and transparent phone mockups.</sub>

</div>

---

## Why FarmLens

Smallholder growers and greenhouse operators often spot foliar diseases or irrigation failure only after crop damage spreads — and rural fields frequently lack reliable internet or cloud infrastructure.

FarmLens runs **100% offline** on a local phone Wi-Fi hotspot (`FarmLens` / `00000000`):
1. A **Raspberry Pi node** captures leaf frames via CSI camera (`picamera2`), USB webcam (`opencv`), or uploaded gallery photos.
2. **Edge vision inference** scores visual disease symptoms (`Cv`) via `TFLite` or fast OpenCV HSV/Lab analysis (`heuristic`).
3. **Sensor-vision fusion** combines visual score `Cv` with soil moisture and reservoir water stress (`Cs`) from an optional **ESP32** (`Ccombined = w1 * Cv + w2 * Cs`) — explicitly separating **water stress** from **fungal/biotic foliage disease**.
4. **Clinical guidance & Arabic voiceover** convert readings into partially diacritized Arabic and natural English speech, synthesized offline by local **Piper TTS** on the Pi or device TTS on the phone.

---

## What's New in `v0.3.0`

- **Prototype & Plug-and-Play Edge AI (`node/rpi/inference.py`):**
  - Added real-frame OpenCV HSV/Lab **`heuristic` mode** (`<30 ms`) measuring healthy green ratio, chlorosis (yellowing), dark necrotic spots, and blur/brightness quality.
  - Upgraded **`tflite` mode** (`ai-edge-litert`) to dynamically load `models/labels.txt`, support `[0, 1]` and `[-1, 1]` normalization, return **Top-3 predictions**, and fall back gracefully (`tflite -> heuristic -> mock` in `AI_MODE=auto`).
  - Added [`node/rpi/scripts/fetch_prototype_model.py`](node/rpi/scripts/fetch_prototype_model.py) to fetch and verify a quantized `.tflite` classifier + `labels.txt`.
- **On-Demand Scanning & Gallery Upload (`node/rpi/api.py`):**
  - `POST /api/scan` triggers an immediate lock-safe capture-infer-fuse cycle without waiting 30 seconds.
  - `POST /api/scan/upload` accepts JPEG/PNG images from the phone gallery for instant plant diagnosis.
- **Clinical Field Guidance & Offline Arabic Voiceover (`arabic_speech.py`, `tts.py`):**
  - Bilingual mapping for all 18 `DISEASE_CLASSES` + OpenCV heuristic classes + binary `healthy`/`problem` labels.
  - Converts digits, decimals, and percentages into natural spoken Arabic words with targeted diacritics (`التُّرْبَة`, `الرَّيّ`, `الأَوْرَاق`, `إِجْهَاد`, `تَنْبِيه`) and clear diagnostic codes (`HEALTHY`, `BIOTIC_CONCERN`, `WATER_STRESS`, `COMBINED_STRESS`).
  - Added `POST /api/tts` backed by local **Piper TTS** (`ar_JO-kareem-medium` ONNX) with SHA-256 WAV disk caching in `logs/tts_cache/` and clean HTTP `501` fallback.
- **Bilingual RTL/LTR & Dark/Light Flutter App (`app/`):**
  - Instant live switching between **Arabic (RTL, Cairo)** and **English (LTR, Plus Jakarta Sans)** with all fonts bundled offline (`app/assets/fonts/`).
  - Dual design system: **Field Light Mode** (`#0D5C46` emerald) & **Showcase Dark Mode** (`#091511` botanical charcoal).
  - **3-layer offline voiceover stack**: Pi Piper WAV (`POST /api/tts`) -> pre-bundled Arabic cues (`assets/audio/ar/`) -> device `flutter_tts`, with animated `VoiceoverBar` and optional auto-speak alerts.
  - **New & upgraded views**: Hero health card + Scan Now + Fusion Breakdown + animated `ESP32` gauges, live MJPEG HUD + Gallery Upload, Alert cards with real leaf thumbnails + filters + quick speak, Log trend sparkline, Log Detail zoom + Top-3 predictions breakdown.

---

## How It Works

```mermaid
flowchart LR
    cam["Pi Camera / Gallery Upload"] --> inf["InferenceEngine<br/>(TFLite -> OpenCV Heuristic -> Mock)"]
    esp["ESP32 Sensors<br/>(soil moisture & water level)"] -- "POST /api/sensor" --> fus["Fusion Engine<br/>Ccombined = w1*Cv + w2*Cs"]
    inf --> fus
    fus --> sp["arabic_speech.py<br/>Guidance & Spoken AR/EN"]
    sp --> tts["Piper TTS (/api/tts)<br/>Cached Offline WAV"]
    fus --> api["FastAPI Node (:8000)<br/>SQLite + MJPEG + REST"]
    tts --> api
    api <-- "Phone Hotspot (FarmLens / 00000000)" --> app["Flutter App (RTL/LTR)<br/>Voiceover + Live HUD + Logs"]
```

```text
Cs        = 0.6 * moisture_stress + 0.4 * water_stress
Ccombined = clamp(w1 * Cv + w2 * Cs, 0, 1)    # defaults: w1 = 0.6, w2 = 0.4
Alert     = Ccombined > theta                  # default:  theta = 0.5
```

Full API schema and data flow are documented in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [`node/rpi/schema.py`](node/rpi/schema.py).

---

## Bilingual Flutter App & Voiceover (`v0.3.0`)

| Discovery & Multi-Node Scan | Healthy Dashboard (AR Light) | Blight Alert + Piper Voice (AR Dark) | Water Stress Isolation (EN Light) |
|---|---|---|---|
| ![Discovery](presentation/framed/02_connection_nodes_ar_light.png) | ![Healthy AR](presentation/framed/03_dashboard_healthy_ar_light.png) | ![Alert Dark](presentation/framed/04_dashboard_blight_alert_voiceover_ar_dark.png) | ![Water Stress EN](presentation/framed/05_dashboard_water_stress_en_light.png) |

| Live Camera + ROI HUD | Alerts with Thumbnails | Moisture & Risk Sparkline | Detail Zoom + Top-3 AI |
|---|---|---|---|
| ![Camera HUD](presentation/framed/06_camera_live_hud_ar_light.png) | ![Alerts](presentation/framed/07_alerts_thumbnails_ar_dark.png) | ![Log Sparkline](presentation/framed/08_log_sparkline_en_light.png) | ![Log Detail](presentation/framed/09_log_detail_top3_ar_light.png) |

---

## Quick Start

Full step-by-step walk-through (SD card imaging, ribbon wiring, hotspot settings, troubleshooting) is in **[docs/SETUP-GUIDE.md](docs/SETUP-GUIDE.md)**.

### 1. Phone Hotspot

Configure the Android hotspot to:

| Setting | Value |
|---|---|
| Hotspot name (SSID) | `FarmLens` |
| Password | `00000000` |
| Security | WPA2-Personal (or WPA2/WPA3, not WPA3-only) |
| Band | 2.4 GHz |

### 2. Install the Node on Raspberry Pi

On Raspberry Pi OS Bookworm (64-bit) connected to Wi-Fi with internet:

```bash
curl -fsSL https://raw.githubusercontent.com/Ma7moud-Hatem/farmlens/main/install.sh | bash
```

`setup.sh` installs system packages (`python3-picamera2`, OpenCV, Avahi), creates `node/rpi/venv`, auto-detects the camera, configures `farmlens.local` + `farmlens-hotspot`, and enables the `farmlens` systemd service.

### 3. Edge AI & Offline Arabic Voiceover (Optional Upgrade on Pi)

To enable **TFLite classification** and **Piper Arabic TTS** on the Pi (while connected to internet during setup):

```bash
cd ~/farmlens/node/rpi

# 1. Install TFLite runtime + Piper TTS
./venv/bin/pip install ai-edge-litert piper-tts

# 2. Download & verify prototype TFLite model + labels.txt
./venv/bin/python scripts/fetch_prototype_model.py

# 3. Download Arabic Piper voice (ar_JO-kareem-medium)
mkdir -p models/tts
curl -fSL -o models/tts/ar_JO-kareem-medium.onnx.json https://huggingface.co/rhasspy/piper-voices/resolve/v1.0.0/ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx.json
curl -fSL -o models/tts/ar_JO-kareem-medium.onnx      https://huggingface.co/rhasspy/piper-voices/resolve/v1.0.0/ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx

# 4. Enable in .env and restart
# Set AI_MODE=auto and PIPER_BIN=/home/<user>/farmlens/node/rpi/venv/bin/piper in .env
sudo systemctl restart farmlens && ./status.sh
```

### 4. Connect with the Mobile App

Install the latest APK from [Releases](https://github.com/Ma7moud-Hatem/farmlens/releases) (uninstall older debug-signed builds first if Android flags a signature conflict), turn on the `FarmLens` hotspot, and open **FarmLens** — it auto-discovers the Pi over `farmlens.local` or subnet scan.

### 5. Run on a Laptop (No Hardware Needed)

```bash
cd node/rpi
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements-dev.txt
AI_MODE=heuristic python main.py    # serves http://127.0.0.1:8000
```

In a second terminal:

```bash
cd app
flutter pub get
flutter run
```

---

## Hardware

| Front | Side | Field Concept |
|---|---|---|
| ![Case front](hardware/pi-cam-case/images/cad-front.jpg) | ![Case side](hardware/pi-cam-case/images/cad-side.jpg) | ![Concept field](hardware/pi-cam-case/images/concept-field.jpg) |

| Part | Specification | Notes |
|---|---|---|
| Compute Node | Raspberry Pi 4 Model B | Runs FastAPI, `TFLite`/`OpenCV` inference, Piper TTS, SQLite logger |
| Camera | Raspberry Pi Camera v1.3 (`ov5647`) or USB webcam | Auto-selected (`picamera2` / `opencv` / `mock`) by `setup.sh` |
| Power | 5 V 3 A USB-C PSU or power bank | Keeps Wi-Fi stable under inference & TTS load |
| Sensor Bridge | ESP32 (`esp32dev`), optional | Posts soil moisture & tank water level to `POST /api/sensor` |
| Enclosure | 3D-printed PETG case + rain hood + tree saddle | STL, STEP, 3MF & parametric `build123d` source in [`hardware/pi-cam-case`](hardware/pi-cam-case) |

---

## Verification & Current Status

| Component | Verification Command | Verified Result | Physical Hardware Notes |
|---|---|---|---|
| Pi Backend (`node/rpi`) | `cd node/rpi && .venv/bin/python -m pytest` | **99 passed** | Verified live on Pi 4 (`aarch64`) with `picamera2`, `TFLITE` (`ai-edge-litert`), `POST /api/scan`, and `POST /api/tts` (`ar_JO-kareem-medium`) |
| Mobile App (`app`) | `cd app && flutter analyze && flutter test` | **0 issues, 80 passed** | Tested RTL/LTR & Light/Dark at `320 px` (`1.3x` & `2.0x` text scale); release APK (`54.8 MB`) verified on Samsung A12 |
| Firmware (`node/firmware`) | `cd node/firmware && pio test -e native` | **7 passed** (host baseline) | `esp32dev` PlatformIO build defined in CI; ESP32 probes simulated by default until wired |

> **Prototype Disclaimer:** Fusion weights (`w1`, `w2`, `theta`), sensor ADC calibration curves, and the optional downloadable prototype `.tflite` classifier are engineering demonstration defaults and have not been clinically calibrated across large multi-season field datasets. See [SECURITY.md](SECURITY.md) for LAN-only security scope.

---

## Repository Layout

| Path | Description |
|---|---|
| `install.sh` | One-line Raspberry Pi installer (`node/rpi/bootstrap.sh`) |
| `node/rpi/` | FastAPI node server (`inference.py`, `fusion.py`, `arabic_speech.py`, `tts.py`, `api.py`, `setup.sh`) + pytest suite |
| `node/firmware/` | ESP32 PlatformIO firmware + host-native unit tests |
| `app/` | Bilingual Flutter companion app (RTL/LTR, Light/Dark, offline Piper/cue/device TTS) + widget/unit tests |
| `presentation/` | Ready-to-present 4K showcase grid, transparent framed phone mockups (`framed/`), and raw 3x screens (`screens/`) |
| `hardware/pi-cam-case/` | 3D-printable PETG enclosure (STL, STEP, 3MF, parametric CAD source) |
| `docs/` | [Setup Guide](docs/SETUP-GUIDE.md), [Architecture](docs/ARCHITECTURE.md), and [Roadmap](docs/roadmap.md) |

---

## Building & Releasing the APK

```bash
cd app && flutter build apk --release
```

Or push a release tag to trigger `.github/workflows/release-apk.yml`:

```bash
git tag v0.3.0 && git push origin v0.3.0
```

## License & Attribution

Released under the [MIT License](LICENSE).

Originally designed and built by **Abdel Rahman Mohamad EL-Sayed** ([@AbdelRahman-Madboly](https://github.com/AbdelRahman-Madboly)) as a [VINEX](https://github.com/VINEX-Tech) project; bilingual RTL/LTR UI, OpenCV/TFLite edge inference, instant scan/upload, offline Piper Arabic voiceover, and showcase suite maintained in [`Ma7moud-Hatem/farmlens`](https://github.com/Ma7moud-Hatem/farmlens).
