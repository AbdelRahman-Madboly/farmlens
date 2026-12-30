# FarmLens Scientific Reference Atlas & Bibliography

**Evidence Status:** `[LITERATURE EVIDENCE]`  
*Notice: Cited publications motivate the engineering problem and methodological design. FarmLens does **not** inherit benchmark accuracies, water savings, or diagnostic claims from cited literature. Entries marked `[VERIFY]` should be double-checked against publisher/DOI metadata prior to final journal or competition submission.*

---

## 1. Seven-Pillar Scientific Mapping Matrix

| Scientific Pillar in FarmLens | Core Engineering / Agricultural Problem | Supporting Literature | Role in Scientific Defense |
| :--- | :--- | :--- | :--- |
| **1. Field Generalization & Representation Learning** | Lab accuracy (`99.35%`) collapses in real fields (`31.4%`) due to lighting, backgrounds, and shortcut learning (`49.0%` from 8 background pixels). | Mohanty et al. (2016); Noyan (2022); Singh et al. (2020); Wei et al. (2024); Wu et al. (2023); Boulent et al. (2019); Barbedo (2018, 2019); Shah et al. (2026); Siméoni et al. (2025) | Justifies treating field transfer as an empirical local question and benchmarking PlantCLR & frozen DINOv3 on local tomato data. |
| **2. Calibration, Quality Guard & Selective Abstention** | Overconfident neural networks under shift, blurred/dirty lenses, and broken linear fusion (`0.594`). | Guo et al. (2017); Ovadia et al. (2019); Chow (1970); Geifman & El-Yaniv (2017); Han et al. (2021, 2023); Pech-Pacheco et al. (2000) | Grounds Temperature Scaling, Variance of the Laplacian blur gating, evidence-aware multi-view logic, and error–reject abstention. |
| **3. Causal Disentanglement (Biotic vs. Abiotic)** | Visual overlap (mimics) between drought/nutrient stress and fungal blight. | Poblete et al. (2023); Mahlein (2016); Jones (1999); Choudhary et al. (2023); Krause et al. (1975); Madden et al. (1978) | Shows weather/soil models (BLITECAST, FAST) measure favorable environmental risk—not pathogen diagnosis—mandating separated `V` and `W`. |
| **4. Living Plant Record & Non-Rigid Leaf Alignment** | Single snapshots cannot measure lesion progression; compound tomato leaves curl and deform. | Anderegg et al. (2024); Chebrolu et al. (2021); Garrido-Jurado et al. (2014, 2026); Wei et al. (2026); Bock et al. (2020) | Supports ArUco / ArUco Nano markers, piecewise-affine local alignment, PlantSeg lesion masks, and strict geometric rejection gates. |
| **5. Soil Physics & Accountable Water Productivity** | Surface probes mislead; uncalibrated capacitive probes drift; water savings unverified without volume & yield. | Topp et al. (1980); Schwamback et al. (2023); Kulmány et al. (2022); Allen et al. (1998); Pereira et al. (2021, 2025); Molden et al. (2010); Petit et al. (2022); Meriç (2025) | Grounds dielectric-to-VWC gravimetric calibration (`R^2 >= 0.94`), two-depth probes, FAO-56 Rev.1 context, flow-anomaly prompts, and `kg/m³` WP. |
| **6. Statistical Rigor & Zero-Leakage Protocol** | Inflated accuracy across 33 published studies caused by random image-level splitting. | Kapoor & Narayanan (2023); Jelali (2026); Gerz & Jelali (2025); Xu et al. (2024) | Mandates pre-augmentation grouped splits (`plant_id`, `session_id`, `plot_id`), locked test sets, and cluster-bootstrap CIs. |
| **7. Phase 3 Future Horizons** | Reversible thirst-droop kinematics, root-zone physics twins, label-free edge shift adaptation, privacy-safe regional alerts. | Koike et al. (2024); Geldhof et al. (2021); Briglia et al. (2020); Bandai & Ghezzehei (2021, 2022); Wang et al. (2021); Niu et al. (2023); McMahan et al. (2017) | Provides a peer-reviewed roadmap locked strictly behind Phase 2 completion. |

---

## 2. Structured Bibliography

### Pillar 1 — Field Generalization & Plant Vision
- **Mohanty, S. P., Hughes, D. P., & Salathé, M. (2016).** Using Deep Learning for Image-Based Plant Disease Detection. *Frontiers in Plant Science*, 7:1419. https://doi.org/10.3389/fpls.2016.01419
- **Noyan, M. A. (2022).** Uncovering bias in the PlantVillage dataset (8 background pixels -> 49.0% across 38 classes). `[VERIFY full bibliographic details]`
- **Singh, D., Jain, N., Jain, P., Kayal, P., Kumawat, S., & Batra, N. (2020).** PlantDoc: A Dataset for Visual Plant Disease Detection. `[VERIFY full bibliographic details]`
- **Wei, T., et al. (2024).** PlantWild field plant disease dataset. `[VERIFY full bibliographic details]`
- **Wu, et al. (2023); Boulent, et al. (2019); Barbedo, J. G. A. (2018, 2019); Xu, et al. (2024).** Cross-domain & dataset acquisition reviews in plant disease recognition. `[VERIFY full bibliographic details]`
- **Shah, et al. (2026).** PlantCLR: Contrastive representation pretraining for plant imagery. `[VERIFY full bibliographic details]`
- **Siméoni, et al. (2025).** DINOv3 visual foundation features. `[VERIFY full bibliographic details]`

### Pillar 2 — Calibration, Blur Gating & Selective Abstention
- **Guo, C., Pleiss, G., Sun, Y., & Weinberger, K. Q. (2017).** On Calibration of Modern Neural Networks (Temperature Scaling). *ICML*. `[VERIFY pages/DOI]`
- **Ovadia, Y., et al. (2019).** Can You Trust Your Model's Uncertainty? Evaluating Predictive Uncertainty Under Dataset Shift. *NeurIPS*. `[VERIFY pages/DOI]`
- **Chow, C. K. (1970).** On Optimum Recognition Error and Reject Tradeoff. *IEEE Transactions on Information Theory*. `[VERIFY vol/pages/DOI]`
- **Geifman, Y., & El-Yaniv, R. (2017).** Selective Classification for Deep Neural Networks. *NeurIPS*. `[VERIFY pages/DOI]`
- **Han, Z., et al. (2021, 2023).** Trusted Multi-View Classification (evidence-aware multi-view uncertainty). `[VERIFY venue/DOI]`
- **Pech-Pacheco, J. L., Cristóbal, G., Chamorro-Martínez, J., & Fernández-Valdivia, J. (2000).** Diatom autofocusing in brightfield microscopy: a comparative study (Variance of the Laplacian). *ICPR*. `[VERIFY DOI]`

### Pillar 3 — Biotic vs. Abiotic Confounding & Epidemic Risk Models
- **Poblete, T., et al. (2023).** Detection of symptoms induced by vascular plant pathogens in tree crops using high-resolution satellite data: Modelling and assessment with airborne hyperspectral imagery. *Remote Sensing of Environment*, 295:113698. https://doi.org/10.1016/j.rse.2023.113698
- **Mahlein, A.-K. (2016).** Plant Disease Detection by Imaging Sensors – Parallels and Specific Demands for Precision Agriculture and Plant Phenotyping. `[VERIFY venue/DOI]`
- **Jones, H. G. (1999); Choudhary, et al. (2023).** Plant stress physiology and symptom overlap. `[VERIFY full bibliographic details]`
- **Krause, R. A., Massie, L. B., & Hyre, R. A. (1975).** BLITECAST: A computerized forecast of potato late blight. `[VERIFY venue/DOI]`
- **Madden, L., Pennypacker, S. P., & MacNab, A. A. (1978).** FAST, a forecast system for *Alternaria solani* on tomato. `[VERIFY venue/DOI]`

### Pillar 4 — Temporal Symptom Tracking, ArUco & Segmentation
- **Anderegg, J., Zenkl, R., Kirchgessner, N., Hund, A., Walter, A., & McDonald, B. A. (2024).** SYMPATHIQUE: image-based tracking of symptoms and monitoring of pathogenesis to decompose quantitative disease resistance in the field. *Plant Methods*, 20:170. https://doi.org/10.1186/s13007-024-01290-4
- **Chebrolu, N., Magistri, F., Läbe, T., & Stachniss, C. (2021).** Registration of spatio-temporal point clouds of plants for phenotyping (non-rigid tomato leaflets). *PLoS ONE*, 16(2):e0247243. https://doi.org/10.1371/journal.pone.0247243
- **Garrido-Jurado, S., Muñoz-Salinas, R., Madrid-Cuevas, F. J., & Marín-Jiménez, M. J. (2014).** Automatic generation and detection of highly reliable fiducial markers under occlusion (ArUco). *Pattern Recognition*, 47(6):2280–2292. https://doi.org/10.1016/j.patcog.2014.01.005
- **Garrido-Jurado, S., Romero-Ramírez, F. J., & Muñoz-Salinas, R. (2026).** ArUco Nano. *SoftwareX*, 34:102690. https://doi.org/10.1016/j.softx.2026.102690
- **Wei, et al. (2026).** PlantSeg lesion segmentation dataset/methods; **Bock, C. H., et al. (2020).** Plant disease severity assessment. `[VERIFY full bibliographic details]`

### Pillar 5 — Soil Physics, Irrigation Water Balance & Flow Anomalies
- **Topp, G. C., Davis, J. L., & Annan, A. P. (1980).** Electromagnetic determination of soil water content: Measurements in coaxial transmission lines. *Water Resources Research*, 16(3):574–582. https://doi.org/10.1029/WR016i003p00574
- **Schwamback, D., Persson, M., Berndtsson, R., & Anache, J. A. A. (2023).** Automated Low-Cost Soil Moisture Sensors: Trade-Off between Cost and Accuracy. *Sensors*, 23(5):2451. https://doi.org/10.3390/s23052451
- **Kulmány, I. M., et al. (2022).** Calibration of low-cost capacitive soil moisture sensors. *Journal of Hydrology and Hydromechanics*, 70(3):330–340. https://doi.org/10.2478/johh-2022-0014
- **Allen, R. G., Pereira, L. S., Raes, D., & Smith, M. (1998).** *Crop evapotranspiration: Guidelines for computing crop water requirements* (FAO Irrigation and Drainage Paper No. 56). FAO. https://www.fao.org/4/x0490e/x0490e05.htm `[VERIFY edition/details]`
- **Pereira, L. S., et al. (2021; 2025 — FAO-56 Rev.1).** Revised FAO-56 crop evapotranspiration framework. https://doi.org/10.4060/cd6621en `[VERIFY full text before citing specific equations]`
- **Molden, D., Oweis, T., Steduto, P., Bindraban, P., Hanjra, M. A., & Kijne, J. (2010).** Improving agricultural water productivity: Between optimism and caution. *Agricultural Water Management*, 97(4):528–535. https://doi.org/10.1016/j.agwat.2009.03.023
- **Petit, et al. (2022).** Drip irrigation anomaly & clogging review. *Agricultural Water Management*, 272:107873.
- **Meriç, M. K. (2025).** Irrigation monitoring and flow-related anomaly detection. *Scientific Reports*, 15:14157. https://doi.org/10.1038/s41598-025-97303-w

### Pillar 6 — Data Leakage & Reproducibility
- **Kapoor, S., & Narayanan, A. (2023).** Leakage and the reproducibility crisis in machine-learning-based science. `[VERIFY venue/DOI]`
- **Jelali, M. (2026); Gerz & Jelali (2025).** Critical review of data leakage across 33 agricultural AI studies. `[VERIFY full bibliographic details]`

### Pillar 7 — Phase 3 Research Horizons
- **Koike, et al. (2024); Geldhof, et al. (2021); Briglia, et al. (2020).** Leaf-droop kinematics & water-stress angle recovery. `[VERIFY full bibliographic details]`
- **Bandai, T., & Ghezzehei, T. A. (2021, 2022).** Physics-Informed Neural Networks for Richards equation / unsaturated soil water flow. `[VERIFY full bibliographic details]`
- **Wang, D., et al. (2021).** Tent: Fully Test-Time Adaptation by Entropy Minimization. *ICLR*. `[VERIFY DOI]`
- **Niu, S., et al. (2023).** Towards Stable Test-Time Adaptation in Dynamic Wild World (SAR). *ICLR*. `[VERIFY DOI]`
- **McMahan, B., et al. (2017).** Communication-Efficient Learning of Deep Networks from Decentralized Data (Federated Learning). *AISTATS*. `[VERIFY DOI]`

### Technical & Institutional References (Not Peer-Reviewed Validation)
- **METER Group.** TEROS 10 specifications & soil-specific calibration guidance. https://metergroup.com/products/teros-10/
- **Raspberry Pi.** Official Camera & AI HAT+ documentation. https://www.raspberrypi.com/documentation/accessories/camera.html
- **Egypt Ministry of Planning.** Egypt Vision 2030 overview. https://mped.gov.eg/DynamicPage?id=115&lang=en
- **Innovators Support Fund (ISF).** Official portal. https://www.isf.gov.eg/
