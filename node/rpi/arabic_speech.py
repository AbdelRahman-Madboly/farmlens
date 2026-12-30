"""
FarmLens Arabic Clinical Guidance & Speech Normalizer
======================================================
Converts raw sensor readings, visual disease scores, and disease class IDs into:
  - Accurate bilingual (Arabic / English) class labels for all 18 DISEASE_CLASSES
    plus OpenCV heuristic classes
  - Actionable clinical/field guidance distinguishing soil/water stress from
    visual/biotic foliage symptoms (diagnosis_code, guidance_ar, guidance_en)
  - Natural, partially diacritized Arabic and English speech text
    (speech_text_ar, speech_text_en) with all numbers, decimals, percentages,
    ranges, and units converted to spoken words and ZERO Latin/digit/%/_ chars.
"""
from __future__ import annotations

import logging
import re

log = logging.getLogger("farmlens.arabic_speech")

ONES = [
    "صفر", "واحد", "اثنان", "ثلاثة", "أربعة",
    "خمسة", "ستة", "سبعة", "ثمانية", "تسعة",
]
TEENS = [
    "عشرة", "أحد عشر", "اثنا عشر", "ثلاثة عشر", "أربعة عشر",
    "خمسة عشر", "ستة عشر", "سبعة عشر", "ثمانية عشر", "تسعة عشر",
]
TENS = [
    "", "عشرة", "عشرون", "ثلاثون", "أربعون",
    "خمسون", "ستون", "سبعون", "ثمانون", "تسعون",
]
HUNDREDS = [
    "", "مائة", "مائتان", "ثلاثمائة", "أربعمائة",
    "خمسمائة", "ستمائة", "سبعمائة", "ثمانمائة", "تسعمائة",
]
_GENITIVE_TENS = {
    20: "عشرين", 30: "ثلاثين", 40: "أربعين", 50: "خمسين",
    60: "ستين", 70: "سبعين", 80: "ثمانين", 90: "تسعين",
}

UNITS = {
    "°c": "درجة مئوية",
    "c": "درجة مئوية",
    "%": "بِالمِائَة",
    "cm": "سنتيمتراً",
    "mm": "ملليمتراً",
    "m": "متراً",
    "v": "فولت",
    "db": "ديسيبل",
    "ph": "درجة حموضة",
}

# Mapping of normalized lowercase class key -> (Arabic label, English label)
CLASS_LABELS: dict[str, tuple[str, str]] = {
    # 18 DISEASE_CLASSES
    "tomato_late_blight": ("اللَّفْحَةُ المُتَأَخِّرَةُ فِي الطَّمَاطِم", "Tomato Late Blight"),
    "tomato_early_blight": ("اللَّفْحَةُ المُبَكِّرَةُ فِي الطَّمَاطِم", "Tomato Early Blight"),
    "strawberry_leaf_scorch": ("احْتِرَاقُ أَوْرَاقِ الفَرَاوِلَة", "Strawberry Leaf Scorch"),
    "pepper_bacterial_spot": ("التَّبَقُّعُ البَكْتِيرِيُّ فِي الفُلْفُل", "Pepper Bacterial Spot"),
    "tomato_bacterial_spot": ("التَّبَقُّعُ البَكْتِيرِيُّ فِي الطَّمَاطِم", "Tomato Bacterial Spot"),
    "tomato_leaf_mold": ("عَفَنُ أَوْرَاقِ الطَّمَاطِم", "Tomato Leaf Mold"),
    "tomato_septoria_leaf_spot": ("تَبَقُّعُ سِبْتُورْيَا فِي أَوْرَاقِ الطَّمَاطِم", "Tomato Septoria Leaf Spot"),
    "tomato_spider_mites": ("العَنْكَبُوتُ الأَحْمَرُ فِي الطَّمَاطِم", "Tomato Spider Mites"),
    "tomato_target_spot": ("التَّبَقُّعُ الحَلَقِيُّ فِي الطَّمَاطِم", "Tomato Target Spot"),
    "tomato_yellowleaf_curl_virus": ("فِيرُوسُ تَجَعُّدِ وَاصْفِرَارِ أَوْرَاقِ الطَّمَاطِم", "Tomato Yellow Leaf Curl Virus"),
    "tomato_mosaic_virus": ("فِيرُوسُ تَبَرْقُشِ الطَّمَاطِم", "Tomato Mosaic Virus"),
    "tomato_healthy": ("أَوْرَاقُ الطَّمَاطِمِ سَلِيمَة", "Tomato Healthy"),
    "strawberry_healthy": ("أَوْرَاقُ الفَرَاوِلَةِ سَلِيمَة", "Strawberry Healthy"),
    "pepper_healthy": ("أَوْرَاقُ الفُلْفُلِ سَلِيمَة", "Pepper Healthy"),
    "grape_black_rot": ("العَفَنُ الأَسْوَدُ فِي العِنَب", "Grape Black Rot"),
    "grape_esca": ("مَرَضُ إِسْكَا فِي العِنَب", "Grape Esca"),
    "grape_leaf_blight": ("لَفْحَةُ أَوْرَاقِ العِنَب", "Grape Leaf Blight"),
    "grape_healthy": ("أَوْرَاقُ العِنَبِ سَلِيمَة", "Grape Healthy"),
    # Heuristic OpenCV classes
    "leaf_healthy": ("الأَوْرَاقُ سَلِيمَة", "Healthy Leaf"),
    "leaf_chlorosis": ("اصْفِرَارُ الأَوْرَاق", "Leaf Chlorosis (Yellowing)"),
    "leaf_necrosis": ("نَخَرُ الأَوْرَاق", "Leaf Necrosis"),
    "leaf_spot_blight": ("بُقَعٌ وَتَلَفٌ فِي الأَوْرَاق", "Leaf Spot / Blight Symptoms"),
    # Extra common PlantVillage / binary prototype aliases
    "healthy": ("الأَوْرَاقُ سَلِيمَة", "Healthy Leaf"),
    "problem": ("إِجْهَادٌ أَوْ مَرَضٌ نَبَاتِيٌّ مُحْتَمَل", "Potential Leaf Stress / Condition"),
    "potato_healthy": ("أَوْرَاقُ البَطَاطِسِ سَلِيمَة", "Potato Healthy"),
    "potato_late_blight": ("اللَّفْحَةُ المُتَأَخِّرَةُ فِي البَطَاطِس", "Potato Late Blight"),
    "potato_early_blight": ("اللَّفْحَةُ المُبَكِّرَةُ فِي البَطَاطِس", "Potato Early Blight"),
    "none": ("لَا يُوجَدُ اكْتِشَافٌ حَالِيّاً", "No Leaf Detected"),
    "unknown": ("مَرَضٌ نَبَاتِيٌّ مُحْتَمَل", "Potential Plant Condition"),
}

_PERCENT = re.compile(r"(-?\d+(?:\.\d+)?)\s*%")
_RANGE = re.compile(r"(-?\d+(?:\.\d+)?)\s*[-–]\s*(-?\d+(?:\.\d+)?)\s*%")
_NUM_UNIT = re.compile(r"(-?\d+(?:\.\d+)?)\s*(°C|°c|cm|mm|m|V|v|dB|db|pH|ph)\b")
_DECIMAL = re.compile(r"(?<![\w.])(-?\d+\.\d+)(?![\w.])")
_INT = re.compile(r"(?<![\w.])(-?\d+)(?![\w.])")


def _normalize_key(label: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", (label or "").strip().lower()).strip("_")


def _is_healthy_label(label: str) -> bool:
    return "healthy" in (label or "").lower()


def _below_thousand(n: int) -> str:
    if n < 10:
        return ONES[n]
    if n < 20:
        return TEENS[n - 10]
    if n < 100:
        tens, ones = divmod(n, 10)
        return f"{ONES[ones]} و{TENS[tens]}" if ones else TENS[tens]
    hundreds, rest = divmod(n, 100)
    head = HUNDREDS[hundreds]
    return f"{head} و{_below_thousand(rest)}" if rest else head


def number_to_arabic(
    value: float | int, *, decimals: bool = True, max_decimals: int | None = None
) -> str:
    """Convert a number into spoken Arabic words (decimals read digit-by-digit)."""
    num = float(value)
    if max_decimals is not None:
        num = round(num, max_decimals)
    if abs(num) < 1e-9:
        return ONES[0]
    negative = num < 0
    text = f"{abs(num):.10f}".rstrip("0").rstrip(".")
    if "." in text:
        whole_s, frac_s = text.split(".", 1)
    else:
        whole_s, frac_s = text, ""

    whole = int(whole_s)
    if whole < 1000:
        words = _below_thousand(whole)
    else:
        thousands, rest = divmod(whole, 1000)
        if thousands == 1:
            words = "ألف"
        elif thousands == 2:
            words = "ألفان"
        else:
            words = f"{_below_thousand(thousands)} ألف"
        if rest:
            words += f" و{_below_thousand(rest)}"

    if decimals and frac_s:
        digits = " ".join(ONES[int(d)] for d in frac_s)
        words += f" فَاصِلَة {digits}"
    return f"سالب {words}" if negative else words


def _range_word(value: float) -> str:
    if float(value).is_integer() and int(value) in _GENITIVE_TENS:
        return _GENITIVE_TENS[int(value)]
    return number_to_arabic(value)


def disease_to_arabic(label: str) -> str:
    key = _normalize_key(label)
    if key in CLASS_LABELS:
        return CLASS_LABELS[key][0]
    if label:
        log.debug("Unknown disease label for Arabic mapping: %r", label)
    return CLASS_LABELS["unknown"][0]


def disease_to_english(label: str) -> str:
    key = _normalize_key(label)
    if key in CLASS_LABELS:
        return CLASS_LABELS[key][1]
    clean = (label or "").replace("_", " ").strip()
    return clean if clean else CLASS_LABELS["unknown"][1]


def normalize_text(text: str, *, preserve_periods: bool = False) -> str:
    """Normalize arbitrary display text into safe, spoken Arabic without digits/Latin/%/_."""
    if not text:
        return ""
    out = str(text).strip()

    out = _RANGE.sub(
        lambda m: f"من {_range_word(float(m.group(1)))} إلى "
                  f"{_range_word(float(m.group(2)))} بِالمِائَة",
        out,
    )
    out = _PERCENT.sub(
        lambda m: f"{number_to_arabic(float(m.group(1)))} بِالمِائَة", out
    )
    out = _NUM_UNIT.sub(
        lambda m: f"{number_to_arabic(float(m.group(1)))} {UNITS.get(m.group(2).lower(), '')}".strip(),
        out,
    )
    out = _DECIMAL.sub(lambda m: number_to_arabic(float(m.group(1))), out)
    out = _INT.sub(lambda m: number_to_arabic(int(m.group(1)), decimals=False), out)

    out = out.replace("_", " ").replace("%", " بِالمِائَة ")
    out = re.sub(r"[A-Za-z]+", "", out)
    out = re.sub(r"[0-9]+", "", out)
    out = re.sub(r"\s+", " ", out).strip()
    if not preserve_periods:
        out = out.strip(" .،")
    return out


def diagnose_and_guide(cycle: dict) -> dict[str, str]:
    """
    Derive clinical diagnosis code, bilingual guidance, and normalized speech texts
    from visual score `cv` + soil/water stress `cs` and sensor flags.
    """
    det_class = str(cycle.get("detection_class", "none") or "none")
    cv = float(cycle.get("cv", 0.0) or 0.0)
    cs = float(cycle.get("cs", 0.0) or 0.0)
    moisture_pct = round(float(cycle.get("moisture_pct", 0.0) or 0.0), 1)
    water_pct = round(float(cycle.get("water_pct", 0.0) or 0.0), 1)
    m_stress = int(cycle.get("moisture_stress", 0) or 0)
    w_stress = int(cycle.get("water_stress", 0) or 0)
    ccombined = round(float(cycle.get("ccombined", 0.0) or 0.0), 3)
    alert = bool(cycle.get("alert", False))
    fault = int(cycle.get("fault", 0) or 0)

    label_ar = disease_to_arabic(det_class)
    label_en = disease_to_english(det_class)

    m_words = number_to_arabic(moisture_pct, max_decimals=1)
    w_words = number_to_arabic(water_pct, max_decimals=1)
    cc_words = number_to_arabic(round(ccombined * 100.0, 1), max_decimals=1)

    has_disease_label = det_class not in ("none", "") and not _is_healthy_label(det_class)
    visual_concern = (cv >= 0.45) or (has_disease_label and cv >= 0.30)
    soil_concern = (m_stress == 1) or (w_stress == 1) or (cs >= 0.40)

    if visual_concern and soil_concern:
        diagnosis_code = "COMBINED_STRESS"
        guidance_en = (
            f"Combined alert: {label_en} symptoms alongside soil/water stress "
            f"(moisture {moisture_pct:.1f}%, water {water_pct:.1f}%). "
            "Inspect affected leaves and restore irrigation."
        )
        guidance_ar = (
            f"تَنْبِيه مُزْدَوَج: رُصِدَتْ أَعْرَاضُ {label_ar} مَعَ إِجْهَادٍ فِي التُّرْبَة وَالرَّيّ "
            f"(الرُّطُوبَة {moisture_pct:.1f}%، المِيَاه {water_pct:.1f}%). "
            "افْحَصِ الأَوْرَاقَ وَنَظِّمِ الرَّيّ."
        )
        speech_ar_raw = (
            f"تَنْبِيه. تَمَّ رَصْدُ أَعْرَاضٍ بَصَرِيَّةٍ فِي الأَوْرَاق: {label_ar}. "
            f"كَمَا يُوجَدُ إِجْهَادٌ مَائِيٌّ فِي التُّرْبَة. "
            f"رُطُوبَة التُّرْبَة {m_words} بِالمِائَة. "
            f"وَمُسْتَوَى المِيَاه {w_words} بِالمِائَة. "
            f"دَرَجَةُ الخُطُورَةِ الكُلِّيَّة {cc_words} مِنْ مِائَة. "
            "يُنْصَحُ بِفَحْصِ الأَوْرَاقِ وَتَعْوِيضِ نَقْصِ الرَّيّ."
        )
        speech_en = (
            f"Alert. Visual symptoms detected: {label_en}, combined with soil or water stress. "
            f"Soil moisture is {moisture_pct:.1f} percent and water level is {water_pct:.1f} percent. "
            "Inspect affected leaves and schedule irrigation."
        )
    elif visual_concern:
        diagnosis_code = "BIOTIC_CONCERN"
        guidance_en = (
            f"Visual concern: {label_en} detected while soil moisture ({moisture_pct:.1f}%) "
            "is adequate. Inspect foliage; do not over-irrigate."
        )
        guidance_ar = (
            f"تَنْبِيه بَصَرِيّ: مُؤَشِّرُ {label_ar} مُرْتَفِعٌ، بَيْنَمَا رُطُوبَة التُّرْبَة "
            f"({moisture_pct:.1f}%) مُنَاسِبَة. افْحَصِ الأَوْرَاقَ وَلَا تَزِدِ الرَّيّ."
        )
        speech_ar_raw = (
            f"تَنْبِيه. رُصِدَتْ أَعْرَاضٌ بَصَرِيَّةٌ فِي الأَوْرَاق: {label_ar}. "
            f"رُطُوبَة التُّرْبَة جَيِّدَةٌ وَتَبْلُغُ {m_words} بِالمِائَة. "
            f"وَمُسْتَوَى المِيَاه {w_words} بِالمِائَة. "
            "التَّنْبِيهُ نَاتِجٌ عَنْ حَالَةِ الأَوْرَاقِ وَلَيْسَ عَنْ نَقْصِ الرَّيّ. "
            "يُنْصَحُ بِفَحْصِ الأَوْرَاقِ المُصَابَة."
        )
        speech_en = (
            f"Visual alert. {label_en} symptoms detected while soil moisture is adequate at "
            f"{moisture_pct:.1f} percent. The concern is foliar rather than drought; inspect leaves."
        )
    elif soil_concern:
        if w_stress == 1 and m_stress == 0:
            diagnosis_code = "RESERVOIR_LOW"
            guidance_en = (
                f"Irrigation tank low ({water_pct:.1f}%), while soil moisture ({moisture_pct:.1f}%) "
                "and leaves look healthy. Refill the water reservoir."
            )
            guidance_ar = (
                f"تَنْبِيه: مُسْتَوَى خَزَّانِ الرَّيّ مُنْخَفِضٌ ({water_pct:.1f}%)، "
                "بَيْنَمَا رُطُوبَة التُّرْبَة وَالأَوْرَاقُ سَلِيمَة. أَعِدْ تَعْبِئَةَ الخَزَّان."
            )
            speech_ar_raw = (
                f"تَنْبِيه. مُسْتَوَى خَزَّانِ مِيَاهِ الرَّيّ مُنْخَفِضٌ وَيَبْلُغُ {w_words} بِالمِائَة. "
                f"رُطُوبَة التُّرْبَة مُنَاسِبَةٌ وَتَبْلُغُ {m_words} بِالمِائَة. "
                "وَالأَوْرَاقُ سَلِيمَةٌ حَالِيّاً. يُرْجَى تَعْبِئَةُ الخَزَّان."
            )
            speech_en = (
                f"Notice. Irrigation water tank is low at {water_pct:.1f} percent, "
                f"while soil moisture is {moisture_pct:.1f} percent and foliage looks healthy. Please refill tank."
            )
        else:
            diagnosis_code = "WATER_STRESS"
            guidance_en = (
                f"Water stress: Soil moisture is low ({moisture_pct:.1f}%), while foliage appears "
                "healthy. Irrigate the crop soon."
            )
            guidance_ar = (
                f"إِجْهَادٌ مَائِيّ: رُطُوبَة التُّرْبَة مُنْخَفِضَةٌ ({moisture_pct:.1f}%)، "
                "بَيْنَمَا الأَوْرَاقُ سَلِيمَةٌ حَالِيّاً. يُنْصَحُ بِالرَّيّ."
            )
            speech_ar_raw = (
                f"تَنْبِيه. يُوجَدُ إِجْهَادٌ مَائِيٌّ فِي التُّرْبَة. "
                f"رُطُوبَة التُّرْبَة مُنْخَفِضَةٌ وَتَبْلُغُ {m_words} بِالمِائَة. "
                f"وَمُسْتَوَى المِيَاه {w_words} بِالمِائَة. "
                "الأَوْرَاقُ سَلِيمَةٌ حَالِيّاً وَلَا يُوجَدُ تَلَفٌ بَصَرِيّ. يُنْصَحُ بِبَدْءِ الرَّيّ."
            )
            speech_en = (
                f"Water stress alert. Soil moisture is low at {moisture_pct:.1f} percent, "
                "while leaves appear healthy with no visual disease. Irrigate soon."
            )
    else:
        if alert:
            diagnosis_code = "MONITOR_ALERT"
            guidance_en = (
                f"Combined score ({ccombined:.2f}) exceeded threshold. Continue monitoring "
                f"foliage ({label_en}) and soil moisture ({moisture_pct:.1f}%)."
            )
            guidance_ar = (
                f"تَنْبِيه مُتَابَعَة: المُؤَشِّرُ الكُلِّيُّ تَجَاوَزَ الحَدَّ المُحَدَّدَ. "
                f"تَابِعْ حَالَةَ الأَوْرَاقِ ({label_ar}) وَرُطُوبَة التُّرْبَة."
            )
            speech_ar_raw = (
                f"تَنْبِيه. المُؤَشِّرُ الكُلِّيُّ تَجَاوَزَ حَدَّ المُتَابَعَة وَيَبْلُغُ {cc_words} مِنْ مِائَة. "
                f"حَالَةُ الأَوْرَاق: {label_ar}. "
                f"رُطُوبَة التُّرْبَة {m_words} بِالمِائَة."
            )
            speech_en = (
                f"Monitor alert. Combined risk score is {round(ccombined * 100):.0f} out of 100. "
                f"Leaf status: {label_en}. Soil moisture: {moisture_pct:.1f} percent."
            )
        elif det_class == "none":
            diagnosis_code = "NO_LEAF_OR_IDLE"
            guidance_en = (
                f"No leaf target detected in frame. Soil moisture {moisture_pct:.1f}%, "
                f"water level {water_pct:.1f}%."
            )
            guidance_ar = (
                f"لَا يُوجَدُ هَدَفٌ وَرَقِيٌّ وَاضِحٌ فِي الإِطَار. "
                f"رُطُوبَة التُّرْبَة {moisture_pct:.1f}%، وَمُسْتَوَى المِيَاه {water_pct:.1f}%."
            )
            speech_ar_raw = (
                f"لَا تُوجَدُ أَوْرَاقٌ وَاضِحَةٌ أَمَامَ الكَامِيرَا حَالِيّاً. "
                f"رُطُوبَة التُّرْبَة {m_words} بِالمِائَة. "
                f"وَمُسْتَوَى المِيَاه {w_words} بِالمِائَة."
            )
            speech_en = (
                f"No clear leaf detected in frame. Soil moisture is {moisture_pct:.1f} percent "
                f"and water level is {water_pct:.1f} percent."
            )
        else:
            diagnosis_code = "HEALTHY"
            guidance_en = (
                f"Crop status is healthy ({label_en}). Soil moisture {moisture_pct:.1f}%, "
                f"water level {water_pct:.1f}%."
            )
            guidance_ar = (
                f"حَالَةُ المَحْصُولِ سَلِيمَةٌ ({label_ar}). "
                f"رُطُوبَة التُّرْبَة {moisture_pct:.1f}%، وَمُسْتَوَى المِيَاه {water_pct:.1f}%."
            )
            speech_ar_raw = (
                f"حَالَةُ النَّبَاتِ مُسْتَقِرَّة. {label_ar}. "
                f"رُطُوبَة التُّرْبَة {m_words} بِالمِائَة. "
                f"وَمُسْتَوَى المِيَاه {w_words} بِالمِائَة."
            )
            speech_en = (
                f"Crop status is healthy: {label_en}. Soil moisture is {moisture_pct:.1f} percent "
                f"and water level is {water_pct:.1f} percent."
            )

    if fault == 1:
        guidance_en = "Sensor reading pending. " + guidance_en
        guidance_ar = "قِرَاءَةُ المُسْتَشْعِرِ قَيْدَ الانْتِظَار. " + guidance_ar
        speech_ar_raw = "تَعَذَّرَ اسْتِلَامُ قِرَاءَةِ المُسْتَشْعِرِ حَالِيّاً. " + speech_ar_raw
        speech_en = "Sensor reading is pending. " + speech_en

    speech_text_ar = normalize_text(speech_ar_raw, preserve_periods=True)
    return {
        "diagnosis_code": diagnosis_code,
        "guidance_ar": guidance_ar,
        "guidance_en": guidance_en,
        "speech_text_ar": speech_text_ar,
        "speech_text_en": speech_en,
    }
