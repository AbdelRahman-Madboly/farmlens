---
name: arabic-tts-normalizer
description: "Converts FarmLens sensor values, percentages, disease classes, and status text into natural partially-diacritized Arabic speech for offline voiceover. Use when adding or fixing Arabic TTS, /api/tts, Piper WAV generation, flutter_tts, disease-label pronunciation, or number/percent normalization. Don't use for visual UI design or model training."
---

# Offline Arabic Voiceover (FarmLens)

## Core rule: display text is not speech text

- Screen text comes from ARB files and may contain `54.2%`, `FL-001`, `v0.2.0`,
  `Tomato_Late_blight`. That is fine for the eyes, never for the ear.
- Speech text is produced by `node/rpi/arabic_speech.py` (add it if missing) and
  returned as an **optional additive** JSON field, e.g. `speech_text`.
  Never rename or remove existing fields.
- Arabic TTS must never receive: underscores, English class names, raw
  `cycle_id`, units in Latin letters, or ASCII digits/decimals.
- Keep one normalizer used by the API, the Flutter fallback, and tests. Do not
  duplicate the number logic in Dart unless the API is unreachable.

## Normalization rules

| Input | Speak as |
|---|---|
| `54.2%` | `أربعةٌ وخمسونَ فاصلة اثنان بالمائة` |
| `0.5` | `صفر فاصلة خمسة` |
| `100%` | `مائة بالمائة` |
| `20-30%` | `من عشرين إلى ثلاثين بالمائة` |
| `-3` | `سالب ثلاثة` |
| `32°C` | `اثنان وثلاثون درجة مئوية` |
| `12 cm` | `اثنا عشر سنتيمتراً` |
| `FL-001` | `العقدة اف إل واحد` (or omit in speech) |
| `Tomato_Late_blight` | `اللفحة المتأخرة في الطماطم` |
| `Tomato_healthy` | `الطماطم سليمة` |
| `none` | `لا يوجد اكتشاف` |
| `mock` / `tflite` | omit from speech, or `وضع تجريبي` / `نموذج ذكاء اصطناعي` |

Unknown disease labels: use a safe Arabic generic (`مرض نباتي`) and log the raw
value at DEBUG. Never echo English into the sentence.

## Number-to-Arabic rules (0-999)

- `0` صفر, `1` واحد, `2` اثنان, `3-10` take the plain form.
- `11-19` use the teen forms: أحد عشر, اثنا عشر, ثلاثة عشر ... تسعة عشر.
- Tens: عشرون, ثلاثون, أربعون, خمسون, ستون, سبعون, ثمانون, تسعون.
- Hundreds: مائة, مائتان, ثلاثمائة ... تسعمائة.
- Join units and tens with `و`: `54` -> `أربعة وخمسون`, `125` -> `مائة وخمسة وعشرون`.
- Decimal part is read digit by digit after `فاصلة`:
  `54.25` -> `أربعة وخمسون فاصلة اثنان خمسة`.
- Round percentages to at most one decimal for speech; do not read long floats.
- Add light diacritics only to ambiguous words (e.g. `أربعةٌ وخمسونَ`,
  `فاصلة`, `بالمائة`). Full tashkeel makes Piper sound unnatural.

A reference implementation ships with this skill:
`scripts/normalize_ar.py` (pure stdlib, CLI + `normalize_text()`).
Use it as a black box: `python scripts/normalize_ar.py "54.2%"` and reuse its
functions instead of rewriting them.

## Sentence templates

Build short, calm sentences; one idea per sentence:

```
رطوبة التربة {moisture} بالمائة.
مستوى الماء {water} بالمائة.
حالة الورقة: {disease}.
الخطورة الكلية {combined} من مائة.
تحذير: البيانات تظهر إجهاداً مائياً.
```

Rules:
- Prefer `من مائة` for a 0-100 score; use `بالمائة` for a true percentage.
- Read alerts only when `alert == true`; do not speak every sensor on every cycle.
- Use pauses (`.`) instead of long commas; Piper handles short sentences better.
- Avoid tashkeel on numbers; keep it on fixed phrases only.

## Offline cascade (must degrade gracefully)

```
1. Pi local: POST /api/tts  -> Piper WAV (ar_JO-kareem-medium.onnx)
2. App bundled cue: assets/audio/*.wav (pre-generated for common alerts)
3. Device: flutter_tts with locale ar-SA
```

- No cloud TTS, no network call at runtime.
- `/api/tts` accepts JSON `{ "text": "..." }`, returns `audio/wav`. If Piper or
  the voice model is missing, return `503` with a JSON error code — the app then
  falls back to bundled audio or `flutter_tts`. Never crash the node.
- Cache generated WAVs by `sha256(voice + text)` in a local cache directory
  (e.g. `logs/tts_cache/`) so repeated alerts are instant and offline.
- Piper invocation: feed UTF-8 text on stdin, read WAV from
  `--output_file`, use the sample rate from the `.onnx.json` file
  (ar_JO-kareem-medium is 22.05 kHz). Do not resample blindly.
- Keep `piper-tts` optional: import/exec errors must fall back, not break the API.

## Flutter side

- Use `flutter_tts` for the last-resort offline voice:
  `await tts.setLanguage('ar-SA')`, `await tts.awaitSpeakCompletion(true)`,
  `await tts.setSpeechRate(0.45)`, `await tts.stop()` on dispose.
- Play bundled WAVs with `audioplayers`; stop TTS before playing a WAV to avoid
  overlap.
- Persist the user's voice toggle in `SettingsProvider`; never autoplay on app
  start without consent.
- If `speech_text` is absent (older node), fall back to the localized display
  string, then to a generic cue. Never speak raw API values.

## Tests before claiming done

```bash
cd node/rpi
.venv/bin/python -m pytest
```

Include table-driven tests for: integers, teens, tens, hundreds, decimals,
percentages, ranges, negatives, units, known disease labels, and unknown labels.
Assert the output contains **no ASCII digits**, **no `%`**, **no `_`**, and no
English letters. Add one test that `/api/tts` returns 503 (not 500) when Piper
is unavailable.
