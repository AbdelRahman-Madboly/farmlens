# Phase 1: Hardware-in-the-Loop (HIL) Verification Protocol

**Evidence Status:** `[ESTABLISHED LOGIC / PHASE 1 BENCH PROTOCOL]`  
**Scope Limit:** Phase 1 verifies that the hardware/software pipeline behaves honestly under injected faults using labeled simulated inputs. **It does NOT establish real-world disease accuracy, water savings, or yield impact.**

---

## 1. Purpose of Phase 1

Before deploying a single sensor into a live tomato trial, Phase 1 proves that the offline Raspberry Pi + ESP32 + FastAPI + SQLite + Flutter pipeline eliminates silent failures, preserves provenance tags, and enforces selective abstention under reproducible fault conditions.

---

## 2. Prewritten 7-Row Fault-Injection Acceptance Matrix

Each row is a prewritten acceptance criterion. Run it on the physical node with a recorded fixture and unique event ID, retain logs and screenshots, and mark completion only from actual logs (never report a row that has not been run).

| # | Injected Fault Scenario | FarmLens Acceptance Criterion | Legacy Prototype Behavior | Bench Status |
| :---: | :--- | :--- | :--- | :---: |
| **1** | **Moisture sensor disconnected / unplugged** | Explicit `Unavailable` for `W`; visual concern (`V`) still shown | Silently showed `50` as a reading | `[ ]` |
| **2** | **Stale sensor reading** | Flagged stale, evidence quality (`Q`) lowered, fusion blocked | Not checked | `[ ]` |
| **3** | **Blurred or dirty-lens image** | Quality Guard detects low Laplacian variance -> Abstain & request re-capture or cleaning | Not checked (ran unchecked guess) | `[ ]` |
| **4** | **Healthy plant at `0.99` confidence (`S = 0`)** | `V = 0.01`, no alarm | `R = 0.594`, false alarm (`>= 0.50`) | `[ ]` |
| **5** | **Model weights absent / missing** | Explicit `Unavailable` / simulation banner on every screen; abstain | Silent mock model fallback | `[ ]` |
| **6** | **Clock fault / timestamp replay** | Clock confidence lowered in `Q`, record tagged | Not checked | `[ ]` |
| **7** | **Storage full or sudden reboot** | Explicit warning and clean SQLite recovery without logged loss | Not checked | `[ ]` |

---

## 3. Quantitative Phase 1 Release Gate (`[PRESPECIFIED TARGET]`)

Progression to Phase 2 (live 12-week field trial) is gated strictly on measured bench evidence—never calendar dates:

1. **Fault Detection Completeness:** **100%** of injected faults across all fixtures explicitly flagged with zero silent defaults.
2. **24-Hour Endurance Reliability (`Eq. 21`):** Complete-cycle validity ratio:
   $$\frac{N_{\text{valid}}}{N_{\text{expected}}} \ge 0.95, \quad \text{where } N_{\text{expected}} = \frac{H \times 3600}{\Delta t}$$
   (reconciling scheduled intervals over $H = 24$ hours against valid immutable SQLite records).
3. **Measured Complete-Node Energy:** Direct watt-hour (`Wh/day`) measurement of the full running node (Raspberry Pi 4 + camera + ESP32 + sensors) rather than datasheet estimates—used to size any future solar/battery kit.
4. **Export & Calibration Integrity:** Known-input comparison confirming identical tensor/class mapping before and after `int8` TFLite quantization.
5. **Local Security Validation:** Pre-release tests verifying malformed observations, unauthorized settings changes, and timestamp replay are rejected and logged.
