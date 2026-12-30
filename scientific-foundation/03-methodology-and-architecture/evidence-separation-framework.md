# Evidence Separation Framework & Decision Logic

**Evidence Status:** `[DESIGNED]`

---

## 1. Three Governing Methodological Principles

1. **Evidence Separation Before Decision Integration:** A camera observes visible leaf tissue symptoms; soil probes measure root-zone electrical responses calibrated to water content; a flow meter measures delivered irrigation volume. Because biotic and abiotic stresses produce overlapping symptoms (Poblete et al., 2023; Mahlein, 2016) and weather/soil indicate favorable risk rather than pathogen presence (Krause et al., 1975; Madden et al., 1978), these signals must never be collapsed into an opaque scalar score.
2. **Abstention Over Guessing:** Deep-learning calibration degrades under dataset shift (Guo et al., 2017; Ovadia et al., 2019). Grounded in selective classification theory (Chow, 1970; Geifman & El-Yaniv, 2017), FarmLens refuses unreliable predictions when image quality, sensor freshness, or confidence fails validation gates.
3. **Claim Gating:** Every reported claim must trace directly to a completed, logged experiment or reproducible audit/calculation—preventing the leakage-inflated claims documented across agricultural AI literature (Kapoor & Narayanan, 2023; Jelali, 2026).

---

## 2. The Four Independent Indicators (`V`, `W`, `Q`, `A`)

| Indicator | Code | Technical Definition | Farmer-Facing Interpretation | What It Is NOT |
| :--- | :---: | :--- | :--- | :--- |
| **Visual Concern** | **`V`** | Calibrated probability mass strictly over supported disease classes (`V = sum_{k in D} p_k`) after Temperature Scaling on the deployed `int8` model | A supported visible symptom pattern is present; inspect the highlighted area or request expert review | Not a laboratory pathogen confirmation |
| **Root-Zone Water Status** | **`W`** | Soil-specific gravimetrically calibrated shallow (`S_sh`) and deep (`S_dp`) root-zone readings, trends, and inline flow-meter volume (`F_t`) | Shows the root-zone moisture profile by depth (distinguishing dry surface crust from deep root thirst) plus actual liters delivered | Not a disease diagnosis; adequate moisture does not exclude disease |
| **Evidence Quality** | **`Q`** | Image sharpness (Variance of the Laplacian, Pech-Pacheco et al., 2000), exposure, contrast, ArUco visibility, sensor freshness timestamps, and supported-crop checks | Tells the farmer whether the photo and sensor readings are usable, degraded, stale, or unavailable | Not proof of plant health |
| **Action Confidence** | **`A`** | Rule-based triage combining `V`, `W`, and `Q` with selective abstention threshold `gamma` and explicit reason codes | Issues a reasoned advisory action, requests lens cleaning/recapture, or generates an offline Expert Review Packet | Not a substitute for underlying evidence; never triggers autonomous spraying or irrigation |

---

## 3. Quality Guard & Selective Abstention Rules

Before visual inference or temporal comparison is trusted, the Quality Guard checks:
- **Optical Sharpness:** Variance of the Laplacian to detect blur or lens contamination (dust/fog/motion). Because dust, fog, leaf motion, and focus failure can look similar, the alert reports **degraded image quality** and recommends inspection/cleaning rather than naming an unverified physical cause.
- **Exposure & Contrast:** Rejects overexposed glare or underexposed frames.
- **Marker & Overlap Check (Temporal Mode):** Verifies ArUco marker visibility, local piecewise-affine registration error, and overlap thresholds before showing a lesion-change score.
- **Sensor Freshness & Plausibility:** Checks UTC timestamps, clock confidence, drift flags, and open-circuit/unplugged states. Missing sensors are explicitly marked `Unavailable`—**zero silent defaults**.

---

## 4. Illustrative Decision Scenario (Not a Field Result)

- **Scenario:** A tomato leaf appears mottled compared to its reference frame. The shallow probe reads dry, the deep probe remains within its calibrated advisory range, and no irrigation event is logged.
- **FarmLens Behavior:** Keeps `V` (visual concern) and `W` (uneven root-zone moisture profile) strictly separate; checks `Q` (image/sensor validity); advises capturing a comparable photo and requesting expert review if needed. It does **not** assume extra irrigation will cure a foliar symptom, nor does it misclassify surface dryness as a fungal outbreak.

---

## 5. Living Plant Record & Accountable Water Ledger

### Living Plant Record (Temporal Monitoring)
- Tracks fixed **sentinel plants** (supplemented by guided smartphone scouting) using an **ArUco** marker and plant ID (`plant_id`).
- Applies local piecewise-affine registration and candidate lesion segmentation only when geometric alignment, overlap, and image quality pass thresholds fixed during a pilot.
- Logs the **acceptance and rejection rate** of temporal comparisons as an explicit scientific metric rather than hiding failed alignments.
- Distinguishes between recommendation, farmer acknowledgment/action, and measured outcome—an acknowledgment is never treated as proof that an action occurred.

### Metered Plot Water Ledger
- Combines **two-depth calibrated soil moisture probes** (depths chosen with crop-science expert per soil texture, rooting depth, and irrigation method) with a physical **inline flow meter**.
- Connects atmospheric water demand context (`ETc = Kc * ETo`, FAO-56 / Rev. 1, Allen et al., 1998; Pereira et al., 2025—noting that full Penman-Monteith requires radiation and wind beyond onboard temp/humidity) with **actual delivered liters**.
- Calculates **Water Productivity** (`WP = Marketable Yield / Applied Irrigation Volume`, in `kg/m³`, Molden et al., 2010) **only when harvest measurements exist**.
- Flags flow anomalies (mismatch between flow volume and expected root-zone response) with an **"Inspect irrigation line"** prompt—never an unverified "confirmed leak" claim.
