#!/usr/bin/env python3
"""Arabic speech normalizer for FarmLens (pure stdlib).

Usage:
    python normalize_ar.py "54.2%"
    python normalize_ar.py "Tomato_Late_blight" --disease
    python normalize_ar.py --self-test

The goal is natural, partially diacritized Arabic for TTS. Display strings stay
untouched; only speech text passes through here.
"""
from __future__ import annotations

import re
import sys

ONES = ["صفر", "واحد", "اثنان", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة"]
TEENS = ["عشرة", "أحد عشر", "اثنا عشر", "ثلاثة عشر", "أربعة عشر", "خمسة عشر",
         "ستة عشر", "سبعة عشر", "ثمانية عشر", "تسعة عشر"]
TENS = ["", "عشرة", "عشرون", "ثلاثون", "أربعون", "خمسون", "ستون", "سبعون", "ثمانون", "تسعون"]
HUNDREDS = ["", "مائة", "مائتان", "ثلاثمائة", "أربعمائة", "خمسمائة", "ستمائة",
            "سبعمائة", "ثمانمائة", "تسعمائة"]

DISEASES = {
    "tomato_healthy": "الطماطم سليمة",
    "tomato_late_blight": "اللفحة المتأخرة في الطماطم",
    "tomato_early_blight": "اللفحة المبكرة في الطماطم",
    "potato_healthy": "البطاطس سليمة",
    "potato_late_blight": "اللفحة المتأخرة في البطاطس",
    "potato_early_blight": "اللفحة المبكرة في البطاطس",
    "pepper_healthy": "الفلفل سليم",
    "none": "لا يوجد اكتشاف",
    "unknown": "مرض نباتي",
}

UNITS = {
    "°c": "درجة مئوية",
    "c": "درجة مئوية",
    "%": "بالمائة",
    "cm": "سنتيمتراً",
    "mm": "ملليمتراً",
    "m": "متراً",
    "v": "فولت",
    "db": "ديسيبل",
    "ph": "درجة حموضة",
}


def _below_thousand(n: int) -> str:
    if n < 10:
        return ONES[n]
    if n < 20:
        return TEENS[n - 10]
    if n < 100:
        tens, ones = divmod(n, 10)
        return ONES[ones] + " و" + TENS[tens] if ones else TENS[tens]
    hundreds, rest = divmod(n, 100)
    head = HUNDREDS[hundreds]
    return head + (" و" + _below_thousand(rest) if rest else "")


def number_to_arabic(value: float | int, *, decimals: bool = True) -> str:
    """Convert a number to Arabic words; decimals are read digit by digit."""
    negative = value < 0
    text = f"{abs(float(value)):.10f}".rstrip("0").rstrip(".")
    if "." in text:
        whole_s, frac_s = text.split(".", 1)
    else:
        whole_s, frac_s = text, ""
    whole = int(whole_s)
    if whole < 1000:
        words = _below_thousand(whole)
    else:
        thousands, rest = divmod(whole, 1000)
        words = _below_thousand(thousands) + " ألف"
        if rest:
            words += " و" + _below_thousand(rest)
    if decimals and frac_s:
        digits = " ".join(ONES[int(d)] for d in frac_s)
        words += " فاصلة " + digits
    return ("سالب " + words) if negative else words


def disease_to_arabic(label: str) -> str:
    key = (label or "").strip().lower().replace("-", "_").replace(" ", "_")
    return DISEASES.get(key, DISEASES["unknown"])


_PERCENT = re.compile(r"(-?\d+(?:\.\d+)?)\s*%")
_RANGE = re.compile(r"(-?\d+(?:\.\d+)?)\s*[-–]\s*(-?\d+(?:\.\d+)?)\s*%")

# Genitive forms used after من / إلى.
_GENITIVE_TENS = {20: "عشرين", 30: "ثلاثين", 40: "أربعين", 50: "خمسين",
                  60: "ستين", 70: "سبعين", 80: "ثمانين", 90: "تسعين"}


def _range_word(value: float) -> str:
    if float(value).is_integer() and int(value) in _GENITIVE_TENS:
        return _GENITIVE_TENS[int(value)]
    return number_to_arabic(value)
_NUM_UNIT = re.compile(r"(-?\d+(?:\.\d+)?)\s*(°C|°c|cm|mm|m|V|v|dB|db|pH|ph)\b")
_DECIMAL = re.compile(r"(?<![\w.])(-?\d+\.\d+)(?![\w.])")
_INT = re.compile(r"(?<![\w.])(-?\d+)(?![\w.])")


def normalize_text(text: str) -> str:
    """Normalize a display string into spoken Arabic."""
    if not text:
        return ""
    out = str(text).strip()

    out = _RANGE.sub(
        lambda m: f"من {_range_word(float(m.group(1)))} إلى "
                  f"{_range_word(float(m.group(2)))} بالمائة",
        out,
    )
    out = _PERCENT.sub(lambda m: f"{number_to_arabic(float(m.group(1)))} بالمائة", out)
    out = _NUM_UNIT.sub(
        lambda m: f"{number_to_arabic(float(m.group(1)))} {UNITS.get(m.group(2).lower(), '')}".strip(),
        out,
    )
    out = _DECIMAL.sub(lambda m: number_to_arabic(float(m.group(1))), out)
    out = _INT.sub(lambda m: number_to_arabic(int(m.group(1)), decimals=False), out)

    out = out.replace("_", " ").replace("%", " بالمائة ")
    out = re.sub(r"\s+", " ", out).strip()
    # Never leave Latin letters or ASCII digits in TTS input.
    out = re.sub(r"[A-Za-z]+", "", out)
    out = re.sub(r"[0-9]+", "", out)
    return re.sub(r"\s+", " ", out).strip(" .،")


def build_cycle_speech(cycle: dict) -> str:
    """Build one calm Arabic sentence set from a CycleResult-like dict."""
    parts: list[str] = []
    if cycle.get("fault"):
        parts.append("تعذر قراءة المستشعرات حالياً.")
    if "moisture_pct" in cycle:
        parts.append(f"رطوبة التربة {number_to_arabic(float(cycle['moisture_pct']))} بالمائة.")
    if "water_pct" in cycle:
        parts.append(f"مستوى الماء {number_to_arabic(float(cycle['water_pct']))} بالمائة.")
    if cycle.get("detection_class"):
        parts.append(f"حالة الورقة: {disease_to_arabic(str(cycle['detection_class']))}.")
    if "ccombined" in cycle:
        parts.append(f"الخطورة الكلية {number_to_arabic(float(cycle['ccombined']) * 100)} من مائة.")
    if cycle.get("alert"):
        parts.append("تحذير: النبات يحتاج إلى متابعة.")
    return " ".join(parts)


def _self_test() -> int:
    cases = {
        "54.2%": "أربعة وخمسون فاصلة اثنان بالمائة",
        "0.5": "صفر فاصلة خمسة",
        "100%": "مائة بالمائة",
        "20-30%": "من عشرين إلى ثلاثين بالمائة",
        "-3": "سالب ثلاثة",
        "32°C": "اثنان وثلاثون درجة مئوية",
        "12 cm": "اثنا عشر سنتيمتراً",
        "125": "مائة وخمسة وعشرون",
    }
    failed = 0
    for src, expected in cases.items():
        got = normalize_text(src)
        ok = got == expected
        failed += not ok
        print(("PASS" if ok else "FAIL"), repr(src), "->", got, "" if ok else f"(expected {expected})")
    assert disease_to_arabic("Tomato_Late_blight") == "اللفحة المتأخرة في الطماطم"
    for bad in ("54.2%", "Tomato_Late_blight", "FL-001"):
        cleaned = normalize_text(bad)
        assert not re.search(r"[A-Za-z0-9%_]", cleaned), (bad, cleaned)
    print("self-test:", "ok" if not failed else f"{failed} failed")
    return 1 if failed else 0


def main(argv: list[str]) -> int:
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if argv[0] == "--self-test":
        return _self_test()
    if argv[0] == "--disease":
        print(disease_to_arabic(argv[1] if len(argv) > 1 else ""))
        return 0
    print(normalize_text(" ".join(argv)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
