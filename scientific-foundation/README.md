# FarmLens — Scientific Foundation & Research Blueprint
**الأساس العلمي والخطة البحثية الشاملة لمشروع FarmLens**

> **Project Title:** FarmLens: An Offline, Evidence-Separated Edge System for Tomato Crop Care and Accountable Irrigation  
> **Target Crop:** Tomato (*Solanum lycopersicum*) | **Mode:** 100% Offline Edge | **Policy:** Strictly Advisory-Only  
> **Researchers:** Mahmoud Hatem Mohammed & Peshoy Nesim Ayad — Egypt-Japan KOSEN (EJ-KOSEN), 10th of Ramadan City, Sharqia, Egypt  
> **Qualified Scientist / Advisor:** Dr. Hany Soliman El-Sayed Elnashar (Head of AI Program, EJ-KOSEN)  
> **Competition Context:** Regeneron ISEF (PLNT — Plant Sciences) & Egyptian Innovators Support Fund (ISF)  
> **Branch:** `feat/bilingual-ui-ai-voiceover`

---

## Core Scientific Principle

> **Separate the evidence. Verify its quality. Abstain when uncertain. Claim only what has been measured.**  
> **افصل الأدلة، تحقق من جودتها، امتنع عن التخمين عند الشك، ولا تدّعِ إلا ما تم قياسه فعلياً.**

FarmLens addresses a fundamental reliability failure in agricultural AI: models trained on controlled laboratory datasets collapse under real field conditions, and conventional systems collapse leaf photographs and soil moisture into a single fused "risk score" that confuses water stress with foliar disease. Following a source-code audit of our own first prototype—which exposed a mathematical flaw where a 99%-confident healthy plant triggered a false alarm (`R = 0.594 > 0.50`) alongside a silent `50%` sensor default—we redesigned the system around **Evidence Separation Before Decision Integration**, **Selective Abstention**, and **Claim Gating**.

---

## Strict Scientific Integrity & Claim-Gating Status

Every document in this folder strictly separates what is proven from what is planned:

| Status Tag | Meaning | What Falls Here in FarmLens |
| :--- | :--- | :--- |
| **`[ESTABLISHED]`** | Proven by source-code audit, exact mathematics, or logged bench logic | Code audit findings, `0.594 -> 0.01` mathematical proof (`c > 0.833` false-alarm zone), silent `50%` default discovery, Phase 1 HIL fault-injection logic |
| **`[DESIGNED]`** | Specified and engineered into the architecture/prototype | 4-layer offline edge stack (ESP32 + Raspberry Pi 4 + FastAPI + SQLite + int8 TFLite + offline Arabic/English Flutter v0.3.0), `V/W/Q/A` indicators, Quality Guard, Living Plant Record, Water Ledger |
| **`[PRESPECIFIED TARGET]`** | Fixed scientific endpoints for future testing (**not results**) | Phase 1 bench target (`N_valid / N_expected >= 0.95`, 100% faults flagged); Phase 2 12-week field trial (`Se_D >= 0.85`, `>= 20%` fewer false alerts, `Se_A - Se_D <= 0.03`, soil calibration `R^2 >= 0.94`) |
| **`[HYPOTHESIS]`** | Phase 3 future research locked behind Phase 2 evidence gates | Kinematic leaf-droop tracking, PINNs root-zone digital twin, On-device Test-Time Adaptation (SAR), Privacy-safe Federated Learning |
| **`[LITERATURE EVIDENCE]`** | Published prior work motivating the problem/design (**not FarmLens results**) | Lab-to-field drop (`99.35% -> 31.4%`), 8-pixel background shortcut (`49.0%`), 33-study leakage review, FAO-56, Topp dielectric law, SYMPATHIQUE |

**No field accuracy, water-saving percentage, or crop-yield results are claimed yet.**

---

## Folder Structure

```text
scientific-foundation/
├── README.md                                  # Master scientific index & claim-gating guide (this file)
├── 01-executive-summary/
│   ├── abstract-en.md                         # Publication-grade English abstract (243 words) & research question
│   └── abstract-ar.md                         # Arabic executive summary & farmer-friendly problem framing
├── 02-problem-and-mathematical-proof/
│   ├── quadruple-research-gap.md              # The 4 connected agricultural AI gaps, leakage crisis & Egypt context
│   └── fusion-defect-0594-proof.md            # Complete mathematical proof of the 0.594 bug & repaired V indicator
├── 03-methodology-and-architecture/
│   ├── evidence-separation-framework.md       # V, W, Q, A indicators, Quality Guard, Selective Abstention & ledgers
│   ├── four-layer-edge-architecture.md        # 4-layer offline hardware/software contracts & provenance tags
│   └── methodology-bilingual.md               # Full bilingual (AR/EN) methodology, zero-leakage splits & contribution
├── 04-experimental-protocol-and-plan/
│   ├── phase1-hil-verification.md             # Phase 1 Hardware-in-the-Loop (HIL) 7-row fault-injection protocol
│   ├── phase2-field-trial-protocol.md         # 12-week, 5-variant zero-leakage field trial & statistical plan
│   ├── rebuild-and-delivery-plan.md           # Green Earth 12-week rebuild blueprint, 12 evidence gates & governance
│   └── phase3-future-horizons.md              # Phase 3 conditional research hypotheses (H1–H4)
├── 05-scientific-atlas-and-references/
│   ├── literature-atlas.md                    # 7-pillar scientific reference atlas & structured bibliography
│   └── claim-gating-and-integrity-ledger.md   # Data classes, evidential limits & mandatory wording guardrails
├── 06-competition-and-outreach/
│   ├── isef-isf-presentation-and-scripts.md   # 12-slide ISEF blueprint, EN/AR video scripts & bilingual pitches
│   └── safety-and-advisory-policy.md          # Extra-low voltage safety (3.3V–5V DC), advisory-only & privacy policy
└── scripts/
    └── verify_fusion_math.py                  # Reproducible Python script verifying the 0.594 defect & fix
```

---

## Reproducing the Mathematical Proof

Run the bundled verification script directly from the repository root:

```bash
python scientific-foundation/scripts/verify_fusion_math.py
```

This prints the exact comparison table between the legacy linear fusion rule `R = 0.6c + 0.4S` and FarmLens's repaired disease-only probability sum `V = sum(p_k for k in D)`, confirming the `c > 0.833` false-alarm boundary and the `0.594 -> 0.01` drop for a 99%-confident healthy plant.
