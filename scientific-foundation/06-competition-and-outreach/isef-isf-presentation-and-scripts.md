# Competition Package: ISEF / ISF Presentation Blueprint, Video Scripts & Pitches

**Competition Targets:** Regeneron ISEF (PLNT — Plant Sciences) & Egyptian Innovators Support Fund (ISF)  
**Design Identity:** Deep Brand Emerald `#0B3D2E` | Accent Leaf Green `#16A34A` | Water Blue `#0284C7` | Evidence Amber `#D97706` | Fault Crimson `#DC2626` | Porcelain `#F7FAF8`

---

## 1. 12-Slide Regeneron ISEF Presentation Structure

| Slide | Focus | Status Pill | Key Visual / Anchor |
| :---: | :--- | :--- | :--- |
| **01** | Title & Identity | `[DESIGNED]` | Split Emerald Hero + CAD v004 Tree-Mount Visual + EJ-KOSEN / Advisor Metadata |
| **02** | The Problem: Lab-to-Field Collapse | `[LITERATURE EVIDENCE]` | Bar chart: `99.35%` Lab vs. `31.4%` Field (`-67.95%` drop, Mohanty et al., 2016) |
| **03** | Audit Discovery: The `0.594` False Alarm Bug | `[ESTABLISHED]` | Two-panel chart: Legacy `0.594` vs. Repaired `0.01` + False Alarm Zone (`c > 0.833`) |
| **04** | Research Question & Evidence Separation | `[DESIGNED]` | Evidence Separation Prism splitting `X_t` into `[V]`, `[W]`, `[Q]`, `[A]` |
| **05** | Four-Layer Offline Edge Architecture | `[DESIGNED & PROTOTYPED]` | 4-layer diagram inside dashed Local Wi-Fi boundary + labeled hardware concept render |
| **06** | Two-Depth Water Accountability & Quality Guard | `[DESIGNED]` | Root-zone cross-section + flow meter alongside abstention decision gate flowchart |
| **07** | Live App v0.3.0 Showcase (Part 1) | `[DESIGNED & PROTOTYPED]` | Dark-canvas smartphone showcase: Healthy (AR), Water Stress Only (EN), Late Blight + Piper Arabic TTS (AR) |
| **08** | Live App v0.3.0 Showcase (Part 2): Plant History | `[DESIGNED & PROTOTYPED]` | Auto-discovery -> Observation ledger -> Living Plant Record -> Offline Expert Review |
| **09** | Phase 1 HIL Verification & Fault Injection | `[ESTABLISHED LOGIC]` | Fault-injection matrix (`Probe Unplugged`, `99% Healthy`, `Blurred Lens`, `Missing Model`) |
| **10** | Phase 2 Zero-Leakage 12-Week Field Trial | `[PRESPECIFIED TARGETS]` | 5-variant ablation (`A, B, C, D, D-`) + 4 Amber KPI gauges (`>=85%`, `>=20%`, `<=0.03`, `R^2 >= 0.94`) |
| **11** | Safety, Egypt Vision 2030 & Phase 3 Roadmap | `[HYPOTHESES]` | `3.3V-5V DC` safety + advisory-only + 4 Phase 3 nodes (Droop, PINNs, TTA, Federated) |
| **12** | Conclusion, Integrity Matrix & References | `[ESTABLISHED]` | *"Separate evidence. Verify quality. Abstain when uncertain. Claim only what is measured."* |

---

## 2. Two-Minute Competition Video Structure (Balanced 50/50 Two-Speaker Format)

### Video 1 — Full Scientific Project Overview (~2:00, ~283 words EN / ~265 words AR)
- **Focus:** Lab-to-field gap (`99.35% -> 31.4%`), prototype audit exposing `0.594` defect, Evidence Separation (`V, W, Q, A`), offline ESP32 + Raspberry Pi architecture, Quality Guard & abstention, Living Plant Record & Water Ledger, HIL verification, and Phase 2 targets (`>=85%` sensitivity, `>=20%` fewer false alerts).
- **Closing Anchor:** *"FarmLens tells the farmer what it sees, what it doesn't know, and what to check next. Four evidences. One honest decision."*

### Video 2 — Prototype & Live Fault-Injection Demo (~2:00, ~279 words EN / ~260 words AR)
- **0:00–0:20 (Hook & Hardware Tour):** Show 4-layer offline prototype (RGB camera + ArUco marker, 2-depth soil probes, inline flow meter, ambient sensor).
- **0:20–0:48 (Layers 1 & 2):** Show ESP32 timestamped reading (zero silent defaults), two soil depths separating surface crust from roots, inline flow meter, and local Wi-Fi link to Raspberry Pi 4 (FastAPI, SQLite, quantized edge model).
- **0:48–1:20 (Live Fault Injection):**
  1. Blur/cover lens -> Quality Guard detects low Laplacian variance -> blocks classifier -> prompts lens cleaning & recapture.
  2. Unplug soil probe -> system explicitly flags `Unavailable` instead of faking `50%`, while keeping visual monitoring active.
- **1:20–2:00 (App & Traceability):** Show offline Arabic/English Flutter app + local Piper voice guidance + immutable history log. Leave any active `SIMULATED / MOCK` badge clearly visible during recording for full transparency.

---

## 3. Concise 40-Second Bilingual Elevator Pitches

### English (International Judges & Industry Partners)
> "Common smart-farming systems collapse leaf photos and soil readings into one risk score—and end up mistaking thirst for disease, triggering false alarms. FarmLens runs 100% offline on an ESP32 and Raspberry Pi and strictly separates four questions: what the image shows (`Visual Concern`), the water state at two root depths (`Water Status`), how reliable the inputs are (`Evidence Quality`), and whether we are confident enough to act (`Action Confidence`). When a lens blurs or a sensor drops, it abstains instead of guessing. Our Phase 2 field trial targets at least 85% disease sensitivity with at least 20% fewer false alerts than vision alone—delivering honest, advisory-only Arabic guidance for smallholder growers."

### العربية (اللجان المحلية والشركاء)
> «في الحقل، أعراض العطش ونقص العناصر والمرض قد تبدو متشابهة؛ وعندما تدمج الأنظمة التقليدية الصورة مع رطوبة التربة في رقم خطر واحد، قد تصدر إنذار مرض كاذب لنبتة سليمة وتُهدر المياه والمبيدات. مشروع **FarmLens** هو نظام حافة يعمل 100% بدون إنترنت على **ESP32** و **Raspberry Pi** ويفصل الأدلة إلى أربعة مؤشرات مستقلة: القلق البصري، وحالة مياه الجذور على عمقين مع عداد تدفق فعلي، وجودة الدليل، وثقة القرار. وإذا تشوشت العدسة أو فُصل الحساس، يمتنع النظام عن التخمين بدلاً من اختراع أرقام. ونستهدف في التجربة الحقلية (12 أسبوعاً) حساسية كشف أمراض لا تقل عن 85% وخفض الإنذارات الكاذبة بنسبة لا تقل عن 20% مقارنة بالرؤية وحدها.»
