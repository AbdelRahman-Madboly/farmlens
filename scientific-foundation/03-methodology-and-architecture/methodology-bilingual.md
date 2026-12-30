# Full Research Methodology (Bilingual — العربية / English)

**بيان النطاق والنزاهة المنهجية / Scope & Integrity Statement:**  
يصف هذا المستند المنهجية المصممة لمشروع **FarmLens** وبروتوكول التحقق منها. الذي أُثبت حتى الآن هو نتائج التدقيق البرمجي للنسخة الأولية والبرهان الحسابي لعيب الدمج (`0.594 -> 0.01`). أما الأداء الحقلي (الحساسية، الإنذارات الكاذبة، إنتاجية المياه) فهو **أهداف محددة مسبقاً** تُختبر في المراحل اللاحقة ولا يُعرض كنتائج.

---

## 1. Methodological Principles (المبادئ المنهجية الحاكمة)

### العربية
تقوم منهجية FarmLens على ثلاثة مبادئ تعالج الإخفاقات الموثقة لأنظمة الزراعة الذكية عند انتقالها من المعمل إلى الحقل:
1. **فصل الأدلة قبل دمجها (Evidence Separation):** الكاميرا ترصد «الأثر البصري على الورقة»، والحساسات البيئية ترصد «الظرف المواتي للمرض أو الإجهاد»؛ وهما كيانان مختلفان في المعنى. نماذج التنبؤ الوبائي الكلاسيكية مثل BLITECAST للندوة المتأخرة (Krause et al., 1975) وFAST للندوة المبكرة (Madden et al., 1978) تعامل الظروف البيئية بوصفها «خطراً مواتياً» لا «تشخيصاً». وتزداد المشكلة حدة لأن الإجهاد الحيوي (الندوة) والإجهاد اللاحيوي (العطش، نقص العناصر) قد ينتجان أعراضاً بصرية متشابهة (Poblete et al., 2023; Mahlein, 2016).
2. **الامتناع بدلاً من التخمين (Abstention Over Guessing):** عند تدهور جودة الدليل أو انخفاض الثقة، يمتنع النظام عن إصدار قرار مضلل (Chow, 1970; Geifman & El-Yaniv, 2017) لأن معايرة الشبكات العصبية تتدهور تحت انزياح البيانات الحقلية (Guo et al., 2017; Ovadia et al., 2019).
3. **بوابات الادعاء (Claim Gating):** كل ادعاء علمي يجب أن يرتبط بتجربة مكتملة وموثقة بالسجلات، استجابةً لأزمة تضخم الدقة الناتج عن تسريب البيانات في الأدبيات الزراعية (Kapoor & Narayanan, 2023; Jelali, 2026).

### English
FarmLens is built on three principles addressing documented failures of smart-farming systems moving from laboratory to field:
1. **Evidence Separation:** Cameras observe visible leaf symptoms while environmental sensors observe conditions favorable to stress or disease; classical epidemic models treat weather as favorable risk rather than pathogen diagnosis (Krause et al., 1975; Madden et al., 1978), and biotic and abiotic stresses produce overlapping visual symptoms (Poblete et al., 2023; Mahlein, 2016).
2. **Abstention Over Guessing:** When evidence is degraded, the system abstains (Chow, 1970; Geifman & El-Yaniv, 2017) because confidence calibration deteriorates under dataset shift (Guo et al., 2017; Ovadia et al., 2019).
3. **Claim Gating:** Every reported claim must trace to a completed, logged experiment, directly countering leakage-inflated accuracy in agricultural AI literature (Kapoor & Narayanan, 2023; Jelali, 2026).

---

## 2. Study Crop, Sentinel Plants, and Zero-Leakage Labelling

- **Target Crop & Site:** Tomato (*Solanum lycopersicum*) at one supervised trial site confirmed with the crop-science expert prior to data collection.
- **Sentinel Plants:** A fixed camera monitors selected representative sentinel plants (not claimed to be a census of the entire field); guided phone capture supplements coverage while logging additional camera/angle variance.
- **Label Taxonomy:** Healthy, locally relevant tomato disease categories, abiotic stress mimics (water/nutrient stress), and mixed/unknown cases. Failed captures are logged rather than discarded silently.
- **Blinded Ground Truth:** An independent agronomist labels cases without seeing displayed model predictions, recording certainty and disagreements; laboratory confirmation is sought on a feasible subset of disputed cases.
- **Zero-Leakage Grouping:** Groups (`plant_id`, `session_id`, `plot_id`, near-duplicate clusters) are defined **before** any data augmentation. Data are split at the group level into training, calibration/threshold validation, and a locked final test set (composed of whole plot-date groups). Split manifests and dataset checksums are frozen; nothing is tuned on the locked test set.
- **Statistical Inference:** Cluster-bootstrap confidence intervals are computed at the **plant level** for disease metrics and at the **independent plot level** for irrigation outcomes—treating the biological unit, not individual images, as the unit of inference.

---

## 3. Methodological Contribution (الإسهام المنهجي)

FarmLens does **not** claim that cameras, soil probes, image registration, or local inference are individually novel. Its distinct contribution is the **connected, claim-gated evidence chain and its evaluation**:
- Separated visual (`V`), water (`W`), quality (`Q`), and action (`A`) indicators;
- Abstention, coverage, selective risk, and expert-review burden treated as first-class measured outcomes;
- A same-plant temporal visual record paired with a flow-metered irrigation ledger on a 100% offline Arabic edge node;
- A prespecified, zero-leakage five-variant experimental protocol;
- Its first documented deliverable: identifying a reproducible mathematical defect in conventional linear fusion (`0.594`) and converting it into an explicit engineering design principle.
