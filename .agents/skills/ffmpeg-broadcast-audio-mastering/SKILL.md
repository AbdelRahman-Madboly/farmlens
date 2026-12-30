---
name: ffmpeg-broadcast-audio-mastering
description: "Broadcast-grade FFmpeg dialogue mastering, loudness normalization (-16 LUFS dialogue / -14 LUFS final delivery), 48 kHz WAV SFX synthesis, smart music ducking (including hard-muting for live Piper TTS playback), Omni Flash 1080p/30fps B-roll conforming, and metadata manifest generation for FarmLens video production. Use whenever preprocessing raw speaker footage, normalizing audio mismatches, generating SFX, or fixing sync/clipping issues."
---

# FFmpeg Broadcast Audio & Media Mastering (FarmLens)

Sound accounts for **50% of perceived cinema quality**. In FarmLens raw recordings, speaker volume varies drastically (`v1_s4_peshoy.mp4` averages `-25.3 dB` while `v2_peshoy.mp4` averages `-17.3 dB` — an **8.0 dB jump**). This skill enforces a deterministic FFmpeg + 48 kHz mastering chain so Peshoy, Mahmoud, B-roll, SFX, and Piper TTS blend like one studio production.

---

## 1. Universal 48 kHz Sample-Rate Lock
Every audio stream entering Remotion MUST be **48,000 Hz (`48 kHz`)**:
- Preprocessed speaker clips: `AAC 48 kHz` (or lossless `PCM WAV` sidecar for `useAudioData()`).
- Synthesized procedural SFX (`scripts/generate_sfx.py`): **48,000 Hz, 16-bit PCM WAV**.
- Background music bed: conformed to **48,000 Hz**.
Mismatched sample rates (44.1 kHz / 22.05 kHz mixed with 48 kHz) cause subtle drift and click artifacts in Remotion renders.

---

## 2. Two-Pass Dialogue Mastering Chain (Peshoy & Mahmoud)

Run this exact chain on EVERY clip in `media/raw/peshoy/` and `media/raw/mahmoud/` via `scripts/preprocess_media.py`:

```bash
# Pass 1: Measure loudness (parse JSON output for input_i, input_tp, input_lra, input_thresh)
ffmpeg -i input.mp4 -vn \
  -af "highpass=f=80,equalizer=f=180:t=q:w=1.2:g=1.2,equalizer=f=3000:t=q:w=1.5:g=2.5,acompressor=threshold=-20dB:ratio=2.5:attack=10:release=120,loudnorm=I=-16:TP=-1.5:LRA=9:print_format=json" \
  -f null -

# Pass 2: Apply linear loudnorm + conform video to 30fps CFR (prevents VFR audio drift!)
ffmpeg -y -i input.mp4 \
  -vf "fps=30,format=yuv420p" \
  -af "highpass=f=80,equalizer=f=180:t=q:w=1.2:g=1.2,equalizer=f=3000:t=q:w=1.5:g=2.5,acompressor=threshold=-20dB:ratio=2.5:attack=10:release=120,loudnorm=I=-16:TP=-1.5:LRA=9:measured_I=<MI>:measured_TP=<MTP>:measured_LRA=<MLRA>:measured_thresh=<MTH>:linear=true" \
  -c:v libx264 -crf 16 -preset fast -c:a aac -ar 48000 -b:a 192k \
  processed/clip.mp4
```

**Why `fps=30` CFR is mandatory:** Smartphone footage (e.g. Samsung Galaxy A12) often records Variable Frame Rate (VFR). Conforming to Constant Frame Rate (`30 fps`) in FFmpeg guarantees zero lip-sync drift inside Remotion's `<OffthreadVideo>`.

### Also Extract Companion WAV for Audio-Reactive Scenes
For `v2_s4.mp4` (which contains the live **Piper Arabic TTS** voiceover), also export `processed/v2_s4_audio.wav` (`-ar 48000 -ac 1`) so Remotion's `useAudioData()` can drive the real emerald waveform visualizer with millisecond accuracy.

---

## 3. Smart Repeat Trim (`v1_s4_peshoy.mp4`)
In `v1_s4_peshoy.mp4`, Peshoy repeats the image-clarity/freshness point twice between `00:05` and `00:22`.
- Inspect exact word boundaries using `ffprobe` / silence detection (`silencedetect=n=-35dB:d=0.25`).
- Support a config flag `TRIM_PESHOY_REPEAT = True` that cleanly excises the duplicate clause with a **30 ms audio crossfade** (`acrossfade=d=0.03`) while Remotion covers the exact edit point with a full-screen `QualityGateHUD` or `broll_04` cutaway—making the cut 100% invisible and saving ~11–13 seconds.

---

## 4. Omni Flash AI B-Roll Conforming (`media/raw/broll/*.mp4`)
Every generated 10-second B-roll clip MUST be conformed before entering Remotion:
```bash
ffmpeg -y -i broll_raw.mp4 -an \
  -vf "scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080,fps=30,eq=contrast=1.04:saturation=1.05,format=yuv420p" \
  -c:v libx264 -crf 16 -preset fast \
  processed/broll_01_farmer_dilemma.mp4
```
- `-an` strips any random AI audio artifacts completely.
- Exact `1920x1080 @ 30fps` eliminates frame-size scaling stutter.

---

## 5. Sound Design Rules & Procedural 48 kHz SFX Kit
Generate a clean, subtle, non-cheesy 48 kHz WAV SFX pack in `scripts/generate_sfx.py`:
- `whoosh_soft.wav` (band-pass filtered pink noise sweep, `0.35s`, peak `-14 dB`) — transitions.
- `tech_tick.wav` (crisp 2.4 kHz short sine-click transient, `0.04s`, peak `-14 dB`) — number counters & checklist hits.
- `alarm_pulse.wav` (warm low 110 Hz + 220 Hz muted pulse, `0.45s`, peak `-14 dB`) — `0.594` false alarm / `50%` flatline / live faults.
- `emerald_chime.wav` (clean major-9th harmonic bell chord, `1.1s`, peak `-14 dB`) — `0.594 → 0.01` resolution & closing FarmLens logo.
- `ambient_bed_fallback.wav` (gentle pulsing low documentary pad in D minor/F major, 48 kHz) — used automatically if `media/music/bed.mp3` is not supplied.

### Sync & Ducking Laws
- **Pre-Roll Hit Rule:** Start impact SFX (`whoosh`, `tick`, `alarm_pulse`) **2–3 frames BEFORE** the visual hit lands (early feels tight; late feels broken).
- **Music Bed Levels:**
  - Under speech: **`-24 dB`** (`volume={0.07}` to `0.10`)
  - Transitions / Intro / Outro stinger: **`-15 dB`** (`volume={0.22}`)
  - During live **Piper Arabic TTS** demo in `v2_s4`: **HARD MUTE (`volume={0}`, 10-frame fade out/in)** so the offline Arabic voiceover shines crystal clear.
- **Final Delivery Master Check:** Verify rendered `out/v1_master.mp4` and `out/v2_master.mp4` integrated loudness sits cleanly around **`-14 to -16 LUFS`** with True Peak **`≤ -1.0 dBTP`** (zero clipping).

---

## 6. Auto-Generated `media/processed/manifest.json`
`preprocess_media.py` must probe every available clip with `ffprobe` and write `media/processed/manifest.json` containing:
- `exists: boolean`
- `durationSec: number`
- `durationFrames: number` (`Math.round(durationSec * 30)`)
- `file: string` (relative to `public/`)
- `audioWav?: string` (for `v2_s4` audio-reactive waveform)
- `measuredLufs: number`

This guarantees that dropping Mahmoud's clips or Omni Flash clips later automatically recalculates every timeline offset with zero manual frame editing.
