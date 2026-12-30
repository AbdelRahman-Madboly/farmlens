# Executive Research Abstract (English)

**Title:** FarmLens: An Offline, Evidence-Separated Edge System for Tomato Crop Care and Accountable Irrigation  
**Evidence Status:** `[ESTABLISHED]` (Audit & Math) | `[DESIGNED]` (Architecture) | `[PRESPECIFIED TARGET]` (Phase 2 Field Trial)  
**Target Crop:** Tomato (*Solanum lycopersicum*)

---

## Publication-Ready Abstract (243 Words — ISEF / ISF Compliant)

Camera-based plant-disease models exceed 99% accuracy on laboratory images yet reached only 31.4% on a small external set (Mohanty et al., 2016), and disease symptoms overlap with water and nutrient stress, so a single fused risk score can mislead. We present FarmLens, an offline edge system for tomato that keeps four kinds of evidence separate: visual concern, two-depth root-zone water status, evidence quality and action confidence. A Raspberry Pi with an ESP32 board applies image-quality and sensor-freshness gates, temperature-scaled probabilities and selective abstention, and keeps a living plant record and a flow-metered irrigation ledger behind an offline Arabic app. An audit of our first prototype found simulated sensor values, a silent default moisture of 50, and a linear fusion rule, `R = 0.6c + 0.4S`, that scores a healthy plant at 0.99 confidence as 0.594, above the 0.5 alarm threshold; with `S = 0` it alarms for any healthy confidence above 0.833, and no choice of weights can repair it. The repaired logic gives a visual concern of at most 0.01 for the same plant. Phase 1 uses hardware-in-the-loop fault injection with labelled simulated inputs; it verifies system logic, not field accuracy, and no field results exist yet. Field performance is a prespecified target for a 12-week, plant-grouped, five-variant trial: sensitivity of at least 0.85, at least 20% fewer false alerts than vision alone, and sensitivity loss of at most 0.03. FarmLens contributes a reproducible, claim-gated evidence chain for affordable, offline crop care.

---

## Keywords

Agricultural artificial intelligence; tomato disease monitoring; edge computing; evidence separation; domain shift; selective classification; abstention; soil moisture calibration; precision irrigation; temporal image registration; data leakage; water productivity.

---

## Primary Research Question

> **To what extent can an offline edge-computing architecture integrating calibrated visual inference, image-quality and sensor-freshness gates, temporal plant monitoring, and two-depth flow-verified root-zone accounting reduce false disease alerts compared with vision-only and conventional integration approaches while maintaining pooled disease sensitivity under strict plant-grouped field evaluation?**
