# Claim-Gating & Scientific Integrity Ledger

This ledger defines what each data class in FarmLens **can** and **cannot** prove, protecting every paper, poster, pitch, and repository README from overclaiming.

---

## 1. Data Classes & Evidential Limits

| Data Class | Source | What It CAN Establish | What It CANNOT Establish |
| :--- | :--- | :--- | :--- |
| **Literature Evidence** | Peer-reviewed papers & preprints in the Reference Atlas | Why the problem is quantitatively severe; methodological rationale; prior art | FarmLens system accuracy, reliability, or agricultural impact |
| **Audit & Arithmetic Evidence** | Source-code audit of initial FarmLens node/app + reproducible script (`verify_fusion_math.py`) | Existence of specific defects (`0.594` false alarm, `c > 0.833` boundary, silent `50%` default) and mathematical validity of the `V` fix | Field sensitivity, false-alert rate, or farm water savings |
| **Simulated / Fault-Injected Evidence (Phase 1 HIL)** | Labeled mock sensor streams & degraded images run through the real Pi/ESP32 pipeline | That programmed gates, abstention rules, provenance tags, and logging respond honestly under injected failure | Real-world disease classification accuracy, water savings, or yield gains |
| **Prospective Field Evidence (Phase 2)** | Future 12-week supervised tomato trial with calibrated probes, flow meter, and blinded agronomist labels | Sensitivity, false-alert reduction, abstention coverage, and water productivity within the sampled site/season | Generalization to other sites/seasons without external validation (**NOT COLLECTED YET**) |

---

## 2. Mandatory Wording Guardrails

| Sensitive Phrase | Allowed Usage in FarmLens | Prohibited Overclaim |
| :--- | :--- | :--- |
| **"FarmLens prevents false alarms."** | Restricted strictly to the proven mathematical mechanism (`0.594 -> 0.01` for a healthy plant) and architectural design intent. | Claiming a measured field false-alert reduction before Phase 2 logs exist. |
| **"FarmLens uses calibrated probabilities."** | Specifying Temperature Scaling as the designed calibration mechanism to be fitted on validation data and evaluated via ECE/Brier on the deployed `int8` model. | Claiming an achieved ECE or guaranteed field calibration before local validation. |
| **"20% fewer false alerts & 85% sensitivity."** | Always labeled explicitly as **Phase 2 Prespecified Targets (Not Results)**. | Presenting targets as measured experimental achievements. |
| **"Aligned with Egypt Vision 2030."** | Stated as a design intention evaluated through measurable resource-efficiency outcomes. | Implying official government certification, approval, or endorsement. |
| **"Flow anomaly detected."** | Displays **"Inspect irrigation line"** prompt. | Claiming a confirmed pipe leak or automated valve shutoff. |
| **"Visual Concern (V)."** | Communicates a supported visible symptom pattern requiring farmer inspection or expert review. | Claiming a laboratory-grade pathogen diagnosis. |

---

## 3. Mandatory Runtime Provenance Tags

Every stored SQLite record, API payload, exported CSV/JSON, and Flutter UI screen must carry one of exactly three explicit provenance states:
- **`REAL`** — Live measurement from calibrated physical hardware.
- **`SIMULATED`** — Replay, benchmark fixture, or demonstration stream.
- **`UNAVAILABLE`** — Sensor disconnected, stale, out-of-range, or model offline (triggers explicit abstention; zero silent defaults).
