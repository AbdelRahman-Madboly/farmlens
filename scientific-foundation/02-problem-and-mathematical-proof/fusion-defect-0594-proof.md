# Mathematical Proof: The Legacy 0.594 Fusion Defect & Repaired Formulation

**Evidence Status:** `[ESTABLISHED — SOURCE-CODE AUDIT & EXACT ARITHMETIC]`

---

## 1. Source-Code Audit Findings (Initial Prototype)

An audit of the initial FarmLens node and application codebase (`FarmLens-node/firmware/src/main.cpp`, `rpi/fusion.py`, `inference.py`, `camera.py`, `api.py`, `config.py`, `logger.py`, `schema.py`) exposed four concrete baseline defects that we documented transparently instead of hiding:

1. **Broken Linear Fusion Rule (`0.594` False Alarm):** The legacy risk score combined the classifier's top-class confidence `c` with soil stress `S` without checking whether the top class was `Healthy` or `Diseased`.
2. **Silent Sensor Default (`50%` Moisture):** When a soil probe was unplugged or failed, the firmware/pipeline silently substituted a default value of `50%` moisture instead of flagging missing data.
3. **Simulated Sensor Inputs:** Early prototype telemetry relied on mock sensor streams without explicit UI/log provenance tags (`real` / `simulated` / `unavailable`).
4. **Silent Model Fallback:** Missing or failed AI model inference fell back silently rather than raising an explicit `Unavailable` state and abstaining.

Publishing these defects, instead of hiding them, is itself part of the scientific method.

---

## 2. Exact Mathematical Proof of the Legacy Defect

### Legacy Rule
Let:
- $c = \max_k p_k$ be the confidence of the highest-probability class returned by the visual classifier, regardless of class identity.
- $S \in [0, 1]$ be the normalized soil stress score ($S = 0$ means zero soil stress / optimal moisture).
- Alarm threshold: $R \ge 0.50$.

The legacy fusion rule computed:

$$R_{\text{legacy}} = 0.6 \cdot c + 0.4 \cdot S$$

### Proof of False Alarm on a 99%-Confident Healthy Plant
Suppose the plant is completely healthy ($p_{\text{healthy}} = 0.99$, total disease probability $= 0.01$) and soil conditions are optimal ($S = 0.0$):

$$R_{\text{legacy}} = 0.6 \times 0.99 + 0.4 \times 0.0 = 0.594$$

Since $0.594 \ge 0.50$, the legacy system fires a **false disease alarm** for a plant the vision model is 99% certain is healthy under zero soil stress.

### Exact False-Alarm Threshold Boundary
Setting $S = 0$ and solving $0.6 \cdot c \ge 0.50$:

$$c \ge \frac{0.50}{0.60} = \frac{5}{6} \approx 0.8333$$

**Consequence 1:** Even with zero soil stress ($S = 0$), **every healthy plant classified with confidence $c > 0.833$ triggers a false disease alarm**.  
**Consequence 2 (Semantic Indistinguishability):** Because $c = \max_k p_k$ discards class identity, a `0.99`-confident **healthy** plant and a `0.99`-confident **late-blight** plant receive the exact same score (`0.594`).  
**Consequence 3 (Incurable by Re-Weighting):** For any linear rule $R = w_1 c + w_2 S$ with $w_1 > 0$, increasing confidence in the `Healthy` class strictly increases the disease risk score $R$. Therefore, **no choice of linear weights can repair the formula**—the semantic structure itself is broken.

---

## 3. Comparison Table: Legacy Fusion vs. FarmLens Repaired Visual Concern (`V`)

| Healthy-Class Confidence (`c`) | Soil Stress (`S`) | `R_legacy = 0.6c + 0.4S` | Legacy Alarm (`>= 0.50`)? | FarmLens `V = sum(p_k, k in Disease)` | FarmLens Decision |
| :---: | :---: | :---: | :---: | :---: | :--- |
| `0.60` | `0.0` | `0.360` | No | `<= 0.40` | Uncertain -> Abstain / Review |
| `0.80` | `0.0` | `0.480` | No | `<= 0.20` | Low visual concern |
| `0.84` | `0.0` | `0.504` | **YES (False Alarm)** | `<= 0.16` | Safe / Low concern |
| `0.90` | `0.0` | `0.540` | **YES (False Alarm)** | `<= 0.10` | Safe / Low concern |
| `0.99` | `0.0` | `0.594` | **YES (False Alarm)** | `<= 0.01` | **Safe — No Alarm (98.3% drop in false risk)** |

---

## 4. Repaired Mathematical Formulation (`[DESIGNED]`)

Let the observation vector at time $t$ be:

$$X_t = (I_t, S_{\text{sh},t}, S_{\text{dp},t}, F_t, M_t, T_t)$$

where $I_t$ is the RGB image, $S_{\text{sh},t}$ and $S_{\text{dp},t}$ are shallow and deep calibrated soil readings, $F_t$ is metered flow volume, $M_t$ is ambient metadata (temperature/humidity), and $T_t$ is timestamp/provenance metadata.

After post-hoc **Temperature Scaling** calibration (fitted on validation data for the exact deployed `int8` model), let $p_k$ denote the calibrated probability of class $k$, and let $D$ be the set of supported disease classes ($\text{Healthy} \notin D$).

FarmLens defines **Visual Concern ($V$)** strictly over disease classes:

$$V = \sum_{k \in D} p_k$$

For the same 99%-confident healthy plant ($p_{\text{healthy}} = 0.99$):

$$V = 1 - 0.99 = 0.01$$

**Guaranteed Mathematical Property (`[ESTABLISHED]`):** Confidence in the `Healthy` class can **never** increase $V$. Note that this establishes the mathematical prevention of this failure mechanism; it does **not** by itself claim field sensitivity or field false-alert rates, which are tested in Phase 2.

### Selective Abstention Gate (`Eq. 7`)
The system issues a visual advisory only when both image quality and calibrated confidence pass prespecified validation thresholds:

$$h(x) = \mathbf{1}\left[ Q_{\text{img}} = \text{Pass} \;\land\; \max_k p_k \ge \gamma \right]$$

When $h(x) = 0$, FarmLens explicitly **abstains** and emits a concrete reason code (e.g., `BLUR_DETECTED`, `SENSOR_UNAVAILABLE`, `LOW_CONFIDENCE_REFER_EXPERT`).

### Verification Script
Run `python scientific-foundation/scripts/verify_fusion_math.py` to independently reproduce all values in this document.
