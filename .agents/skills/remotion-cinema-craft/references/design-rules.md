# Cinema Design Rules — Color, RTL Typography, Pacing & QA Checklist

## 1. Color Discipline (The 60 / 30 / 10 Law)
- **60%** Deep Botanical Obsidian (`#091511` → `#0B3D2E` drifting mesh).
- **30%** Clean Porcelain typography (`#F7FAF8`) and dark frosted framing (`rgba(7,17,14,0.78)`).
- **10%** Semantic Hero Accent — **AT MOST ONE glowing hero color per frame**:
  - Crimson (`#EF4444`) ONLY during failure / `31.4%` collapse / `50%` flatline / `0.594` false alarm / live fault alert.
  - Emerald (`#22C55E`) ONLY during healthy state / `0.01` repaired visual concern / Piper TTS wave / FarmLens brand reveal.
  - Water Blue (`#38BDF8`) ONLY during two-depth soil & inline flow meter highlights.
  - Amber (`#FBBF24`) ONLY during Quality Guard warnings & Phase 2 prespecified targets (`≥85%`, `≥20%`).
- **Glow Restraint:** Apply `drop-shadow` or `boxShadow` glow ONLY to the single focal hero element. Glowing everything creates cheap neon noise.

---

## 2. Arabic RTL + Scientific Typography Rules
- **Font Loading:** Copy `Cairo-*.ttf` and `PlusJakartaSans-*.ttf` from `app/assets/fonts/` into `video-studio/public/fonts/` and register via `@font-face` + `staticFile()`. Call `delayRender()` / `document.fonts.ready` before painting frame 0 so fonts NEVER flicker.
- **Scale Hierarchy (1920×1080 Canvas):**
  - **Hero Shock Numbers (`99.35%`, `31.4%`, `0.594`, `0.01`, `85%`):** `130px–180px`, `fontWeight: 900`, `fontVariantNumeric: "tabular-nums"`, `dir="ltr"`.
  - **Scene Titles / Pillars:** `52px–72px` (`Cairo` Bold/Black, `lineHeight: 1.18`, `dir="rtl"`).
  - **Kinetic Captions (Subtitles):** `34px–38px` (`Cairo` SemiBold, max 2 short lines, max ~42 chars/line, frosted dark pill `rgba(5,12,9,0.82)`).
  - **Claim-Gating / Telemetry Pills:** `18px–20px` (`Cairo` SemiBold or `JetBrains Mono`).
- **BiDi Isolation:** Wrap every Latin token, percentage, equation, or metric inside `<span dir="ltr" style={{ unicodeBidi: "isolate" }}>...</span>` when mixed inside Arabic RTL sentences so punctuation and minus signs never invert.
- **Pixel Gaps Only:** Use explicit `px` values (`gap: 36`) in flex containers next to giant typography—never `em`.

---

## 3. Documentary Pacing & Editorial Rhythm
- **Beat Architecture:** `HIT (motion snap)` → `HOLD (15–20 frames complete stillness so the brain absorbs the number)` → `BUILD` → `NEXT HIT`. Constant nonstop floating looks amateur; deliberate holds look expensive.
- **4-Second Visual Pulse:** Never leave an un-animated talking head on screen for `> 4.5s`. Shift smoothly across:
  - Full-Screen Omni Flash B-Roll Takeover
  - 2.5D Full-Screen Data Metaphor (Curve / ECG / Prism)
  - Editorial Split-Screen (`54%` Motion Visual / `46%` Speaker with subtle push-in)
  - Hero Speaker (`scale 1.00 → 1.05` + subtle lower third)
- **J-Cuts & L-Cuts (Cinematic Audio Overlap):**
  - Overlap incoming speaker audio **8–10 frames (`~0.3s`)** before cutting visuals where speech pauses allow, or carry outgoing B-roll 6–8 frames into the next line so Mahmoud ↔ Peshoy handoffs feel like one cohesive documentary rather than hard YouTube jump cuts.

---

## 4. Pre-Delivery Cinema QA Checklist
- [ ] Zero flat HTML bullet-card grids; all key explanations use visual metaphors (ECG flatline, live `0.594` curve, optical prism, 3D phone stage, audio-reactive wave)
- [ ] Zero linear easing anywhere; every `interpolate()` clamped on both sides
- [ ] Every entrance combines 2–3 properties and staggers by 3–6 frames
- [ ] 5-layer film stack active (`BgMesh` → Assets → Graphics → `Grade` → `Grain + Vignette`)
- [ ] Every video uses `<OffthreadVideo>`; every still image uses Ken Burns
- [ ] Local `Cairo` & `Plus Jakarta Sans` verified in extracted PNG keyframes (zero fallback fonts, zero BiDi reversals)
- [ ] Max 1 glowing hero element per frame; high legibility on all RTL captions
- [ ] Claim-Gating pills visible on every literature stat, Phase 2 target, and AI B-roll clip
- [ ] Extracted keyframes visually inspected via FFmpeg and defects fixed before declaring complete
