# Four-Layer Offline Edge Architecture & System Contracts

**Evidence Status:** `[DESIGNED & PROTOTYPED]` (Bench hardware under integration; Flutter v0.3.0 UI prototyped with labeled demo/simulated states)

---

## 1. Local-First Network Boundary

All field sensing, quality gating, AI inference, storage, and farmer guidance execute inside a **100% Local Wi-Fi / Hotspot loop—Zero Internet Required**. Internet access is strictly optional for later approved export or versioned expert review. Model training and heavier representation experiments (e.g., PlantCLR, DINOv3) run offline on a workstation, never via uncontrolled self-retraining on the field node.

---

## 2. Four-Layer Architecture Overview

```text
+-----------------------------------------------------------------------------------+
|                 LOCAL WI-FI / HOTSPOT LOOP (ZERO INTERNET REQUIRED)               |
|                                                                                   |
|  [Layer 1: Field Acquisition]                                                     |
|   - RGB Camera + ArUco Reference Marker (CAD v004 Tree-Mounted Enclosure)         |
|   - Shallow & Deep Capacitive Soil Probes (Soil-Specific Gravimetric Calibration) |
|   - Physical Inline Hall-Effect Flow Meter                                        |
|   - Ambient Temperature & Humidity Sensor                                         |
|            | (Timestamped Local Sensor & Image Packets)                           |
|            v                                                                      |
|  [Layer 2: Edge Computing]                                                        |
|   - ESP32 Acquisition & Local Buffering (No Silent Defaults)                      |
|   - Raspberry Pi 4: Python FastAPI + SQLite Immutable Ledger                      |
|   - Input Schema Validation + Quality & Freshness Guard                           |
|   - Calibrated int8 TFLite Visual Inference (Temperature-Scaled)                  |
|            |                                                                      |
|            v                                                                      |
|  [Layer 3: Decision & Accountability]                                             |
|   - 4-Indicator Engine: [V] Visual, [W] Water, [Q] Quality, [A] Confidence        |
|   - Rule-Based Advisory Triage & Selective Abstention (Explicit Reason Codes)     |
|   - Living Plant Record (Same-Plant Temporal Alignment)                           |
|   - Metered Plot Water Ledger + Offline Expert Review Packet                      |
|            |                                                                      |
|            v                                                                      |
|  [Layer 4: Farmer Interface]                                                      |
|   - Offline Bilingual Arabic / English Flutter App (v0.3.0+)                      |
|   - Local Arabic Voice Guidance (Piper TTS — On-Device)                           |
|   - Explicit Data Provenance Badges: [REAL] / [SIMULATED] / [UNAVAILABLE]         |
+-----------------------------------------------------------------------------------+
  STRICT GUARDRAIL: Advisory-only. No automatic pesticide sprayers or valve actuators.
```

---

## 3. Layer-by-Layer Engineering Contracts

| Layer | Engineering Contract to Implement | Verification Evidence Required |
| :--- | :--- | :--- |
| **1. Acquisition** | Real camera frames and calibrated sensor readings carrying UTC timestamps, device IDs, and provenance tags | Reference captures, gravimetric calibration records, and fault traces |
| **2. Quality** | Capture mode, Laplacian blur/exposure/contrast, ArUco visibility, sensor freshness, and clock confidence | Fail / unplug / blur / retake test fixtures with prespecified expected states |
| **3. Inference** | Declared task, frozen model hash, verified input tensor shape, calibrated outputs, and explicit class map (`Healthy` vs `Disease`) | Known-input output verification before and after `int8` export + ECE/Brier calibration log |
| **4. Decision** | Separated `[V]` visual concern, `[W]` water status, `[Q]` quality, `[A]` action confidence, and selective abstention | Frozen threshold version (`gamma`), reason codes, and zero silent defaults |
| **5. Storage** | Immutable SQLite `cycle_id`, `plant_id`, `plot_id`, raw + calibrated values, model/config versions | Replayable audit log and expected-cycle denominator (`N_expected = H * 3600 / dt`) |
| **6. Application** | Bilingual Arabic/English UI + offline Piper TTS showing original evidence, uncertainty, history, and expert packets | Operator can unambiguously distinguish `real`, `simulated`, and `unavailable` states |

---

## 4. Hardware Specifications & Controlled Update Policy

- **Current Bench Prototype:** Raspberry Pi 4 + RGB Camera + 3D-printed CAD v004 enclosure (V-saddle & strap mount) + ESP32 microcontroller operating strictly at extra-low voltage (**3.3V–5V DC**).
- **Planned Node Budget:** Estimated **$50–$150 USD** (to be finalized via complete Bill of Materials).
- **Power Sizing Rule:** Solar panel and battery capacity are **not guessed in advance**—they will be sized strictly from measured full-node **Wh/day** consumption during bench endurance tests.
- **Controlled Human-in-the-Loop Model Updates:** Agronomist label corrections are stored in reviewed packets and never auto-retrain the field node. Updates deploy only through versioned, evaluated releases with rollback capability so every historical record traces to its exact model hash.
- **Offline vs. Expert Availability Boundary:** FarmLens prepares complete Expert Review Packets offline, clearly marking packets as `queued` vs. `sent`—an external agronomist responds only when an approved communication path is available.
- **Current App v0.3.0 Transparency Note:** The existing Flutter v0.3.0 prototype already separates visual foliage score (`Cv`) from soil stress (`Cs`) offline with bilingual UI and Piper Arabic voiceover (demonstrated with labeled simulated inputs); the next revision adds explicit `V/W/Q/A` quality badges and mandatory `Real / Simulated / Unavailable` provenance pills on every screen.
