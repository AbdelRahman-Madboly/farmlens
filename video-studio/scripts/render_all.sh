#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

PYTHON_BIN="../node/rpi/.venv/bin/python"
if [ ! -x "$PYTHON_BIN" ]; then
  PYTHON_BIN="python3"
fi

echo "=== [1/6] Mastering & conforming media ==="
"$PYTHON_BIN" scripts/preprocess_media.py

echo "=== [2/6] Synthesizing 48 kHz SFX & ambient bed ==="
"$PYTHON_BIN" scripts/generate_sfx.py

echo "=== [3/6] Building 1280x720 base video & -15 LUFS audio masters ==="
"$PYTHON_BIN" scripts/build_base_and_mux.py --target=both --stage=base

export NODE_OPTIONS="--max-old-space-size=2560"
SCALE_720P="0.6666666666666666"

echo "=== [4/6] Rendering Video 1 720p ProRes 4444 alpha overlay ==="
npx remotion render src/index.ts Video1Overlay out/v1_overlay.mov \
  --codec=prores \
  --prores-profile=4444 \
  --pixel-format=yuva444p10le \
  --image-format=png \
  --scale="$SCALE_720P" \
  --concurrency=3 \
  --overwrite

echo "=== [5/6] Rendering Video 2 720p ProRes 4444 alpha overlay ==="
npx remotion render src/index.ts Video2Overlay out/v2_overlay.mov \
  --codec=prores \
  --prores-profile=4444 \
  --pixel-format=yuva444p10le \
  --image-format=png \
  --scale="$SCALE_720P" \
  --concurrency=3 \
  --overwrite

echo "=== [6/6] Compositing final 720p ISEF masters & cleaning temp overlays ==="
"$PYTHON_BIN" scripts/build_base_and_mux.py --target=both --stage=mux
rm -f out/v1_overlay.mov out/v2_overlay.mov

echo "=== Done! Outputs: out/v1_master.mp4 & out/v2_master.mp4 ==="
