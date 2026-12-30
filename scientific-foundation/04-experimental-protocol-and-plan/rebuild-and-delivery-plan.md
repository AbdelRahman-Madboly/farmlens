# FarmLens Green Earth Rebuild & 12-Week Delivery Blueprint

**Baseline Reference Date:** 17 October 2026 | **Schedule Model:** 12 weeks from confirmed kickoff (governed by evidence gates, not fixed dates)

---

## 1. Strategic Rebuild Decisions

| Decision Area | Agreed Default | Release / Gate Condition |
| :--- | :--- | :--- |
| **Study Scope** | One supervised tomato site; visible disease concerns and accountable irrigation advice | Agronomist confirms crop, site conditions, label taxonomy, and field access |
| **National Framework** | Egypt Vision 2030 (water-use accountability, soil protection, agricultural modernization) | Map every claim to measured outcomes; never imply official endorsement |
| **Competition Target** | Regeneron ISEF (PLNT) & Egyptian Innovators Support Fund (ISF) | Verify exact seasonal call, eligibility rules, and current deadlines |
| **Evidence Standard** | Existing prototype docs/papers treated as baseline artifacts, not proven field results | Every performance number traces to a logged, completed experiment |
| **Execution Cadence** | 12-week delivery plan through staged evidence gates | Field access and approval gates govern actual calendar dates |

---

## 2. Preserving Existing Foundations vs. Required Repairs

### Keep & Reuse
- Existing Flutter mobile app foundation (connection screens, dashboard, alerts, camera view, history/export, editable settings, bilingual AR/EN + local Piper TTS voiceover in v0.3.0).
- Local Python FastAPI service, camera abstraction, recurring capture/inference loop, and SQLite observation history with image references.
- Independent multi-node cloud platform repository remains **dormant** until multiple operational physical nodes justify aggregation.

### Repair & Build
- Replace simulated sensing with real calibrated ESP32 acquisition (two-depth probes, inline flow meter, ambient temp/humidity) carrying explicit `Real / Simulated / Unavailable` tags.
- Permanently eliminate the legacy `0.594` linear fusion rule and silent `50%` moisture default.
- Enforce Quality & Freshness Guard, Temperature Scaling calibration on `int8` export, selective abstention, Living Plant Record, and Metered Water Ledger.
- Confirm hardware mounting, thermal stability, enclosure sealing, and measured full-node `Wh/day` before adding solar hardware.

---

## 3. Staged Evidence Gates (12-Gate Delivery Progression)

Progression strictly obeys **evidence-driven gating**: if a gate slips due to season, hardware, or lab access, the schedule extends rather than lowering scientific standards.

| Gate | Stage | Deliverable & Pass Criterion |
| :---: | :--- | :--- |
| **G1** | Scope & Site Lock | Written agreement with agronomist on tomato site, label taxonomy, and ethics/safety |
| **G2** | Audit & Math Repair | Codebase audit complete; legacy `0.594` rule replaced by `V = sum_{k in D} p_k`; zero silent defaults |
| **G3** | Acquisition Contract | ESP32 -> Pi 4 real sensor ingestion with UTC timestamps, device IDs, and schema validation |
| **G4** | Quality Guard | Laplacian blur, exposure, contrast, ArUco check, and sensor freshness gates tested on fixtures |
| **G5** | Phase 1 HIL Gate | 100% injected faults flagged across 7-row matrix; 24-hour bench test `N_valid / N_expected >= 0.95`; full-node `Wh/day` measured |
| **G6** | Soil & Flow Calibration | Gravimetric soil-specific calibration achieving target `R^2 >= 0.94` + flow meter volume verification |
| **G7** | Model Export & Calibration | Compact local model exported to `int8` TFLite; tensor/class parity verified; Temperature Scaling fitted |
| **G8** | UI & Offline Provenance | Flutter app displays `V/W/Q/A`, offline Arabic text/voice, and unmistakable `Real/Simulated/Unavailable` tags |
| **G9** | Prospective Data & Splits | Sentinel tomato data + blinded agronomist labels collected; grouped splits (`plant_id`, `session_id`, `plot_id`) + checksums frozen |
| **G10** | Five-Variant Evaluation | Variants `A`, `B`, `C`, `D`, `D-` evaluated once on locked test set with cluster-bootstrap CIs |
| **G11** | Water & Plant Ledger Audit | Temporal registration acceptance rate, flow-anomaly audit, and Water Productivity (`kg/m³` if harvest collected) logged |
| **G12** | Competition & Publication Package | Final paper, poster, video demos, and experiment register verified against Claim-Gating ledger |

---

## 4. Experiment Register, Reproducibility & Risk Control

- **Experiment Register Fields:** Every experiment logs an immutable ID, date range, researcher, objective, approval references, dataset/split version + checksum, model hash, configuration, hardware identity, raw measurements, analysis method, exclusions, uncertainty, and interpretation.
- **Replayable Releases:** Each release bundles replay fixtures and a manifest so another team member can regenerate principal outputs; raw records remain read-only after capture.
- **Sentinel Sampling Limit:** One fixed camera tracks representative sentinel plants, not spatial variability across an entire large farm.
- **Leaf Deformation & Rejection Rate:** Compound tomato leaves curl and move; high registration rejection rates are reported transparently rather than suppressed.
- **Low-Cost Sensor Drift:** Capacitive probes drift with soil salinity, texture, and temperature; periodic repeatability checks and drift flags are mandatory.
