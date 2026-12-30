---
trigger: always_on
description: "FarmLens non-negotiable guardrails: preserve the offline Wi-Fi hotspot architecture, Provider + go_router, directional RTL, bundled fonts, Arabic speech normalization, backward-compatible API, mandatory test verification, and push verified work to GitHub."
---

# FarmLens Workspace Guardrails (Always-On Rules)

## 1. Non-Negotiable Architecture

- Preserve the existing Wi-Fi hotspot workflow (`NodeDiscovery`, `MjpegParser`, `farmlens.local`, `node/rpi/setup.sh`, and `usesCleartextTraffic="true"`).
- Keep `provider`, `go_router`, `http`, and `shared_preferences` in `app/`. Do NOT migrate to Riverpod, Bloc, or Dio.
- Keep backward compatibility in all `node/rpi/api.py` and `node/rpi/schema.py` JSON responses; only ADD optional fields. Never rename or remove existing fields.
- Never remove or rename existing widget test keys:
  `about-version`, `find-node`, `camera-frame`, `camera-status`, `splash-message`,
  `scan-empty`, `api-key-field`, `found-*`.
- The app and node must keep working with **no internet at runtime**. Development-time downloads are fine; bundled assets and local services only.

## 2. Offline-First & Bilingual RTL Excellence

- Zero external network calls at runtime (no Google Fonts CDN, no cloud TTS, no remote icons). Bundle `Cairo` and `Plus Jakarta Sans` under `app/assets/fonts/`.
- Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderRadiusDirectional`, and `TextDirection`-aware layouts everywhere, so Arabic (RTL) and English (LTR) mirror cleanly without `RenderFlex overflow`.
- Never use `EdgeInsets.only(left:)`, `right:`, `Positioned(left:)`, or raw `TextAlign.left/right` in user-facing layouts. Use start/end equivalents.
- Every user-visible string, disease label, sensor status, and error message MUST live in `app_en.arb` and `app_ar.arb` once localization lands. Until then, do not hardcode new Arabic/English literals in widgets; put them in one place ready for ARB extraction.
- Test Arabic layouts at 320 px width and at `textScaleFactor` 1.3 and 2.0. Arabic strings are usually longer than English.

## 3. Prototype AI & Arabic Voiceover Quality

- Any vision model must sit behind `InferenceEngine` in `node/rpi/inference.py` with graceful fallback: `tflite` -> `heuristic` (OpenCV HSV/Lab) -> `mock`. Never crash the API because a model or runtime is missing.
- Preserve the RGB/BGR contract:
  - `Camera.capture()` returns an **RGB** `H×W×3` numpy array.
  - `draw_overlay()` returns **BGR** ready for `cv2.imencode`.
  - Never double-convert channels.
- Never pass raw underscores, English abbreviations, `cycle_id`, or raw decimals (`54.2%`) directly to Arabic TTS. Always route through `node/rpi/arabic_speech.py` to produce natural, partially diacritized Arabic speech text.
- Keep display text and speech text separate. The API may ADD a `speech_text` field; it must not replace or rename existing fields.
- Voiceover must gracefully cascade: local Pi Piper WAV (`/api/tts`) -> bundled Arabic audio cues -> `flutter_tts`. No cloud fallback.

## 4. Verification Gate (Mandatory After Every Sprint)

- Never claim a sprint is complete without running and passing:
  - Backend: `cd node/rpi && .venv/bin/python -m pytest`
  - Mobile: `cd app && flutter analyze && flutter test`
  - Firmware (when touched): `cd node/firmware && pio test -e native`
- Never delete or weaken existing tests to make the suite pass. Fix the code, not the test.
- Report the exact command and its real output (counts/warnings) before saying "done".

## 4.1 GitHub Delivery (Push After Every Verified Sprint)

- After the verification gate passes, commit the work and push it to GitHub:
  ```bash
  git add -A
  git commit -m "<type>: <short summary>"
  git push -u origin feat/bilingual-ui-ai-voiceover
  ```
- Pushing verified work is expected, not optional. Do not leave a green sprint sitting unpushed.
- Never push to `main`. Never use `git push --force` / `--force-with-lease`.
- Never run `git reset --hard`, `git checkout -- .`, or delete untracked hardware/CAD files.
- If the push fails (auth, network, diverged history), stop and report the real error instead of forcing anything.

## 5. Current Baseline (keep it green)

- Git branch for this work: `feat/bilingual-ui-ai-voiceover` (never work on `main`).
- Backend baseline: 65 tests pass with Python 3.12 (`node/rpi/.venv`).
- Firmware baseline: 7 native tests pass with PlatformIO.
- App baseline: `flutter analyze` clean + `flutter test` passing on Flutter 3.38.10 / Dart 3.10.9 with JDK 21.
- This machine has limited RAM (~6 GB). `app/android/gradle.properties` must keep `-Xmx2G` (never `-Xmx8G`), one Gradle worker, `org.gradle.parallel=false`, and in-process Kotlin; the kernel OOM-kills Gradle otherwise. Prefer `flutter build apk --debug --target-platform android-arm64` for build smoke tests.
