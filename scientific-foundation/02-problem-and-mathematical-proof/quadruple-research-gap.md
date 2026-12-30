# Problem Statement & The Quadruple Research Gap

**Evidence Status:** `[LITERATURE EVIDENCE]` (motivating studies) & `[DESIGNED]` (FarmLens architectural responses)

---

## 1. Agricultural & National Context (Egypt)

- **Global Crop Losses:** Plant pests and diseases account for up to **40%** of global crop losses (FAO estimate).
- **Tomato Importance in Egypt:** Tomato (*Solanum lycopersicum*) is an economically vital crop. Project problem-statement figures cite Egypt among the world's largest producers at approximately **6.8–7.5 million tonnes/year** across **~375,276 ha (~375,000 ha)** *(verify latest official FAOSTAT year/definition before formal competition printing)*.
- **Water Constraint:** Egypt operates under a fixed Nile allocation cited as **55.5 billion m³/year**, with agriculture accounting for roughly **70–80%** of water use *(verify latest official figures before printing)*.
- **Smallholder Reality:** Smallholder farmers often lack rapid laboratory diagnostics, on-call agronomists, and reliable field internet connectivity. Every false disease alarm wastes fungicides, water, and margins.
- **Egypt Vision 2030 Context:** FarmLens aligns in design intent with agricultural modernization, soil protection, food security, and accountable resource use under Egypt Vision 2030. Alignment must be demonstrated via measured outcomes—no government endorsement or certification is claimed.

---

## 2. The Quadruple Research Gap

| # | Research Gap | Quantified Literature Evidence (`[LITERATURE EVIDENCE]`) | FarmLens Architectural Response (`[DESIGNED]`) |
| :--- | :--- | :--- | :--- |
| **1** | **Field-Generalization Collapse & Capture Bias** | PlantVillage (54,306 lab images) achieves **99.35%** accuracy in controlled settings but collapses to **31.4%** on external field images (Mohanty et al., 2016) and ~32–48% on field sets like PlantDoc (Singh et al., 2020; Xu et al., 2024). A random forest given only **8 background pixels** (no leaf) achieves **49.0%** across 38 classes vs. **2.6%** chance (Noyan, 2022). | Treat field generalization as an empirical local question. Benchmark a compact local supervised baseline alongside modern representation candidates (PlantCLR, Shah et al., 2026; frozen DINOv3, Siméoni et al., 2025) under strict plant-grouped splits. Never inherit external benchmark accuracy. |
| **2** | **Causal Confounding & Broken Signal Fusion** | Biotic stresses (early/late blight) and abiotic mimics (drought, salinity, nutrient deficit) produce overlapping visual symptoms (Poblete et al., 2023; Mahlein, 2016). Classic models (BLITECAST, Krause et al., 1975; FAST, Madden et al., 1978) model weather as *favorable risk*, not pathogen diagnosis. Furthermore, our own prototype audit proved linear fusion (`R = 0.6c + 0.4S`) alarms on a 99%-healthy plant (`0.594`). | Enforce **Evidence Separation Before Decision Integration**: preserve four independent indicators (`V`, `W`, `Q`, `A`). Compute `V` strictly over disease classes. Treat soil water as environmental/irrigation evidence, never pathogen confirmation. |
| **3** | **Single-Frame Blindness & Non-Rigid Leaf Deformation** | A single photograph cannot tell whether a lesion is expanding, stable, or responding to action. SYMPATHIQUE (Anderegg et al., 2024) tracked flat wheat leaves, whereas compound tomato leaflets rotate, curl, and deform non-rigidly (Chebrolu et al., 2021). | Build a **Living Plant Record** combining an **ArUco** reference marker (Garrido-Jurado et al., 2014, 2026), local piecewise-affine registration, candidate lesion segmentation (informed by PlantSeg, Wei et al., 2026), and a strict **geometric rejection gate**. Report acceptance/rejection rates explicitly. |
| **4** | **Depth Blindness & Unaccounted Irrigation** | A single surface probe confuses rapid surface evaporation with true root-zone thirst. Raw capacitive readings are not volumetric water content (VWC) without soil-specific calibration (Topp et al., 1980; Schwamback et al., 2023). Moisture alone does not measure applied liters or water productivity (Molden et al., 2010). | Deploy **two-depth soil probes** (shallow + deep root zone, depths set with crop expert) calibrated gravimetrically to target `R^2 >= 0.94`, paired with an **inline flow meter** to build an accountable **Plot Water Ledger** and compute Water Productivity (`kg marketable yield / m^3`) only when harvest data exists. |

---

## 3. Additional Systemic Threat: Data Leakage in Agricultural AI

A critical review of **33 agricultural AI studies** (Jelali, 2026; Gerz & Jelali, 2025; Kapoor & Narayanan, 2023) showed widespread accuracy inflation caused by random image-level splitting—placing augmented or near-duplicate images of the same plant/session in both training and test sets. FarmLens addresses this directly via pre-augmentation grouped splitting (`plant_id`, `session_id`, `plot_id`, near-duplicate clusters) and a frozen, locked test set.
