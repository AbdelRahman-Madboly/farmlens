# Phase 2: Prospective 12-Week, Five-Variant Field Trial Protocol

**Evidence Status:** `[PRESPECIFIED TARGETS — NO FIELD RESULTS COLLECTED OR CLAIMED YET]`

---

## 1. Study Design Summary

- **Crop:** Tomato (*Solanum lycopersicum*).
- **Duration:** Prospective **12-week** supervised greenhouse/field trial (extended rather than weakened if season, permissions, or hardware delay a gate).
- **Site & Supervision:** Single confirmed tomato site supervised with a crop-science expert / agronomist.
- **Evaluation Principle:** All eligible system variants are evaluated on **one locked final test set** with matched training budgets where the task permits.

---

## 2. Five-Variant Ablation Design

| Variant | Inputs & Decision Mechanism | Scientific Purpose |
| :---: | :--- | :--- |
| **A — Vision Only** | Calibrated visual classifier and visual concern (`V`) only | Primary visual-AI baseline |
| **B — Sensors Only** | Two-depth soil moisture, flow meter, and ambient environmental rules (no pathogen diagnosis) | Evaluates non-visual advisory evidence on a shared advisory endpoint or reported separately |
| **C — Fixed Integration** | Prespecified fixed fusion rule / fixed weights combining comparable visual and environmental inputs | Conventional multi-modal fusion baseline |
| **D — FarmLens (Proposed)** | Calibrated visual evidence (`V`), two-depth water & flow (`W`), Quality & Freshness Guard (`Q`), and selective abstention (`A`) | Proposed quality-aware evidence-separated architecture |
| **D− (No Quality Gates)** | Identical inputs and model to Variant D, with image-quality and sensor-freshness gates disabled | Ablation isolating the exact net contribution of the Quality Guard |

*Note on Late Fusion within Variant D:* A regularized late-fusion model may be evaluated inside Variant D for a prespecified shared endpoint (fitted on training data, calibrated on validation data, frozen before testing). It does **not** replace the four farmer-facing separated indicators.

---

## 3. Prespecified Primary Endpoints (Targets — NOT Results)

| Metric | Symbol | Prespecified Target | Notes |
| :--- | :---: | :---: | :--- |
| **Pooled Disease Sensitivity** | `Se_D` | **`>= 0.85`** (`>= 85%`) | Evaluated on locked plant-grouped test set |
| **Relative False-Alert Reduction vs. Vision Only (A)** | `Delta_FA` | **`>= 20%`** (`>= 0.20`) | Measures reduction in unnecessary disease alarms |
| **Maximum Allowed Sensitivity Loss from Abstention** | `Se_A - Se_D` | **`<= 0.03`** | Ensures abstention does not hide true disease cases |
| **Soil Probe Gravimetric Calibration Fit** | `R^2` | **`>= 0.94`** | Soil-specific calibration against oven-dry/reference gravimetric VWC across multiple moisture states |

### Additional Mandatory Reported Outcomes
- **Abstention Coverage & Selective Risk:** Proportion of accepted vs. abstained cases, itemized by reason code, plus expert-review workload.
- **Temporal Registration Acceptance Rate:** Proportion of same-plant frame pairs passing vs. failing ArUco/piecewise-affine geometric alignment gates.
- **Calibration Quality:** Expected Calibration Error (ECE) and Brier score computed on the exact deployed `int8` model.
- **Water Productivity (`kg/m³`):** Computed strictly as `marketable yield (kg) / measured applied irrigation (m³)` **only if harvest measurements are collected**.
- **System Uptime, Maintenance, and Full-Node Energy (`Wh/day`).**

---

## 4. Zero-Leakage Data & Statistical Protocol

1. **Independent Labeling:** Agronomist assigns labels blinded to model outputs, logging certainty and disagreements; partial laboratory confirmation is performed on a feasible subset of disputed samples.
2. **Intentional Hard Cases:** Abiotic stress mimics (water/nutrient deficit), mixed symptoms, unknown conditions, and degraded captures are deliberately captured and logged.
3. **Pre-Augmentation Grouping:** Assign `plant_id`, `session_id`, `plot_id`, and near-duplicate clusters **before** any augmentation or splitting.
4. **Frozen Splits:** Partition whole plot-date/plant groups into:
   - **Training set** (model fitting),
   - **Calibration / threshold validation set** (Temperature Scaling `T`, abstention threshold `gamma`, quality thresholds),
   - **Locked final test set** (manifest + SHA checksum frozen; zero tuning permitted).
   - *(Optional external extension: second site or second season when feasible.)*
5. **Confidence Intervals:** Cluster-bootstrap CIs calculated at the **plant level** for disease metrics and at the **independent plot level** for irrigation outcomes.
6. **Honest Reporting Rule:** An honest negative integration result or inconclusive water trial is a valid scientific outcome; an unsupported accuracy or sustainability number is not.
