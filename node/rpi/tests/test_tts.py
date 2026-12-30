import io
import wave

from fastapi.testclient import TestClient

import api
import tts


def _minimal_wav() -> bytes:
    buf = io.BytesIO()
    with wave.open(buf, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(22050)
        wf.writeframes(b"\x00\x00" * 400)
    return buf.getvalue()


def test_tts_returns_501_when_piper_unavailable(monkeypatch, tmp_path):
    monkeypatch.setattr(tts, "resolve_piper_binary", lambda: None)
    monkeypatch.setattr(tts, "PIPER_MODEL_AR", str(tmp_path / "missing.onnx"))
    client = TestClient(api.app)
    r = client.post("/api/tts", json={"text": "رطوبة التربة طبيعية", "lang": "ar"})
    assert r.status_code == 501
    assert r.json()["code"] == "piper_unavailable"


def test_tts_synthesizes_and_caches_wav_with_fake_piper(monkeypatch, tmp_path):
    model = tmp_path / "ar_JO-kareem-medium.onnx"
    model.write_bytes(b"fake-onnx")
    monkeypatch.setattr(tts, "PIPER_MODEL_AR", str(model))
    monkeypatch.setattr(tts, "resolve_piper_binary", lambda: "/usr/local/bin/piper")

    calls = []
    wav_bytes = _minimal_wav()

    def fake_run(cmd, input, stdout, stderr, check, timeout):
        calls.append(input.decode("utf-8"))
        out_idx = cmd.index("--output_file") + 1
        with open(cmd[out_idx], "wb") as f:
            f.write(wav_bytes)
        return None

    monkeypatch.setattr(tts.subprocess, "run", fake_run)

    client = TestClient(api.app)
    r1 = client.post("/api/tts", json={"text": "رطوبة التربة 54.2%", "lang": "ar"})
    assert r1.status_code == 200
    assert r1.headers["content-type"] == "audio/wav"
    assert r1.headers["x-tts-cache"] == "miss"
    assert r1.content[:4] == b"RIFF"
    assert len(calls) == 1
    assert "54.2" not in calls[0] and "%" not in calls[0]
    assert "أربعة وخمسون" in calls[0]

    # Second identical request must be served from SHA-256 disk cache
    r2 = client.post("/api/tts", json={"text": "رطوبة التربة 54.2%", "lang": "ar"})
    assert r2.status_code == 200
    assert r2.headers["x-tts-cache"] == "hit"
    assert r2.content == r1.content
    assert len(calls) == 1


def test_tts_validation_and_api_key(monkeypatch, tmp_path):
    monkeypatch.setattr(tts, "resolve_piper_binary", lambda: None)
    monkeypatch.setattr(tts, "PIPER_MODEL_AR", str(tmp_path / "missing.onnx"))
    client = TestClient(api.app)
    assert client.post("/api/tts", json={"text": ""}).status_code == 422
    # Pure Latin text normalizes to empty string for Arabic TTS -> 400
    assert client.post("/api/tts", json={"text": "abc", "lang": "ar"}).status_code == 400

    api.set_api_key("tts-key")
    assert client.post("/api/tts", json={"text": "مرحبا"}).status_code == 401
    assert client.post("/api/tts", json={"text": "مرحبا"}, headers={"X-API-Key": "tts-key"}).status_code == 501
