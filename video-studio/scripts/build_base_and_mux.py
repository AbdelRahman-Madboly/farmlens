#!/usr/bin/env python3
"""
Fast 720p Hybrid Broadcast Compositor for FarmLens (v1 & v2)
1. Generates crisp rounded-corner alpha masks (split & pip)
2. Builds 1280x720 @ 30fps base footage layer + broadcast audio master (-15 LUFS)
   matching Remotion's Video1Overlay / Video2Overlay frame-for-frame
3. Composites Remotion ProRes 4444 alpha overlay over base footage via FFmpeg
   at 1280x720, CRF 19, preset fast, AAC 48kHz 192k -> out/v1_master.mp4 & out/v2_master.mp4
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path
from typing import Any

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
PROCESSED_DIR = ROOT / "media" / "processed"
SFX_DIR = ROOT / "public" / "sfx"
OUT_DIR = ROOT / "out"
WORK_DIR = ROOT / "media" / "analysis" / "compositor"

FPS = 30
W, H = 1280, 720
J_CUT_FRAMES = 12  # 0.40s overlap (must match Video1Scientific.tsx & Video2Demo.tsx)

# Exact 720p (2/3 of 1080p) layout geometry
SPLIT_W, SPLIT_H = 538, 574
SPLIT_Y = 60
SPLIT_LEFT_X = 48
SPLIT_RIGHT_X = 694

PIP_W, PIP_H = 260, 154
PIP_Y = 470
PIP_LEFT_X = 48


def run_cmd(cmd: list[str]) -> None:
    res = subprocess.run(cmd, text=True, capture_output=True, check=False)
    if res.returncode != 0:
        raise RuntimeError(f"Command failed ({' '.join(cmd[:6])}...):\n{res.stderr}")


def write_rounded_mask(path: Path, w: int, h: int, radius: int) -> None:
    """Write a grayscale PNG alpha mask with smooth anti-aliased rounded corners."""
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = np.maximum(0.0, np.abs(xx - (w - 1) / 2.0) - (w / 2.0 - radius))
    dy = np.maximum(0.0, np.abs(yy - (h - 1) / 2.0) - (h / 2.0 - radius))
    dist = np.sqrt(dx * dx + dy * dy)
    alpha = np.clip((radius + 0.5 - dist) * 255.0, 0, 255).astype(np.uint8)
    # Write raw PGM (P5) which FFmpeg reads natively with zero PIL dependency
    pgm_path = path.with_suffix(".pgm")
    with open(pgm_path, "wb") as f:
        f.write(f"P5\n{w} {h}\n255\n".encode("ascii"))
        f.write(alpha.tobytes())


def sec_to_frames(sec: float) -> int:
    return round(sec * FPS)


def render_segment(
    out_seg: Path,
    dur_frames: int,
    mode: str,
    src_video: Path | None = None,
    src_start_frames: int = 0,
    focus: str = "center",
    dim: float = 0.0,
    bg_video: Path | None = None,
    bg_start_frames: int = 0,
) -> None:
    """Render one exact-duration 1280x720 @ 30fps base visual segment."""
    dur_sec = dur_frames / FPS
    start_sec = src_start_frames / FPS

    if mode == "bg" or src_video is None:
        cmd = [
            "ffmpeg", "-y",
            "-f", "lavfi", "-i", f"color=c=0x091511:s={W}x{H}:r={FPS}:d={dur_sec:.6f}",
            "-frames:v", str(dur_frames),
            "-c:v", "libx264", "-crf", "14", "-preset", "ultrafast", "-pix_fmt", "yuv420p",
            str(out_seg),
        ]
        run_cmd(cmd)
        return

    if mode == "full":
        vf_parts: list[str] = []
        extra_in: list[str] = []
        if src_start_frames == 0 and src_video.name.startswith("broll_"):
            src_frames = round(float(subprocess.check_output([
                "ffprobe", "-v", "error", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", str(src_video),
            ], text=True).strip()) * FPS)
            if 0 < src_frames < dur_frames:
                # Smooth documentary slow-mo (or loop fallback) so B-roll fills slot without a jump cut
                stretch = min(1.35, (dur_frames + 2) / src_frames)
                vf_parts.append(f"setpts={stretch:.4f}*PTS")
                extra_in = ["-stream_loop", "-1"]
        vf_parts.append(f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},fps={FPS},format=yuv420p")
        if dim > 0:
            vf_parts.append(f"eq=brightness={-dim * 0.28:.3f}")
        vf = ",".join(vf_parts)
        cmd = [
            "ffmpeg", "-y",
            *extra_in,
            "-ss", f"{start_sec:.6f}", "-i", str(src_video), "-an",
            "-vf", vf,
            "-frames:v", str(dur_frames),
            "-c:v", "libx264", "-crf", "14", "-preset", "ultrafast", "-pix_fmt", "yuv420p",
            str(out_seg),
        ]
        run_cmd(cmd)
        return

    # Split or PiP placed onto #091511 background with rounded corner PGM mask
    if mode in ("split-left", "split-right"):
        bw, bh, by = SPLIT_W, SPLIT_H, SPLIT_Y
        bx = SPLIT_LEFT_X if mode == "split-left" else SPLIT_RIGHT_X
        mask_path = WORK_DIR / "mask_split.pgm"
    else:
        bw, bh, by = PIP_W, PIP_H, PIP_Y
        bx = PIP_LEFT_X
        mask_path = WORK_DIR / "mask_pip.pgm"

    # Compute horizontal crop offset inside scaled 16:9 frame
    scaled_w = round(bh * 16 / 9)
    if scaled_w < bw:
        # Height needs to grow to cover width
        scale_expr = f"scale={bw}:-2"
        crop_expr = f"crop={bw}:{bh}:0:0"
    else:
        if focus == "left":
            cx = 0
        elif focus == "right":
            cx = max(0, scaled_w - bw)
        else:
            cx = max(0, (scaled_w - bw) // 2)
        scale_expr = f"scale=-2:{bh}"
        crop_expr = f"crop={bw}:{bh}:{cx}:0"

    if bg_video is not None:
        bg_in = ["-ss", f"{bg_start_frames / FPS:.6f}", "-i", str(bg_video)]
        bg_filter = f"[0:v]scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},fps={FPS},format=yuv420p[bg];"
    else:
        bg_in = ["-f", "lavfi", "-i", f"color=c=0x091511:s={W}x{H}:r={FPS}:d={dur_sec:.6f}"]
        bg_filter = f"[0:v]fps={FPS},format=yuv420p[bg];"

    fc = (
        f"{bg_filter}"
        f"[1:v]{scale_expr},{crop_expr},fps={FPS},format=rgba[fg_raw];"
        f"[2:v]format=gray[m];"
        f"[fg_raw][m]alphamerge[fg];"
        f"[bg][fg]overlay={bx}:{by}:shortest=1[out]"
    )
    cmd = [
        "ffmpeg", "-y",
        *bg_in,
        "-ss", f"{start_sec:.6f}", "-i", str(src_video),
        "-loop", "1", "-i", str(mask_path),
        "-filter_complex", fc,
        "-map", "[out]",
        "-frames:v", str(dur_frames),
        "-c:v", "libx264", "-crf", "14", "-preset", "ultrafast", "-pix_fmt", "yuv420p",
        str(out_seg),
    ]
    run_cmd(cmd)


def build_audio_master(
    out_wav: Path,
    total_frames: int,
    voice_events: list[tuple[Path, int]],
    sfx_events: list[tuple[Path, int, float]],
    music_path: Path,
    stinger_frames: int,
    mute_window: tuple[int, int] | None = None,
) -> None:
    """Build single 48kHz broadcast audio master with J-cuts, SFX, music ducking, and optional Piper mute."""
    total_sec = total_frames / FPS
    inputs: list[str] = []
    fc_parts: list[str] = []
    mix_labels: list[str] = []

    # Input 0: looped music bed with frame-accurate volume envelope
    inputs.extend(["-stream_loop", "-1", "-i", str(music_path)])
    stinger_start_sec = (total_frames - stinger_frames) / FPS
    vol_expr = f"if(lt(t,0.7)+gt(t,{stinger_start_sec:.3f}),0.20,0.08)"
    if mute_window is not None:
        m0 = mute_window[0] / FPS
        m1 = mute_window[1] / FPS
        vol_expr = (
            f"if(between(t,{m0:.3f},{m1:.3f}),0,"
            f"if(between(t,{m0-0.33:.3f},{m0:.3f}),0.08*(({m0:.3f}-t)/0.33),"
            f"if(between(t,{m1:.3f},{m1+0.33:.3f}),0.08*((t-{m1:.3f})/0.33),"
            f"{vol_expr})))"
        )
    fc_parts.append(
        f"[0:a]atrim=0:{total_sec:.6f},asetpts=PTS-STARTPTS,aresample=48000,"
        f"aformat=channel_layouts=stereo,volume='{vol_expr}':eval=frame[music]"
    )
    mix_labels.append("[music]")

    idx = 1
    for path, start_frame in voice_events:
        if not path.exists():
            continue
        delay_ms = max(0, round((start_frame / FPS) * 1000))
        inputs.extend(["-i", str(path)])
        lbl = f"[v{idx}]"
        fc_parts.append(
            f"[{idx}:a]aresample=48000,aformat=channel_layouts=stereo,"
            f"adelay={delay_ms}|{delay_ms},apad[vraw{idx}];"
            f"[vraw{idx}]atrim=0:{total_sec:.6f}{lbl}"
        )
        mix_labels.append(lbl)
        idx += 1

    for path, start_frame, gain in sfx_events:
        if not path.exists():
            continue
        delay_ms = max(0, round((start_frame / FPS) * 1000))
        inputs.extend(["-i", str(path)])
        lbl = f"[s{idx}]"
        fc_parts.append(
            f"[{idx}:a]aresample=48000,aformat=channel_layouts=stereo,"
            f"volume={gain:.3f},adelay={delay_ms}|{delay_ms},apad[sraw{idx}];"
            f"[sraw{idx}]atrim=0:{total_sec:.6f}{lbl}"
        )
        mix_labels.append(lbl)
        idx += 1

    n_mix = len(mix_labels)
    fc_parts.append(
        f"{''.join(mix_labels)}amix=inputs={n_mix}:duration=first:dropout_transition=0,"
        f"volume={n_mix:.1f},loudnorm=I=-15:TP=-1.0:LRA=9[aout]"
    )

    cmd = [
        "ffmpeg", "-y", *inputs,
        "-filter_complex", ";".join(fc_parts),
        "-map", "[aout]",
        "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le",
        str(out_wav),
    ]
    run_cmd(cmd)


def concat_segments(segs: list[Path], out_mp4: Path) -> None:
    list_file = out_mp4.with_suffix(".concat.txt")
    list_file.write_text("\n".join(f"file '{p.resolve()}'" for p in segs) + "\n", encoding="utf-8")
    run_cmd([
        "ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", str(list_file),
        "-c", "copy", str(out_mp4),
    ])


def build_v1_base(manifest: dict[str, Any]) -> tuple[Path, Path, int]:
    clips = manifest["clips"]
    s1 = clips["v1_s1"]["durationFrames"]
    s2 = clips["v1_s2_peshoy"]["durationFrames"]
    s3 = clips["v1_s3"]["durationFrames"]
    s4 = clips["v1_s4_peshoy"]["durationFrames"]
    s5 = clips["v1_s5"]["durationFrames"]
    s6 = clips["v1_s6_peshoy"]["durationFrames"]
    s7 = clips["v1_s7"]["durationFrames"]
    stinger = sec_to_frames(manifest.get("stingerSec", 2.0))

    t1 = 0
    t2 = t1 + s1 - J_CUT_FRAMES
    t3 = t2 + s2 - J_CUT_FRAMES
    t4 = t3 + s3 - J_CUT_FRAMES
    t5 = t4 + s4 - J_CUT_FRAMES
    t6 = t5 + s5 - J_CUT_FRAMES
    t7 = t6 + s6 - J_CUT_FRAMES
    total = min(3600, t7 + s7 + stinger)

    seg_dir = WORK_DIR / "v1_segs"
    seg_dir.mkdir(parents=True, exist_ok=True)
    segs: list[Path] = []

    def add_seg(name: str, dur: int, mode: str, src: Path | None = None, start: int = 0, focus: str = "center") -> None:
        if dur <= 0:
            return
        p = seg_dir / f"{len(segs):02d}_{name}.mp4"
        render_segment(p, dur, mode, src, start, focus)
        segs.append(p)

    # Scene 1 (duration t2 - t1 = s1 - J_CUT_FRAMES)
    d1 = t2 - t1
    f_spk = round(s1 * 0.45)
    f_col = round(s1 * 0.64)
    add_seg("s1_broll1", min(d1, f_spk), "full", ROOT / clips["broll_01_farmer_dilemma"]["file"])
    add_seg("s1_mahmoud", max(0, min(d1, f_col) - f_spk), "full", ROOT / clips["v1_s1"]["file"], f_spk)
    add_seg("s1_broll2", max(0, d1 - f_col), "full", ROOT / clips["broll_02_lab_to_field_collapse"]["file"])

    # Scene 2 (t3 - t2 = s2 - J_CUT_FRAMES)
    d2 = t3 - t2
    f_flat = round(s2 * 0.50)
    add_seg("s2_peshoy_split", min(d2, f_flat), "split-left", ROOT / clips["v1_s2_peshoy"]["file"], 0, "left")
    add_seg("s2_peshoy_pip", max(0, d2 - f_flat), "pip-bottom-left", ROOT / clips["v1_s2_peshoy"]["file"], f_flat, "left")

    # Scene 3 (t4 - t3 = s3 - J_CUT_FRAMES)
    d3 = t4 - t3
    f_root = round(s3 * 0.68)
    f_aruco = round(s3 * 0.85)
    add_seg("s3_math", min(d3, f_root), "bg")
    add_seg("s3_broll3", max(0, min(d3, f_aruco) - f_root), "full", ROOT / clips["broll_03_root_zone_cross_section"]["file"])
    add_seg("s3_aruco", max(0, d3 - f_aruco), "split-right", ROOT / clips["v1_s3"]["file"], f_aruco, "right")

    # Scene 4 (t5 - t4 = s4 - J_CUT_FRAMES)
    d4 = t5 - t4
    f_gate = round(s4 * 0.18)
    f_phone = round(s4 * 0.45)
    add_seg("s4_broll4", min(d4, f_gate), "full", ROOT / clips["broll_04_node_on_tree_field"]["file"])
    add_seg("s4_gate", max(0, min(d4, f_phone) - f_gate), "split-left", ROOT / clips["v1_s4_peshoy"]["file"], f_gate, "left")
    add_seg("s4_pip", max(0, d4 - f_phone), "pip-bottom-left", ROOT / clips["v1_s4_peshoy"]["file"], f_phone, "left")

    # Scene 5 (t6 - t5 = s5 - J_CUT_FRAMES)
    d5 = t6 - t5
    f_ph2 = round(s5 * 0.62)
    add_seg("s5_phones", min(d5, f_ph2), "split-right", ROOT / clips["v1_s5"]["file"], 0, "right")
    add_seg("s5_phase2", max(0, d5 - f_ph2), "bg")

    # Scene 6 (t7 - t6 = s6 - J_CUT_FRAMES)
    add_seg("s6_peshoy", t7 - t6, "full", ROOT / clips["v1_s6_peshoy"]["file"], 0)

    # Scene 7 + Stinger (total - t7)
    d7 = total - t7
    f_half = round(s7 * 0.48)
    add_seg("s7_mahmoud", min(d7, f_half), "full", ROOT / clips["v1_s7"]["file"], 0)
    add_seg("s7_broll5", max(0, min(d7, s7) - f_half), "full", ROOT / clips["broll_05_farmer_relief_voiceover"]["file"])
    add_seg("s7_stinger", max(0, d7 - s7), "bg")

    base_mp4 = WORK_DIR / "v1_base.mp4"
    concat_segments(segs, base_mp4)

    voice_events = [
        (ROOT / clips["v1_s1"]["file"], t1),
        (ROOT / clips["v1_s2_peshoy"]["file"], t2),
        (ROOT / clips["v1_s3"]["file"], t3),
        (ROOT / clips["v1_s4_peshoy"]["file"], t4),
        (ROOT / clips["v1_s5"]["file"], t5),
        (ROOT / clips["v1_s6_peshoy"]["file"], t6),
        (ROOT / clips["v1_s7"]["file"], t7),
    ]
    sfx_preroll_s1 = max(0, round((s1 - f_col) * 0.30))
    disconnect_at = round((s2 - f_flat) * 0.25)
    f_prism = round(s3 * 0.36)
    sfx_events = [
        (SFX_DIR / "alarm_pulse.wav", t1 + f_col + sfx_preroll_s1, 0.55),
        (SFX_DIR / "alarm_pulse.wav", t2 + f_flat + max(0, disconnect_at - 2), 0.60),
        (SFX_DIR / "emerald_chime.wav", t3 + f_prism + 18, 0.55),
        (SFX_DIR / "emerald_chime.wav", t7 + s7, 0.65),
    ]
    music_path = ROOT / (manifest.get("musicBed") or "public/sfx/ambient_bed_fallback.wav")
    if not music_path.exists():
        music_path = SFX_DIR / "ambient_bed_fallback.wav"

    audio_wav = WORK_DIR / "v1_audio.wav"
    build_audio_master(audio_wav, total, voice_events, sfx_events, music_path, stinger)
    return base_mp4, audio_wav, total


def build_v2_base(manifest: dict[str, Any]) -> tuple[Path, Path, int]:
    clips = manifest["clips"]
    s1 = clips["v2_s1"]["durationFrames"]
    s2 = clips["v2_peshoy"]["durationFrames"]
    s3 = clips["v2_s3"]["durationFrames"]
    s4 = clips["v2_s4"]["durationFrames"]
    stinger = sec_to_frames(manifest.get("stingerSec", 2.0))

    t1 = 0
    t2 = t1 + s1 - J_CUT_FRAMES
    t3 = t2 + s2 - J_CUT_FRAMES
    t4 = t3 + s3 - J_CUT_FRAMES
    total = min(3600, t4 + s4 + stinger)

    seg_dir = WORK_DIR / "v2_segs"
    seg_dir.mkdir(parents=True, exist_ok=True)
    segs: list[Path] = []

    def add_seg(
        name: str,
        dur: int,
        mode: str,
        src: Path | None = None,
        start: int = 0,
        focus: str = "center",
        bg_video: Path | None = None,
        bg_start: int = 0,
    ) -> None:
        if dur <= 0:
            return
        p = seg_dir / f"{len(segs):02d}_{name}.mp4"
        render_segment(p, dur, mode, src, start, focus, bg_video=bg_video, bg_start_frames=bg_start)
        segs.append(p)

    # Scene 1
    add_seg("s1_mahmoud", t2 - t1, "full", ROOT / clips["v2_s1"]["file"], 0)

    # Scene 2: s2_broll4 continues under s2_pip as animated background
    d2 = t3 - t2
    f_broll = round(s2 * 0.55)
    f_pip = round(s2 * 0.78)
    broll4_total = max(0, d2 - f_broll)
    broll4_dur = max(0, min(d2, f_pip) - f_broll)
    pip_dur = max(0, d2 - f_pip)
    broll4_full = seg_dir / "_s2_broll4_full.mp4"
    if broll4_total > 0:
        render_segment(broll4_full, broll4_total, "full", ROOT / clips["broll_04_node_on_tree_field"]["file"])
    add_seg("s2_peshoy_split", min(d2, f_broll), "split-left", ROOT / clips["v2_peshoy"]["file"], 0, "left")
    if broll4_dur > 0:
        add_seg("s2_broll4", broll4_dur, "full", broll4_full, 0)
    if pip_dur > 0:
        add_seg(
            "s2_pip",
            pip_dur,
            "pip-bottom-left",
            ROOT / clips["v2_peshoy"]["file"],
            f_pip,
            "left",
            bg_video=broll4_full,
            bg_start=broll4_dur,
        )

    # Scene 3
    d3 = t4 - t3
    f_close = round(s3 * 0.36)
    add_seg("s3_broll3", min(d3, f_close), "full", ROOT / clips["broll_03_root_zone_cross_section"]["file"])
    add_seg("s3_mahmoud", max(0, d3 - f_close), "full", ROOT / clips["v2_s3"]["file"], f_close)

    # Scene 4 + Stinger
    d4 = total - t4
    f_piper = sec_to_frames(25.2)
    f_finale = round(s4 * 0.88)
    add_seg("s4_phones", min(d4, f_piper), "split-right", ROOT / clips["v2_s4"]["file"], 0, "right")
    add_seg("s4_mahmoud_piper", max(0, min(d4, f_finale) - f_piper), "full", ROOT / clips["v2_s4"]["file"], f_piper)
    add_seg("s4_broll5", max(0, min(d4, s4) - f_finale), "full", ROOT / clips["broll_05_farmer_relief_voiceover"]["file"])
    add_seg("s4_stinger", max(0, d4 - s4), "bg")

    base_mp4 = WORK_DIR / "v2_base.mp4"
    concat_segments(segs, base_mp4)

    voice_events = [
        (ROOT / clips["v2_s1"]["file"], t1),
        (ROOT / clips["v2_peshoy"]["file"], t2),
        (ROOT / clips["v2_s3"]["file"], t3),
        (ROOT / clips["v2_s4"]["file"], t4),
    ]
    f_fault1 = round(s3 * 0.54)
    f_fault2 = round(s3 * 0.73)
    sfx_events = [
        (SFX_DIR / "alarm_pulse.wav", t3 + f_fault1, 0.55),
        (SFX_DIR / "alarm_pulse.wav", t3 + f_fault2, 0.60),
        (SFX_DIR / "emerald_chime.wav", t4 + s4, 0.65),
    ]
    music_path = ROOT / (manifest.get("musicBed") or "public/sfx/ambient_bed_fallback.wav")
    if not music_path.exists():
        music_path = SFX_DIR / "ambient_bed_fallback.wav"

    audio_wav = WORK_DIR / "v2_audio.wav"
    piper_mute = (t4 + sec_to_frames(25.2), t4 + sec_to_frames(31.2))
    build_audio_master(audio_wav, total, voice_events, sfx_events, music_path, stinger, mute_window=piper_mute)
    return base_mp4, audio_wav, total


def composite_master(base_mp4: Path, overlay_mov: Path, audio_wav: Path, out_mp4: Path, total_frames: int) -> None:
    print(f"[mux] Compositing {out_mp4.name} ({total_frames} frames @ 1280x720 30fps)...")
    run_cmd([
        "ffmpeg", "-y",
        "-i", str(base_mp4),
        "-i", str(overlay_mov),
        "-i", str(audio_wav),
        "-filter_complex", "[0:v][1:v]overlay=0:0:shortest=1[vout]",
        "-map", "[vout]", "-map", "2:a",
        "-frames:v", str(total_frames),
        "-c:v", "libx264", "-preset", "fast", "-crf", "19", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-ar", "48000", "-b:a", "192k",
        "-movflags", "+faststart",
        str(out_mp4),
    ])


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", choices=["v1", "v2", "both"], default="both")
    parser.add_argument("--stage", choices=["base", "mux"], default="base")
    args = parser.parse_args()

    WORK_DIR.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    write_rounded_mask(WORK_DIR / "mask_split.png", SPLIT_W, SPLIT_H, 18)
    write_rounded_mask(WORK_DIR / "mask_pip.png", PIP_W, PIP_H, 16)

    manifest = json.loads((PROCESSED_DIR / "manifest.json").read_text(encoding="utf-8"))

    if args.target in ("v1", "both"):
        if args.stage == "base":
            b1, a1, n1 = build_v1_base(manifest)
            print(f"[base] Built v1_base.mp4 & v1_audio.wav ({n1} frames = {n1/FPS:.2f}s)")
        else:
            b1 = WORK_DIR / "v1_base.mp4"
            a1 = WORK_DIR / "v1_audio.wav"
            ov1 = OUT_DIR / "v1_overlay.mov"
            n1 = int(round(float(subprocess.check_output([
                "ffprobe", "-v", "error", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", str(b1)
            ], text=True).strip()) * FPS))
            composite_master(b1, ov1, a1, OUT_DIR / "v1_master.mp4", n1)

    if args.target in ("v2", "both"):
        if args.stage == "base":
            b2, a2, n2 = build_v2_base(manifest)
            print(f"[base] Built v2_base.mp4 & v2_audio.wav ({n2} frames = {n2/FPS:.2f}s)")
        else:
            b2 = WORK_DIR / "v2_base.mp4"
            a2 = WORK_DIR / "v2_audio.wav"
            ov2 = OUT_DIR / "v2_overlay.mov"
            n2 = int(round(float(subprocess.check_output([
                "ffprobe", "-v", "error", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", str(b2)
            ], text=True).strip()) * FPS))
            composite_master(b2, ov2, a2, OUT_DIR / "v2_master.mp4", n2)

    return 0


if __name__ == "__main__":
    sys.exit(main())
