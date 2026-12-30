"""
FarmLens Offline Arabic/English TTS (Piper)
==========================================
Synthesizes WAV audio locally via Piper TTS (e.g. ar_JO-kareem-medium.onnx)
with SHA-256 disk caching in TTS_CACHE_DIR.

If Piper or the requested voice ONNX model is not installed, raises
PiperUnavailableError so the API returns HTTP 501 cleanly and the Flutter app
switches immediately to its local offline TTS fallback.
"""
from __future__ import annotations

import hashlib
import logging
import os
import shutil
import subprocess
import tempfile

from config import PIPER_BIN, PIPER_MODEL_AR, PIPER_MODEL_EN, TTS_CACHE_DIR
import arabic_speech

log = logging.getLogger("farmlens.tts")


class PiperUnavailableError(RuntimeError):
    """Raised when Piper binary or voice model ONNX is missing."""


def resolve_piper_binary() -> str | None:
    """Return path to the piper executable, or None if unavailable."""
    if os.path.isfile(PIPER_BIN) and os.access(PIPER_BIN, os.X_OK):
        return PIPER_BIN
    return shutil.which(PIPER_BIN)


def resolve_voice_model(lang: str) -> str:
    """Select the ONNX voice model path for `lang`."""
    norm = (lang or "ar").strip().lower()
    if norm.startswith("en") and os.path.isfile(PIPER_MODEL_EN):
        return PIPER_MODEL_EN
    return PIPER_MODEL_AR


def is_piper_available(lang: str = "ar") -> bool:
    return bool(resolve_piper_binary() and os.path.isfile(resolve_voice_model(lang)))


def _cache_key(voice_model: str, lang: str, text: str) -> str:
    payload = f"{os.path.basename(voice_model)}:{lang}:{text}".encode("utf-8")
    return hashlib.sha256(payload).hexdigest()


def _prepare_tts_text(text: str, lang: str) -> str:
    norm_lang = (lang or "ar").strip().lower()
    if norm_lang.startswith("ar"):
        return arabic_speech.normalize_text(text, preserve_periods=True)
    return " ".join(text.strip().split())


def synthesize_wav(
    text: str,
    lang: str = "ar",
    cache_dir: str | None = None,
) -> tuple[bytes, bool]:
    """
    Synthesize `text` into WAV bytes using Piper TTS with SHA-256 disk caching.
    Returns `(wav_bytes, cache_hit)`.
    Raises `ValueError` if text is empty after normalization, or
    `PiperUnavailableError` if Piper / voice model is missing.
    """
    clean_text = _prepare_tts_text(text, lang)
    if not clean_text:
        raise ValueError("Text is empty after speech normalization")

    voice_model = resolve_voice_model(lang)
    piper_bin = resolve_piper_binary()
    if not piper_bin or not os.path.isfile(voice_model):
        raise PiperUnavailableError(
            "Piper TTS binary or voice model is not installed on this node"
        )

    target_cache_dir = cache_dir or TTS_CACHE_DIR
    os.makedirs(target_cache_dir, exist_ok=True)
    key = _cache_key(voice_model, lang.lower(), clean_text)
    cache_path = os.path.join(target_cache_dir, f"{key}.wav")

    if os.path.isfile(cache_path) and os.path.getsize(cache_path) > 44:
        with open(cache_path, "rb") as f:
            return f.read(), True

    fd, tmp_wav = tempfile.mkstemp(prefix=".tts_", suffix=".wav", dir=target_cache_dir)
    os.close(fd)
    try:
        subprocess.run(
            [piper_bin, "--model", voice_model, "--output_file", tmp_wav],
            input=clean_text.encode("utf-8"),
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=True,
            timeout=20,
        )
        if not os.path.isfile(tmp_wav) or os.path.getsize(tmp_wav) <= 44:
            raise PiperUnavailableError("Piper produced an empty WAV output")
        with open(tmp_wav, "rb") as f:
            wav_bytes = f.read()
        os.replace(tmp_wav, cache_path)
        return wav_bytes, False
    except subprocess.SubprocessError as e:
        if os.path.exists(tmp_wav):
            os.unlink(tmp_wav)
        raise PiperUnavailableError(f"Piper execution failed: {e}") from e
    except Exception:
        if os.path.exists(tmp_wav):
            os.unlink(tmp_wav)
        raise
