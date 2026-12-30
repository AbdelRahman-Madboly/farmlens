import re

import pytest
from fastapi.testclient import TestClient

import api
import arabic_speech
import fusion
from config import DISEASE_CLASSES, HEURISTIC_CLASSES
from schema import CycleResult

BAD_TTS_CHARS = re.compile(r"[A-Za-z0-9%_]")


@pytest.mark.parametrize(
    "raw,expected_substring",
    [
        ("0", "صفر"),
        ("7", "سبعة"),
        ("11", "أحد عشر"),
        ("19", "تسعة عشر"),
        ("20", "عشرون"),
        ("54", "أربعة وخمسون"),
        ("100", "مائة"),
        ("125", "مائة وخمسة وعشرون"),
        ("0.5", "صفر فَاصِلَة خمسة"),
        ("54.2%", "أربعة وخمسون فَاصِلَة اثنان بِالمِائَة"),
        ("100%", "مائة بِالمِائَة"),
        ("20-30%", "من عشرين إلى ثلاثين بِالمِائَة"),
        ("-3", "سالب ثلاثة"),
        ("32°C", "اثنان وثلاثون درجة مئوية"),
        ("12 cm", "اثنا عشر سنتيمتراً"),
    ],
)
def test_normalize_text_numbers_and_units(raw, expected_substring):
    out = arabic_speech.normalize_text(raw)
    assert expected_substring in out
    assert not BAD_TTS_CHARS.search(out), f"Unexpected chars in {out!r}"


def test_all_18_disease_and_heuristic_classes_mapped():
    for cls in DISEASE_CLASSES + HEURISTIC_CLASSES + ["none"]:
        ar = arabic_speech.disease_to_arabic(cls)
        en = arabic_speech.disease_to_english(cls)
        assert ar and ar != arabic_speech.CLASS_LABELS["unknown"][0], cls
        assert en and "_" not in en, cls
        assert not BAD_TTS_CHARS.search(ar), (cls, ar)

    unknown_ar = arabic_speech.disease_to_arabic("Some_Unseen_Label_42")
    assert unknown_ar == arabic_speech.CLASS_LABELS["unknown"][0]
    assert not BAD_TTS_CHARS.search(unknown_ar)


def test_diagnose_and_guide_distinguishes_stress_modes():
    # 1. Combined stress
    comb = arabic_speech.diagnose_and_guide({
        "detection_class": "Tomato_Late_blight",
        "cv": 0.82, "cs": 0.6, "moisture_pct": 18.4, "water_pct": 55.0,
        "moisture_stress": 1, "water_stress": 0, "ccombined": 0.73, "alert": True, "fault": 0,
    })
    assert comb["diagnosis_code"] == "COMBINED_STRESS"
    assert not BAD_TTS_CHARS.search(comb["speech_text_ar"])
    assert "التُّرْبَة" in comb["speech_text_ar"] and "الأَوْرَاق" in comb["speech_text_ar"]

    # 2. Biotic / visual concern only (adequate soil)
    biotic = arabic_speech.diagnose_and_guide({
        "detection_class": "Tomato_Early_blight",
        "cv": 0.75, "cs": 0.0, "moisture_pct": 62.5, "water_pct": 70.0,
        "moisture_stress": 0, "water_stress": 0, "ccombined": 0.45, "alert": False, "fault": 0,
    })
    assert biotic["diagnosis_code"] == "BIOTIC_CONCERN"
    assert "التُّرْبَة" in biotic["speech_text_ar"]
    assert "not" in biotic["guidance_en"].lower() or "adequate" in biotic["guidance_en"].lower()
    assert not BAD_TTS_CHARS.search(biotic["speech_text_ar"])

    # 3. Water stress only (healthy leaves)
    water = arabic_speech.diagnose_and_guide({
        "detection_class": "Tomato_healthy",
        "cv": 0.10, "cs": 0.6, "moisture_pct": 19.2, "water_pct": 60.0,
        "moisture_stress": 1, "water_stress": 0, "ccombined": 0.30, "alert": False, "fault": 0,
    })
    assert water["diagnosis_code"] == "WATER_STRESS"
    assert "إِجْهَاد" in water["speech_text_ar"] and "الرَّيّ" in water["speech_text_ar"]
    assert not BAD_TTS_CHARS.search(water["speech_text_ar"])

    # 4. Reservoir low only
    tank = arabic_speech.diagnose_and_guide({
        "detection_class": "Leaf_healthy",
        "cv": 0.08, "cs": 0.4, "moisture_pct": 55.0, "water_pct": 12.0,
        "moisture_stress": 0, "water_stress": 1, "ccombined": 0.21, "alert": False, "fault": 0,
    })
    assert tank["diagnosis_code"] == "RESERVOIR_LOW"
    assert not BAD_TTS_CHARS.search(tank["speech_text_ar"])

    # 5. Healthy
    healthy = arabic_speech.diagnose_and_guide({
        "detection_class": "Tomato_healthy",
        "cv": 0.09, "cs": 0.0, "moisture_pct": 58.0, "water_pct": 80.0,
        "moisture_stress": 0, "water_stress": 0, "ccombined": 0.05, "alert": False, "fault": 0,
    })
    assert healthy["diagnosis_code"] == "HEALTHY"
    assert not BAD_TTS_CHARS.search(healthy["speech_text_ar"])


def test_fusion_and_live_include_speech_and_guidance():
    fusion.update_sensor({"moisture_pct": 22.4, "water_pct": 65.0}, source="mock")
    data = fusion.compute("Tomato_healthy", 0.12)
    CycleResult(**data)
    assert data["diagnosis_code"] == "WATER_STRESS"
    assert data["guidance_ar"] and data["guidance_en"]
    assert data["speech_text_ar"] and not BAD_TTS_CHARS.search(data["speech_text_ar"])

    live_stressed = TestClient(api.app).get("/api/live").json()
    assert live_stressed["diagnosis_code"] == "WATER_STRESS"
    assert live_stressed["speech_text_ar"] and not BAD_TTS_CHARS.search(live_stressed["speech_text_ar"])

    fusion.reset()
    live_idle = TestClient(api.app).get("/api/live").json()
    assert live_idle["diagnosis_code"] == "NO_LEAF_OR_IDLE"
    assert live_idle["speech_text_ar"] and not BAD_TTS_CHARS.search(live_idle["speech_text_ar"])
