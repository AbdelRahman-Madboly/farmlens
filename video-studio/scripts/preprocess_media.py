#!/usr/bin/env python3
"""
FarmLens Broadcast Audio Mastering & Smart Multi-Take Cutter (2:00 Hard-Cap Edition)
- Reads media/trim_spec.json for explicit multi-take keep intervals OR smart pause tightening
- Masters all speaker clips with two-pass EBU R128 (-16 LUFS) + 30fps CFR + 48 kHz AAC
- Splices cut takes cleanly with 30 ms audio crossfades (zero clicks)
- Conforms Omni Flash B-roll to silent 1920x1080 @ 30fps
- Emits media/processed/manifest.json + enforces <= 120.0s per-video budget report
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
PROCESSED_DIR = ROOT / "media" / "processed"
MUSIC_DIR = ROOT / "media" / "music"
TRIM_SPEC_PATH = ROOT / "media" / "trim_spec.json"

HARD_CAP_SEC = 120.0
STINGER_SEC = 2.0
J_CUT_OVERLAP_SEC = 0.40

# 2:00 Hard-Cap Default Budgets (each video <= 120.0s standalone!)
SPEAKER_CLIPS: dict[str, dict[str, Any]] = {
    # Peshoy's 4 clips
    "v1_s2_peshoy": {"folder": "peshoy", "filename": "v1_s2_peshoy.mp4", "defaultSec": 31.0},
    "v1_s4_peshoy": {"folder": "peshoy", "filename": "v1_s4_peshoy.mp4", "defaultSec": 29.0},
    "v1_s6_peshoy": {"folder": "peshoy", "filename": "v1_s6_peshoy.mp4", "defaultSec": 9.5},
    "v2_peshoy": {"folder": "peshoy", "filename": "v2_peshoy.mp4", "defaultSec": 29.5},
    # Mahmoud's 7 condensed clips (2:00 budget per video)
    "v1_s1": {"folder": "mahmoud", "filename": "v1_s1.mp4", "defaultSec": 14.0},
    "v1_s3": {"folder": "mahmoud", "filename": "v1_s3.mp4", "defaultSec": 16.5},
    "v1_s5": {"folder": "mahmoud", "filename": "v1_s5.mp4", "defaultSec": 14.5},
    "v1_s7": {"folder": "mahmoud", "filename": "v1_s7.mp4", "defaultSec": 3.5},
    "v2_s1": {"folder": "mahmoud", "filename": "v2_s1.mp4", "defaultSec": 14.0},
    "v2_s3": {"folder": "mahmoud", "filename": "v2_s3.mp4", "defaultSec": 35.5},
    "v2_s4": {"folder": "mahmoud", "filename": "v2_s4.mp4", "defaultSec": 36.5},
}

BROLL_CLIPS: dict[str, dict[str, Any]] = {
    "broll_01_farmer_dilemma": {"filename": "broll_01_farmer_dilemma.mp4", "defaultSec": 10.0},
    "broll_02_lab_to_field_collapse": {"filename": "broll_02_lab_to_field_collapse.mp4", "defaultSec": 10.0},
    "broll_03_root_zone_cross_section": {"filename": "broll_03_root_zone_cross_section.mp4", "defaultSec": 10.0},
    "broll_04_node_on_tree_field": {"filename": "broll_04_node_on_tree_field.mp4", "defaultSec": 10.0},
    "broll_05_farmer_relief_voiceover": {"filename": "broll_05_farmer_relief_voiceover.mp4", "defaultSec": 10.0},
}

BASE_AUDIO_CHAIN = (
    "highpass=f=80,"
    "equalizer=f=180:t=q:w=1.2:g=1.2,"
    "equalizer=f=3000:t=q:w=1.5:g=2.5,"
    "acompressor=threshold=-20dB:ratio=2.5:attack=10:release=120"
)


def run_cmd(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, text=True, capture_output=True, check=False)


def probe_duration(path: Path) -> float:
    res = run_cmd([
        "ffprobe", "-v", "error", "-show_entries", "format=duration",
        "-of", "default=noprint_wrappers=1:nokey=1", str(path),
    ])
    try:
        return round(float(res.stdout.strip()), 3)
    except ValueError:
        return 0.0


def load_trim_spec() -> dict[str, Any]:
    if TRIM_SPEC_PATH.exists():
        return json.loads(TRIM_SPEC_PATH.read_text(encoding="utf-8"))
    return {"hardCapSec": HARD_CAP_SEC, "crossfadeSec": 0.03, "maxInternalPauseSec": 0.35, "clips": {}}


def measure_loudnorm(path: Path, apply_chain: bool = True) -> dict[str, Any]:
    chain = f"{BASE_AUDIO_CHAIN}," if apply_chain else ""
    af = f"{chain}loudnorm=I=-16:TP=-1.5:LRA=9:print_format=json"
    res = run_cmd(["ffmpeg", "-i", str(path), "-vn", "-af", af, "-f", "null", "-"])
    match = re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", res.stderr or "", re.DOTALL)
    if not match:
        return {"input_i": "-18.0", "input_tp": "-2.0", "input_lra": "6.0", "input_thresh": "-28.0"}
    return json.loads(match.group(0))


def detect_silences(path: Path, noise_db: str = "-35dB", min_dur: float = 0.30) -> list[tuple[float, float]]:
    res = run_cmd([
        "ffmpeg", "-i", str(path), "-vn",
        "-af", f"silencedetect=n={noise_db}:d={min_dur}", "-f", "null", "-",
    ])
    silences: list[tuple[float, float]] = []
    cur_start: float | None = None
    for line in (res.stderr or "").splitlines():
        ms = re.search(r"silence_start:\s*([0-9.]+)", line)
        me = re.search(r"silence_end:\s*([0-9.]+)", line)
        if ms:
            cur_start = float(ms.group(1))
        elif me and cur_start is not None:
            silences.append((float(cur_start), float(me.group(1))))
            cur_start = None
    return silences


def compute_keep_segments(
    clip_id: str,
    raw_path: Path,
    raw_dur: float,
    clip_spec: dict[str, Any],
    global_spec: dict[str, Any],
) -> tuple[list[tuple[float, float]], list[str]]:
    notes: list[str] = []
    explicit_keep = clip_spec.get("keep")
    if explicit_keep and isinstance(explicit_keep, list):
        segs = [(max(0.0, float(s)), min(raw_dur, float(e))) for s, e in explicit_keep if float(e) > float(s) + 0.08]
        notes.append(f"explicit_keep({len(segs)} segs)")
        return segs, notes

    silences = detect_silences(raw_path)

    # 1) Special case: Peshoy repeat excise in v1_s4_peshoy (0:11.5 - 0:22.0)
    if clip_id == "v1_s4_peshoy" and clip_spec.get("exciseRepeat", True):
        cut_start, cut_end = 11.5, 22.0
        for s, e in silences:
            mid = (s + e) / 2.0
            if 10.0 <= mid <= 13.5:
                cut_start = round(mid, 3)
                break
        for s, e in silences:
            mid = (s + e) / 2.0
            if 20.5 <= mid <= 23.0:
                cut_end = round(mid, 3)
                break
        base_segs = [(0.0, cut_start), (cut_end, raw_dur)]
        notes.append(f"excised_repeat({cut_start:.2f}s..{cut_end:.2f}s)")
    else:
        base_segs = [(0.0, raw_dur)]

    # 2) Auto-trim leading/trailing silence & tighten long internal pauses (> maxInternalPauseSec)
    if not clip_spec.get("tightenPauses", False):
        return base_segs, notes

    pad = 0.14
    max_pause = float(global_spec.get("maxInternalPauseSec", 0.35))
    refined: list[tuple[float, float]] = []

    for seg_s, seg_e in base_segs:
        cur = seg_s
        for sil_s, sil_e in silences:
            if sil_e <= seg_s or sil_s >= seg_e:
                continue
            overlap_s = max(seg_s, sil_s)
            overlap_e = min(seg_e, sil_e)
            sil_len = overlap_e - overlap_s

            # Leading silence
            if overlap_s <= seg_s + 0.15 and sil_len > 0.25:
                cur = max(cur, overlap_e - pad)
                continue
            # Trailing silence
            if overlap_e >= seg_e - 0.15 and sil_len > 0.25:
                seg_e = min(seg_e, overlap_s + pad)
                continue
            # Long internal pause -> collapse to max_pause
            if sil_len > max_pause + 0.15:
                end_part = min(seg_e, overlap_s + max_pause * 0.5)
                if end_part > cur + 0.15:
                    refined.append((round(cur, 3), round(end_part, 3)))
                cur = max(cur, overlap_e - max_pause * 0.5)

        if seg_e > cur + 0.15:
            refined.append((round(cur, 3), round(seg_e, 3)))

    if refined and (len(refined) > 1 or refined[0][0] > 0.2 or refined[0][1] < raw_dur - 0.2):
        notes.append(f"tightened({len(refined)} segs)")
        return refined, notes
    return base_segs, notes


def master_speaker_clip(
    clip_id: str,
    raw_path: Path,
    out_path: Path,
    clip_spec: dict[str, Any],
    global_spec: dict[str, Any],
) -> dict[str, Any]:
    raw_dur = probe_duration(raw_path)
    stats = measure_loudnorm(raw_path)
    mi = stats.get("input_i", "-18.0")
    mtp = stats.get("input_tp", "-2.0")
    mlra = stats.get("input_lra", "6.0")
    mth = stats.get("input_thresh", "-28.0")

    af = (
        f"{BASE_AUDIO_CHAIN},"
        f"loudnorm=I=-16:TP=-1.5:LRA=9:"
        f"measured_I={mi}:measured_TP={mtp}:measured_LRA={mlra}:measured_thresh={mth}:linear=true"
    )

    keep_segs, notes = compute_keep_segments(clip_id, raw_path, raw_dur, clip_spec, global_spec)
    cf = float(global_spec.get("crossfadeSec", 0.03))
    atempo = float(clip_spec.get("atempo", 1.0))
    if abs(atempo - 1.0) > 0.005:
        notes.append(f"atempo={atempo:.2f}")
    print(f"[master] {clip_id}: raw={raw_dur:.2f}s | notes={notes or ['full']}")

    tempo_v = f"/({atempo:.4f})" if abs(atempo - 1.0) > 0.005 else ""
    tempo_a = f",atempo={atempo:.4f}" if abs(atempo - 1.0) > 0.005 else ""

    if len(keep_segs) == 1 and keep_segs[0][0] <= 0.05 and keep_segs[0][1] >= raw_dur - 0.05:
        cmd = [
            "ffmpeg", "-y", "-i", str(raw_path),
            "-vf", f"fps=30,setpts=(PTS-STARTPTS){tempo_v},format=yuv420p",
            "-af", f"{af}{tempo_a}",
            "-shortest",
            "-c:v", "libx264", "-crf", "16", "-preset", "fast",
            "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
            str(out_path),
        ]
    elif len(keep_segs) == 1:
        s, e = keep_segs[0]
        cmd = [
            "ffmpeg", "-y", "-i", str(raw_path),
            "-vf", f"fps=30,trim=start={s}:end={e},setpts=(PTS-STARTPTS){tempo_v},format=yuv420p",
            "-af", f"atrim=start={s}:end={e},asetpts=PTS-STARTPTS,{af}{tempo_a}",
            "-shortest",
            "-c:v", "libx264", "-crf", "16", "-preset", "fast",
            "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
            str(out_path),
        ]
    else:
        n = len(keep_segs)
        v_splits = "".join(f"[v{i}]" for i in range(n))
        a_splits = "".join(f"[a{i}]" for i in range(n))
        parts = [
            f"[0:v]fps=30,format=yuv420p,split={n}{v_splits}",
            f"[0:a]{af},asplit={n}{a_splits}",
        ]
        v_outs = []
        a_outs = []
        for i, (s, e) in enumerate(keep_segs):
            parts.append(f"[v{i}]trim=start={s}:end={e},setpts=PTS-STARTPTS[vt{i}]")
            parts.append(f"[a{i}]atrim=start={s}:end={e},asetpts=PTS-STARTPTS[at{i}]")
            v_outs.append(f"[vt{i}]")
            a_outs.append(f"[at{i}]")
        if tempo_v:
            parts.append(f"{''.join(v_outs)}concat=n={n}:v=1:a=0,setpts=(PTS-STARTPTS){tempo_v},fps=30[vout]")
        else:
            parts.append(f"{''.join(v_outs)}concat=n={n}:v=1:a=0[vout]")

        # Chain 30ms acrossfades across audio segments
        prev = a_outs[0]
        for i in range(1, n):
            nxt = a_outs[i]
            out_lbl = "[aconcat]" if i == n - 1 else f"[ax{i}]"
            parts.append(f"{prev}{nxt}acrossfade=d={cf}:c1=tri:c2=tri{out_lbl}")
            prev = out_lbl
        if tempo_a:
            parts.append(f"[aconcat]atempo={atempo:.4f}[aout]")
        else:
            parts.append("[aconcat]anull[aout]")

        fc = ";".join(parts)
        cmd = [
            "ffmpeg", "-y", "-i", str(raw_path),
            "-filter_complex", fc,
            "-map", "[vout]", "-map", "[aout]",
            "-shortest",
            "-c:v", "libx264", "-crf", "16", "-preset", "fast",
            "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
            str(out_path),
        ]

    res = run_cmd(cmd)
    if res.returncode != 0:
        raise RuntimeError(f"FFmpeg failed for {clip_id}:\n{res.stderr}")

    # Optional: Mix real FarmLens Arabic Piper TTS WAV into silent spotlight window (e.g. v2_s4)
    piper_rel = clip_spec.get("piperFile")
    piper_at = float(clip_spec.get("piperInjectAtSec", 0.0))
    if piper_rel and (ROOT / piper_rel).exists():
        piper_path = ROOT / piper_rel
        delay_ms = int(round(piper_at * 1000))
        tmp_mixed = out_path.with_suffix(".mixed.mp4")
        mix_fc = (
            f"[1:a]adelay={delay_ms}|{delay_ms},aresample=48000[tts];"
            f"[0:a]aresample=48000[main];"
            f"[main][tts]amix=inputs=2:duration=first:dropout_transition=0,volume=2.0[aout]"
        )
        mix_res = run_cmd([
            "ffmpeg", "-y", "-i", str(out_path), "-i", str(piper_path),
            "-filter_complex", mix_fc,
            "-map", "0:v", "-map", "[aout]",
            "-c:v", "copy", "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
            str(tmp_mixed),
        ])
        if mix_res.returncode == 0:
            tmp_mixed.replace(out_path)
            notes.append(f"injected_piper@{piper_at:.2f}s")
        else:
            print(f"[warn] Piper mix failed for {clip_id}: {mix_res.stderr}")

    post_stats = measure_loudnorm(out_path, apply_chain=False)
    dur = probe_duration(out_path)
    entry: dict[str, Any] = {
        "exists": True,
        "rawDurationSec": raw_dur,
        "durationSec": dur,
        "durationFrames": max(1, round(dur * 30)),
        "file": f"media/processed/{out_path.name}",
        "measuredLufs": float(post_stats.get("input_i", -16.0)),
        "keepSegments": keep_segs,
        "editNotes": notes,
    }

    if clip_id == "v2_s4":
        wav_path = PROCESSED_DIR / "v2_s4_audio.wav"
        wav_res = run_cmd([
            "ffmpeg", "-y", "-i", str(out_path),
            "-vn", "-ac", "1", "-ar", "48000", "-c:a", "pcm_s16le",
            str(wav_path),
        ])
        if wav_res.returncode == 0:
            entry["audioWav"] = f"media/processed/{wav_path.name}"

    return entry


def conform_broll_clip(clip_id: str, raw_path: Path, out_path: Path) -> dict[str, Any]:
    print(f"[broll] Conforming {clip_id} -> 1920x1080 @ 30fps silent")
    vf = (
        "scale=1920:1080:force_original_aspect_ratio=increase,"
        "crop=1920:1080,fps=30,eq=contrast=1.04:saturation=1.05,format=yuv420p"
    )
    res = run_cmd([
        "ffmpeg", "-y", "-i", str(raw_path), "-an",
        "-vf", vf,
        "-c:v", "libx264", "-crf", "16", "-preset", "fast",
        str(out_path),
    ])
    if res.returncode != 0:
        raise RuntimeError(f"FFmpeg failed for {clip_id}:\n{res.stderr}")
    dur = probe_duration(out_path)
    return {
        "exists": True,
        "durationSec": dur,
        "durationFrames": max(1, round(dur * 30)),
        "file": f"media/processed/{out_path.name}",
        "measuredLufs": None,
    }


def compute_video_budget(clips: dict[str, Any], ids: list[str]) -> float:
    raw_sum = sum(float(clips[cid]["durationSec"]) for cid in ids)
    overlaps = max(0, len(ids) - 1) * J_CUT_OVERLAP_SEC
    return round(raw_sum + STINGER_SEC - overlaps, 2)


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--only", nargs="*", help="Only re-process these clip IDs (preserving others from existing manifest.json)")
    args = parser.parse_args()
    only_set = set(args.only) if args.only else None

    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)
    trim_spec = load_trim_spec()
    clips_spec = trim_spec.get("clips", {})
    manifest_path = PROCESSED_DIR / "manifest.json"
    existing_clips = {}
    if only_set and manifest_path.exists():
        existing_clips = json.loads(manifest_path.read_text(encoding="utf-8")).get("clips", {})

    manifest: dict[str, Any] = {
        "fps": 30,
        "width": 1920,
        "height": 1080,
        "hardCapSec": HARD_CAP_SEC,
        "stingerSec": STINGER_SEC,
        "jCutOverlapSec": J_CUT_OVERLAP_SEC,
        "clips": {},
        "musicBed": None,
    }

    for clip_id, meta in SPEAKER_CLIPS.items():
        if only_set and clip_id not in only_set and clip_id in existing_clips:
            manifest["clips"][clip_id] = existing_clips[clip_id]
            continue
        raw_path = RAW_DIR / meta["folder"] / meta["filename"]
        out_path = PROCESSED_DIR / meta["filename"]
        if raw_path.exists():
            manifest["clips"][clip_id] = master_speaker_clip(
                clip_id, raw_path, out_path, clips_spec.get(clip_id, {}), trim_spec
            )
        else:
            default_sec = float(meta["defaultSec"])
            manifest["clips"][clip_id] = {
                "exists": False,
                "durationSec": default_sec,
                "durationFrames": round(default_sec * 30),
                "file": f"media/processed/{meta['filename']}",
                "rawExpected": f"media/raw/{meta['folder']}/{meta['filename']}",
                "measuredLufs": None,
            }

    for clip_id, meta in BROLL_CLIPS.items():
        if only_set and clip_id not in only_set and clip_id in existing_clips:
            manifest["clips"][clip_id] = existing_clips[clip_id]
            continue
        raw_path = RAW_DIR / "broll" / meta["filename"]
        out_path = PROCESSED_DIR / meta["filename"]
        if raw_path.exists():
            manifest["clips"][clip_id] = conform_broll_clip(clip_id, raw_path, out_path)
        else:
            default_sec = float(meta["defaultSec"])
            manifest["clips"][clip_id] = {
                "exists": False,
                "durationSec": default_sec,
                "durationFrames": round(default_sec * 30),
                "file": f"media/processed/{meta['filename']}",
                "rawExpected": f"media/raw/broll/{meta['filename']}",
                "measuredLufs": None,
            }

    for ext in ("mp3", "wav", "m4a"):
        cand = MUSIC_DIR / f"bed.{ext}"
        if cand.exists():
            out_music = PROCESSED_DIR / "music_bed.wav"
            run_cmd([
                "ffmpeg", "-y", "-i", str(cand),
                "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le",
                str(out_music),
            ])
            manifest["musicBed"] = "media/processed/music_bed.wav"
            break

    v1_sec = compute_video_budget(
        manifest["clips"],
        ["v1_s1", "v1_s2_peshoy", "v1_s3", "v1_s4_peshoy", "v1_s5", "v1_s6_peshoy", "v1_s7"],
    )
    v2_sec = compute_video_budget(
        manifest["clips"],
        ["v2_s1", "v2_peshoy", "v2_s3", "v2_s4"],
    )
    manifest["budget"] = {
        "v1TotalSec": v1_sec,
        "v2TotalSec": v2_sec,
        "v1Within120s": v1_sec <= HARD_CAP_SEC,
        "v2Within120s": v2_sec <= HARD_CAP_SEC,
    }

    manifest_path = PROCESSED_DIR / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    present = sum(1 for c in manifest["clips"].values() if c["exists"])
    print(f"[manifest] {present}/{len(manifest['clips'])} clips present")
    print(f"[budget] Video 1 = {v1_sec:.2f}s / {HARD_CAP_SEC:.0f}s ({'OK' if v1_sec <= HARD_CAP_SEC else 'OVER BUDGET'})")
    print(f"[budget] Video 2 = {v2_sec:.2f}s / {HARD_CAP_SEC:.0f}s ({'OK' if v2_sec <= HARD_CAP_SEC else 'OVER BUDGET'})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
