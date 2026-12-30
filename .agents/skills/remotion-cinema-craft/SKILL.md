---
name: remotion-cinema-craft
description: "Cinema-grade Remotion 4 motion graphics craft for FarmLens videos (Vox Documentary x Apple Keynote aesthetic). Enforces anti-PowerPoint visual metaphors, 5-layer film stack (BgMesh, Assets, Graphics, Grade, Grain+Vignette), spring/bezier physics, 2.5D virtual camera depth, Arabic RTL Cairo typography, 6GB-RAM safe rendering, and mandatory render-extract-inspect-fix QA loop. Always read BEFORE writing any Remotion code."
---

# Remotion Cinema Craft (Anti-PowerPoint Motion Graphics)

Remotion renders React components frame-by-frame into video. **Code syntax is never the bottleneck — motion design craft is.** Untrained AI generation produces flat React cards, linear opacity fades, simultaneous entrances, static backgrounds, and HTML-slide energy. This skill forbids that aesthetic and enforces cinema-grade motion design.

*(Craft principles adapted from MIT-licensed `haidrrrry/claude-remotion-skill` and extended for FarmLens 2.5D cinematography, Arabic RTL typography, and 6 GB RAM Linux hosts.)*

---

## The 12 Non-Negotiable Cinema Rules

1. **NEVER build flat HTML UI cards or PowerPoint lists.** Replace bullet-box grids with **Visual Metaphors**: live oscillating SVG curves, ECG flatlines, optical refraction prisms, macro depth cross-sections, kinetic giant typography, and spatial camera moves.
2. **NEVER use linear interpolation.** Every `interpolate()` gets a cubic bezier easing curve from `theme.ts`; every entrance prefers `spring()`. Always set `extrapolateLeft: "clamp", extrapolateRight: "clamp"`.
3. **Multi-property entrances only.** Animate 2–3 properties together (`opacity` + `translateY/X` + `scale` or `clipPath`). A lone opacity fade is forbidden.
4. **Stagger everything (3–6 frames).** Words, graph bars, indicator beams, and telemetry nodes enter sequentially—never all on frame 0.
5. **Exits are intentional and faster than entrances** (~10 frames vs ~18–22 frames) using `theme.ease.in`.
6. **Mandatory 5-Layer Film Stack in every scene (bottom to top):**
   1. Animated deep gradient mesh + subtle dot/grid parallax (`BgMesh`)
   2. Video/Photo Assets (`<OffthreadVideo>` for footage, `KenBurns` for stills)
   3. Hero Motion Graphics & RTL Kinetic Type (`Camera25D` wrapper)
   4. Unifying Color Grade overlay (`Grade` — `soft-light` tint to glue live camera + AI B-roll + UI together)
   5. Procedural Film Grain (2–4% opacity, frame-flickered) + Soft Vignette (`Grain` + `Vignette`)
7. **Always `<OffthreadVideo>`, never `<Video>`.** Every still image (`.png`/`.jpg`) MUST have gentle Ken Burns motion (`scale 1.0 → 1.07` + slow pan).
8. **Idle elements breathe.** Any hero graphic remaining on screen `> 2s` gets subtle sin-wave micro-motion (`Math.sin(frame / 28)`), while **intentional holds (15–20 frames of stillness after a big HIT)** create expensive contrast.
9. **True 2.5D Camera & Parallax.** Wrap hero graphics in a virtual camera container (`perspective(1400px)`, smooth `scale`/`translate`/`rotateY` drift) with background, midground, and foreground moving at `0.3x / 0.6x / 1.0x` parallax speeds.
10. **All timing derives from `fps`** via `useVideoConfig()`. Zero magic frame numbers; all clip durations load dynamically from `media/processed/manifest.json`.
11. **Single `src/theme.ts` source of truth.** Never inline hex colors, font families, or spring configs inside scene components. Load local fonts (`Cairo`, `Plus Jakarta Sans`) via `@font-face` + `staticFile()` — zero CDN requests at render time.
12. **Mandatory Render → Extract Frames → Visually Inspect → Fix → Re-Render Loop.** Never declare a render "done" without extracting PNG keyframes via FFmpeg and visually checking them for RTL clipping, overlap, contrast, and framing.

---

## 6 GB RAM Safe Rendering Rules (CRITICAL for this machine)

This workstation has **~6 GB RAM**. Default Remotion Chromium concurrency will trigger OOM kills on 1080p renders. Always render with:

```bash
npx remotion render src/index.ts <CompId> out/video.mp4 \
  --codec h264 \
  --crf 17 \
  --concurrency=2 \
  --image-format=jpeg \
  --jpeg-quality=92 \
  --overwrite
```

- If RAM spikes on heavy blur/3D scenes, drop to `--concurrency=1`.
- Use `--image-format=png` only for individual still QA snapshots (`npx remotion still ...`).
- If Chromium auto-download fails, locate system Chromium/Chrome or Playwright `headless_shell` and pass `--browser-executable=<path>`.

---

## Mandatory Visual QA Loop (Never Skip)

After rendering any preview or master:
```bash
# Extract 6 critical keyframes across the video for visual inspection
ffmpeg -v error -i out/v1_preview.mp4 \
  -vf "fps=1/25,scale=1280:-1" \
  -frames:v 8 out/qa_v1_%02d.png -y
```
Also render dedicated full-res stills of the 4 centerpiece motion graphics:
```bash
npx remotion still src/index.ts StillMathProof0594 out/still_0594.png --overwrite
npx remotion still src/index.ts StillEvidencePrism out/still_prism.png --overwrite
npx remotion still src/index.ts StillPhoneShowcase out/still_phones.png --overwrite
npx remotion still src/index.ts StillPhase2Gauges out/still_phase2.png --overwrite
```

Inspect every extracted frame for:
- **RTL & Font Shaping:** Arabic letters properly joined in `Cairo` (never broken disconnected glyphs or fallback Arial); `dir="rtl"` set on Arabic blocks, `dir="ltr"` isolated on numbers/equations (`0.594`, `99.35%`, `V/W/Q/A`).
- **Spacing gotcha:** Never use `em` for flex `gap` next to large `120px+` numbers (it resolves against parent `16px`). Always use explicit `px` gaps.
- **Zero clipping & safe margins:** Keep all text and HUD badges at least `64px` from horizontal edges and `54px` from vertical edges.
- **Single glowing focal point:** Maximum ONE hero glowing element per frame (no "neon Vegas" clutter).
- **Layer order:** `Grain` and `Vignette` strictly on top; `Grade` above video/B-roll.

---

## Reference Files in This Skill
- `references/motion-patterns.md` — Copy-paste cinema components (`Camera25D`, `ECGFlatlineMonitor`, `AudioReactiveWaveform`, `SpecularPhoneStage`, `BgMesh`, `Grade`, `ProceduralGrain`, `TabularCounter`, `WordRevealRTL`).
- `references/design-rules.md` — 60/30/10 color law, Arabic RTL typography scale, J-cut/L-cut rhythm, and pre-delivery checklist.
- `assets/theme.ts` — Ready-to-copy FarmLens `theme.ts`.
