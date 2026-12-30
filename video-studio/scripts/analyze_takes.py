#!/usr/bin/env python3
"""
Analyze raw speaker recordings for pauses, silences, and candidate takes.
Outputs a crisp timeline breakdown to stdout and media/analysis/takes_report.json
so repeated sentences / bad takes can be cleanly trimmed in trim_spec.json.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "media" / "raw"
ANALYSIS_DIR = ROOT / "media" / "analysis"

CLIPS = [
    ("peshoy", "v1_s2_peshoy.mp4"),
    ("peshoy", "v1_s4_peshoy.mp4"),
    ("peshoy", "v1_s6_peshoy.mp4"),
    ("peshoy", "v2_peshoy.mp4"),
    ("mahmoud", "v1_s1.mp4"),
    ("mahmoud", "v1_s3.mp4"),
    ("mahmoud", "v1_s5.mp4"),
    ("mahmoud", "v1_s7.mp4"),
    ("mahmoud", "v2_s1.mp4"),
    ("mahmoud", "v2_s3.mp4"),
    ("mahmoud", "v2_s4.mp4"),
]


def probe_duration(path: Path) -> float:
    res = subprocess.run(
        [
            "ffprobe", "-v", "error", "-show_entries", "format=duration",
            "-of", "default=noprint_wrappers=1:nokey=1", str(path),
        ],
        text=True,
        capture_output=True,
        check=False,
    )
    try:
        return round(float(res.stdout.strip()), 3)
    except ValueError:
        return 0.0


def detect_speech_islands(path: Path, dur: float, noise_db: str = "-35dB", min_silence: float = 0.35) -> dict[str, Any]:
    res = subprocess.run(
        [
            "ffmpeg", "-i", str(path), "-vn",
            "-af", f"silencedetect=n={noise_db}:d={min_silence}",
            "-f", "null", "-",
        ],
        text=True,
        capture_output=True,
        check=False,
    )
    silences: list[tuple[float, float]] = []
    cur_start: float | None = None
    for line in (res.stderr or "").splitlines():
        ms = re.search(r"silence_start:\s*([0-9.]+)", line)
        me = re.search(r"silence_end:\s*([0-9.]+)", line)
        if ms:
            cur_start = float(ms.group(1))
        elif me and cur_start is not None:
            silences.append((round(cur_start, 3), round(float(me.group(1)), 3)))
            cur_start = None
    if cur_start is not None:
        silences.append((round(cur_start, 3), dur))

    speech: list[dict[str, float]] = []
    cursor = 0.0
    for s_start, s_end in silences:
        if s_start > cursor + 0.12:
            speech.append({
                "start": round(cursor, 3),
                "end": round(s_start, 3),
                "duration": round(s_start - cursor, 3),
            })
        cursor = max(cursor, s_end)
    if dur > cursor + 0.12:
        speech.append({
            "start": round(cursor, 3),
            "end": round(dur, 3),
            "duration": round(dur - cursor, 3),
        })

    return {
        "durationSec": dur,
        "silences": [{"start": s, "end": e, "duration": round(e - s, 3)} for s, e in silences],
        "speechSegments": speech,
        "totalSpeechSec": round(sum(seg["duration"] for seg in speech), 3),
    }


def main() -> int:
    ANALYSIS_DIR.mkdir(parents=True, exist_ok=True)
    report: dict[str, Any] = {"clips": {}}

    for folder, fname in CLIPS:
        clip_id = fname.removesuffix(".mp4")
        path = RAW_DIR / folder / fname
        if not path.exists():
            continue
        dur = probe_duration(path)
        info = detect_speech_islands(path, dur)
        report["clips"][clip_id] = info
        print(f"\n=== {clip_id} ({dur:.2f}s raw -> {info['totalSpeechSec']:.2f}s active speech) ===")
        for idx, seg in enumerate(info["speechSegments"], 1):
            print(f"  Take/Seg {idx:02d}: {seg['start']:6.2f}s -> {seg['end']:6.2f}s  ({seg['duration']:5.2f}s)")

        # Export lightweight 16kHz mono WAV for fast audio review / transcription
        wav_out = ANALYSIS_DIR / f"{clip_id}_review.wav"
        subprocess.run(
            ["ffmpeg", "-y", "-i", str(path), "-vn", "-ac", "1", "-ar", "16000", str(wav_out)],
            text=True,
            capture_output=True,
            check=False,
        )

    out_json = ANALYSIS_DIR / "takes_report.json"
    out_json.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"\n[analyze] Saved take breakdown to {out_json} ({len(report['clips'])} clips analyzed)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
