# Phase 3: Future Research Horizons (Conditional Hypotheses)

**Evidence Status:** `[HYPOTHESES — LOCKED BEHIND PHASE 2 EVIDENCE GATE]`  
*None of the four horizons below are claimed as implemented or proven in the current prototype. Each activates only after Phase 2 completes its evidence gates.*

---

## H1 — Kinematic Leaf-Droop Tracking (Biotic vs. Abiotic Disentanglement)

- **Scientific Hypothesis:** Water-stress wilting alters leaf and petiole inclination angles within hours and recovers mechanically after irrigation, whereas fungal foliar lesions do not show reversible mechanical recovery.
- **Value:** Allows the existing fixed sentinel RGB camera to help distinguish thirst from disease without expensive thermal or hyperspectral cameras.
- **Planned Metric:** Time-series leaf/petiole angle trajectories correlated against metered irrigation events.
- **Key Literature:** Koike et al. (2024); Geldhof et al. (2021); Briglia et al. (2020).

---

## H2 — Physics-Informed Root-Zone Digital Twin (PINNs)

- **Scientific Hypothesis:** Embedding the physical Richards equation for unsaturated soil-water flow inside a Physics-Informed Neural Network (PINN) constrained by our two-depth probes and inline flow meter can predict irrigation wetting-front travel times and flag subtle subsurface micro-leaks or emitter clogging earlier than static thresholds.
- **Planned Metric:** Wetting-wave arrival error and early anomaly precision/recall validated against logged irrigation events.
- **Key Literature:** Bandai & Ghezzehei (2021, 2022).

---

## H3 — On-Device Test-Time Adaptation (TTA / SAR)

- **Scientific Hypothesis:** Sharpness-aware entropy minimization (SAR) and test-time adaptation (Tent) applied safely under Quality Guard constraints can adapt edge vision models to gradual field illumination, seasonal color shifts, and dust without requiring new ground-truth labels or cloud retraining.
- **Planned Metric:** Post-adaptation calibration error (ECE) and sensitivity retention across shifting lighting/season subsets without catastrophic forgetting.
- **Key Literature:** Wang et al. (2021 — Tent); Niu et al. (2023 — SAR).

---

## H4 — Privacy-Preserving Cooperative Early Warning (Federated Learning)

- **Scientific Hypothesis:** Multiple operational FarmLens nodes across smallholder cooperatives can share aggregated disease-risk indicators or model weight updates without transmitting raw farm photographs, enabling earlier regional outbreak awareness while preserving grower privacy and low bandwidth.
- **Gate Condition:** Deferred strictly until multiple physical nodes are deployed and an aggregation architecture is empirically justified. No communication reduction or regional warning gain is claimed today.
- **Key Literature:** McMahan et al. (2017).
