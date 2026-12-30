# MASTER PRODUCTION BRIEF v3.0 (2:00 HARD-CAP DIRECTOR'S CUT) — FarmLens (`v1` & `v2`)

> **NON-NEGOTIABLE RULE (`HARD CAP <= 120.0s`):**  
> **Both Video 1 (`v1`) and Video 2 (`v2`) MUST NEVER EXCEED `2:00` (`120.0s` / `3600 frames @ 30fps`)**.  
> Every B-roll clip, motion graphic, and phone stage rides **over speaker voiceover** (zero standalone dead padding), while long pauses, false starts, and repeated sentences in raw takes are excised via `scripts/analyze_takes.py` + `media/trim_spec.json` + `scripts/preprocess_media.py` using 30 ms audio crossfades hidden beneath B-roll or full-screen visual cutaways.

---

## 1. 2:00 TIME BUDGET ARCHITECTURE (`<= 120.0s` EACH)

### Video 1 (`v1` — Scientific Story & Evidence Separation) · Target `118.5s` (Max `120.0s`)
Because Peshoy's 3 existing clips (`v1_s2_peshoy` ~31s, `v1_s4_peshoy` ~29s after repeat cut, `v1_s6_peshoy` ~9.5s after silence trim) occupy **~69.5s**, Mahmoud's 4 condensed scenes + `BrandStinger` share **~50.5s** (with `6 × 0.3s` J-cut overlaps = `~118.5s` total):

| Scene | Speaker | Target Budget | Visual Choreography (5-Layer Cinema Stack) |
| :--- | :--- | :---: | :--- |
| **`v1_s1`** | Mahmoud (condensed) | **~15.0s** | `0–35%` `broll_01` farmer dilemma → `35–60%` Mahmoud + Lower Third → `60–100%` `broll_02` + **Set-Piece #1 (`LabToFieldCollapse`: `99.35% → 31.4%`, `-67.95%`, FAO `40%`)** `[دليل من الأدبيات]` `[تصوير توضيحي]` |
| **`v1_s2_peshoy`** | Peshoy (`existing`) | **~31.0s** | `0–50%` 2.5D Split-Screen (merged image + soil = false alarm vs healthy leaf) → `50–100%` **Set-Piece #2 (`ECGFlatlineMonitor` → `⚡ UNPLUGGED` → `50.0% قيمة وهمية مضللة`)** + Peshoy PiP `[مثبت برمجياً]` |
| **`v1_s3`** | Mahmoud (condensed) | **~17.0s** | `0–38%` **Set-Piece #3 Act A (`0.594` plot `R=0.6c+0.4S` past `0.50`)** → `38–70%` **Act B (Optical Prism → `V/W/Q/A`, `0.594 → 0.01`)** → `70–100%` `broll_03` root cross-section + `ArUco` + `$50–$150` `[مثبت حسابياً]` `[تصوير توضيحي]` |
| **`v1_s4_peshoy`** | Peshoy (repeat-trimmed) | **~29.0s** | Beat 1 (`0–18%`): `broll_04` (`project-node-field.jpg` / clip) `[تصوّر ميداني للتثبيت]` → Beat 2 (`18–45%`): `QualityGateScanner` (covers repeat cut invisibly!) → Beat 3 (`45–74%`): `SpecularPhoneStage` lens clean → Beat 4 (`74–100%`): probe check resolution |
| **`v1_s5`** | Mahmoud (condensed) | **~15.0s** | `0–33%` HIL 3 fault hits `[تحقق معملي HIL]` → `33–63%` 3D `SpecularPhoneStage` + `Piper TTS` + `إرشادي فقط` → `63–100%` **Phase 2 Radial Gauges (`≥85%`, `≥20%`, 12 weeks, A–D−)** `[أهداف المرحلة الثانية — لم تُقَس حقلياً]` |
| **`v1_s6_peshoy`** | Peshoy (`existing`) | **~9.5s** | Hero Peshoy + 3 rhythmic Arabic pillars (`إيه اللي شايفه` · `إيه اللي مش متأكد منه` · `إيه الخطوة الجاية`) → `4 أدلة · قرار واحد` |
| **`v1_s7` + Stinger** | Mahmoud + `broll_05` | **~5.0s** | `0–45%` Mahmoud closing → `45–65%` `broll_05` sunset crane-up `[تصوير توضيحي]` → `65–100%` `BrandStinger` + `emerald_chime.wav` |

---

### Video 2 (`v2` — Live Prototype, Fault Injection & App v0.3.0 Demo) · Target `118.0s` (Max `120.0s`)
Peshoy's clip (`v2_peshoy` ~29.5s after silence tighten) + Mahmoud's 3 condensed scenes (`~88s`) + `BrandStinger` (`2.5s`) with J-cuts = **`~118.0s` total**:

| Scene | Speaker | Target Budget | Visual Choreography (5-Layer Cinema Stack) |
| :--- | :--- | :---: | :--- |
| **`v2_s1`** | Mahmoud (condensed) | **~14.0s** | Title bar (`FarmLens v0.3.0 — العرض العملي وحقن الأعطال`) + hardware edge pills (`100% Offline Hotspot`, `3.3V–5V DC`, `CAD v004 PETG`) + 3s inset of official `project-enclosure-3d.png` |
| **`v2_peshoy`** | Peshoy (`existing`) | **~29.5s** | `0–55%` Split-screen `Pi Camera → Raspberry Pi 4 → Flutter App` → `55–100%` full-screen `broll_04` (`project-node-field.jpg` / clip) `[تصوّر ميداني للتثبيت]` + Peshoy PiP |
| **`v2_s3`** | Mahmoud (condensed) | **~35.5s** | `0–14%` crisp slice of `broll_03` (`عمقين + عداد تدفق`) `[تصوير توضيحي]` → `14–36%` ESP32 + Pi + SQLite close-up → `36–66%` **Set-Piece #4 Fault #1 (`BLUR_DETECTED`)** → `66–100%` **Fault #2 (`PROBE_UNPLUGGED`, `~~50%~~` → `W: غير متاح` + `V: مستمرة ✅`)** |
| **`v2_s4` + Stinger** | Mahmoud + Piper TTS | **~39.0s** | `0–42%` live app / `SpecularPhoneStage` (`03`, `09`) → `42–70%` **Set-Piece #5 (`AudioReactiveWaveform` driven by `v2_s4_audio.wav`, music HARD MUTED `0%`)** → `70–90%` `[حقيقي / محاكاة]` + `[إرشادي فقط]` + `broll_05` → `90–100%` `BrandStinger` |

---

## 2. MULTI-TAKE & REPEAT CUTTING WORKFLOW (FOR MAHMOUD'S & PESHOY'S RAW FILES)

Whenever raw recordings contain repeated sentences, retakes, or long pauses:
1. Drop raw `.mp4` files into `video-studio/media/raw/{peshoy,mahmoud,broll}/`.
2. Run the take analyzer:
   ```bash
   node/rpi/.venv/bin/python video-studio/scripts/analyze_takes.py
   ```
   This detects speech islands vs silences for every clip and creates/updates `video-studio/media/trim_spec.json` (plus optional per-clip audio tracks for review).
3. Specify exact keep intervals (`keep: [[startSec, endSec], ...]`) or auto-tighten pauses (`tightenPauses: true`), then run:
   ```bash
   ./video-studio/scripts/render_all.sh
   ```
   `preprocess_media.py` cleanly splices kept takes with **30 ms audio crossfades**, normalizes every speaker to **`-16 LUFS`**, enforces `30 fps` CFR, verifies `v1 <= 120.0s` and `v2 <= 120.0s`, and renders both masters.
