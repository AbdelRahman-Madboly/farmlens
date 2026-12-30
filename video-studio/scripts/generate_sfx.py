#!/usr/bin/env python3
"""
Synthesize studio-grade 48 kHz 16-bit PCM WAV SFX & ambient documentary bed
for FarmLens Cinema Studio.
"""

from __future__ import annotations

import wave
from pathlib import Path
import numpy as np

SAMPLE_RATE = 48000
ROOT = Path(__file__).resolve().parent.parent
SFX_DIR = ROOT / "public" / "sfx"


def write_wav(path: Path, samples: np.ndarray, stereo: bool = False) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    clipped = np.clip(samples, -1.0, 1.0)
    pcm = (clipped * 32767.0).astype(np.int16)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(2 if stereo else 1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(pcm.tobytes())


def normalize_peak(samples: np.ndarray, target_db: float = -14.0) -> np.ndarray:
    peak = float(np.max(np.abs(samples)))
    if peak < 1e-9:
        return samples
    target_amp = 10 ** (target_db / 20.0)
    return samples * (target_amp / peak)


def gen_whoosh_soft() -> np.ndarray:
    dur = 0.35
    n = int(SAMPLE_RATE * dur)
    t = np.linspace(0.0, dur, n, endpoint=False)
    rng = np.random.default_rng(42)
    # Pink-ish noise via simple 3-pole smoothing + swept bandpass feel
    white = rng.standard_normal(n)
    b0 = np.zeros(n)
    b1 = np.zeros(n)
    for i in range(1, n):
        b0[i] = 0.96 * b0[i - 1] + 0.04 * white[i]
        b1[i] = 0.85 * b1[i - 1] + 0.15 * b0[i]
    env = np.sin(np.pi * (t / dur)) ** 1.6
    # Subtle warm pitch sweep underneath
    sweep = np.sin(2 * np.pi * (140 + 280 * (t / dur)) * t) * 0.18
    sig = (b1 * 1.4 + sweep) * env
    return normalize_peak(sig, -14.0)


def gen_tech_tick() -> np.ndarray:
    dur = 0.04
    n = int(SAMPLE_RATE * dur)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.exp(-t * 115.0)
    sig = (np.sin(2 * np.pi * 2400.0 * t) + 0.35 * np.sin(2 * np.pi * 4800.0 * t)) * env
    return normalize_peak(sig, -14.0)


def gen_alarm_pulse() -> np.ndarray:
    dur = 0.45
    n = int(SAMPLE_RATE * dur)
    t = np.linspace(0.0, dur, n, endpoint=False)
    env = np.sin(np.pi * (t / dur)) ** 0.8 * np.exp(-t * 3.2)
    sig = (0.7 * np.sin(2 * np.pi * 110.0 * t) + 0.35 * np.sin(2 * np.pi * 220.0 * t)) * env
    return normalize_peak(sig, -14.0)


def gen_emerald_chime() -> np.ndarray:
    dur = 1.10
    n = int(SAMPLE_RATE * dur)
    t = np.linspace(0.0, dur, n, endpoint=False)
    # Major-9th harmonic bell chord (D4, F#4, A4, C#5, E5)
    freqs = [293.66, 369.99, 440.00, 554.37, 659.25]
    weights = [0.35, 0.25, 0.25, 0.18, 0.15]
    sig = np.zeros(n)
    attack = np.minimum(1.0, t / 0.015)
    for f, w in zip(freqs, weights):
        decay = np.exp(-t * (2.2 + (f / 400.0)))
        sig += w * np.sin(2 * np.pi * f * t) * attack * decay
    return normalize_peak(sig, -14.0)


def gen_ambient_bed_fallback() -> np.ndarray:
    # 24-second seamless loopable documentary pad in D minor / F major
    dur = 24.0
    n = int(SAMPLE_RATE * dur)
    t = np.linspace(0.0, dur, n, endpoint=False)
    # Slow breathing LFO
    lfo = 0.72 + 0.28 * np.sin(2 * np.pi * (t / 6.0))
    # Warm root + fifth + minor third + ninth (low-passed harmonic feel)
    pad = (
        0.45 * np.sin(2 * np.pi * 73.42 * t)
        + 0.28 * np.sin(2 * np.pi * 110.00 * t)
        + 0.18 * np.sin(2 * np.pi * 174.61 * t)
        + 0.12 * np.sin(2 * np.pi * 220.00 * t)
        + 0.08 * np.sin(2 * np.pi * 329.63 * t)
    ) * lfo
    # Gentle fade at loop boundaries (0.15s)
    fade_n = int(SAMPLE_RATE * 0.15)
    pad[:fade_n] *= np.linspace(0.0, 1.0, fade_n)
    pad[-fade_n:] *= np.linspace(1.0, 0.0, fade_n)
    return normalize_peak(pad, -18.0)


def main() -> None:
    SFX_DIR.mkdir(parents=True, exist_ok=True)
    write_wav(SFX_DIR / "whoosh_soft.wav", gen_whoosh_soft())
    write_wav(SFX_DIR / "tech_tick.wav", gen_tech_tick())
    write_wav(SFX_DIR / "alarm_pulse.wav", gen_alarm_pulse())
    write_wav(SFX_DIR / "emerald_chime.wav", gen_emerald_chime())
    write_wav(SFX_DIR / "ambient_bed_fallback.wav", gen_ambient_bed_fallback())
    print(f"[sfx] Generated 5 studio 48 kHz WAVs in {SFX_DIR}")


if __name__ == "__main__":
    main()
