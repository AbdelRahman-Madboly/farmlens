import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'api_service.dart';

enum VoiceoverSource {
  none,
  piPiper,
  bundledCue,
  deviceTts,
}

abstract class AudioPlaybackAdapter {
  Stream<void> get onComplete;
  Future<void> playBytes(Uint8List bytes);
  Future<void> playAsset(String assetPath);
  Future<void> stop();
  Future<void> dispose();
}

abstract class DeviceTtsAdapter {
  Future<bool> speak(String text, {required String lang, required double rate});
  Future<void> stop();
  Future<void> dispose();
}

class AudioplayersAdapter implements AudioPlaybackAdapter {
  AudioplayersAdapter([AudioPlayer? player]) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Future<void> playBytes(Uint8List bytes) => _player.play(BytesSource(bytes));

  @override
  Future<void> playAsset(String assetPath) =>
      _player.play(AssetSource(assetPath));

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

class FlutterTtsAdapter implements DeviceTtsAdapter {
  FlutterTtsAdapter([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  @override
  Future<bool> speak(
    String text, {
    required String lang,
    required double rate,
  }) async {
    try {
      if (!_configured) {
        await _tts.awaitSpeakCompletion(true);
        _configured = true;
      }
      if (lang.toLowerCase().startsWith('ar')) {
        final eg = await _tts.isLanguageAvailable('ar-EG');
        await _tts.setLanguage(eg == true ? 'ar-EG' : 'ar-SA');
      } else {
        await _tts.setLanguage('en-US');
      }
      await _tts.setSpeechRate(rate.clamp(0.35, 0.70));
      await _tts.setPitch(1.0);
      final res = await _tts.speak(text);
      return res == 1 || res == true || res == null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() => stop();
}

/// 3-layer offline voiceover stack:
///   1. Local Pi Piper TTS (`POST /api/tts` -> `audio/wav`)
///   2. Pre-bundled offline Arabic audio cues (`assets/audio/ar/*.wav`)
///   3. Device `flutter_tts` (`ar-EG` / `ar-SA` or `en-US`)
class VoiceoverService {
  VoiceoverService({
    AudioPlaybackAdapter? audioAdapter,
    DeviceTtsAdapter? ttsAdapter,
  })  : _audio = audioAdapter ?? AudioplayersAdapter(),
        _tts = ttsAdapter ?? FlutterTtsAdapter();

  final AudioPlaybackAdapter _audio;
  final DeviceTtsAdapter _tts;

  Stream<void> get onAudioComplete => _audio.onComplete;

  static String cueAssetForDiagnosis(
    String? diagnosisCode, {
    bool alert = false,
  }) {
    switch ((diagnosisCode ?? '').trim().toUpperCase()) {
      case 'WATER_STRESS':
      case 'RESERVOIR_LOW':
        return 'audio/ar/water_stress.wav';
      case 'COMBINED_STRESS':
      case 'BIOTIC_CONCERN':
      case 'MONITOR_ALERT':
        return 'audio/ar/alert.wav';
      default:
        return alert ? 'audio/ar/alert.wav' : 'audio/ar/healthy.wav';
    }
  }

  /// Speaks [text] through Layer 1 (Pi Piper) -> Layer 3 (device TTS) -> Layer 2 (bundled cue).
  Future<VoiceoverSource> speak({
    required String text,
    required String lang,
    ApiService? api,
    String? cueAsset,
    double rate = 0.48,
  }) async {
    await stop();
    final trimmed = text.trim();

    if (trimmed.isNotEmpty && api != null && api.baseUrl.isNotEmpty) {
      final wav = await api.fetchTtsAudio(trimmed, lang: lang);
      if (wav != null && wav.length > 44) {
        try {
          await _audio.playBytes(wav);
          return VoiceoverSource.piPiper;
        } catch (_) {
          // Fall through to device TTS / bundled cue.
        }
      }
    }

    if (trimmed.isNotEmpty) {
      final spoken = await _tts.speak(trimmed, lang: lang, rate: rate);
      if (spoken) return VoiceoverSource.deviceTts;
    }

    if (cueAsset != null && cueAsset.isNotEmpty) {
      try {
        await _audio.playAsset(cueAsset);
        return VoiceoverSource.bundledCue;
      } catch (_) {}
    }

    return VoiceoverSource.none;
  }

  /// Plays a bundled status cue (e.g. 'connected', 'scan_complete', 'alert', 'healthy').
  Future<VoiceoverSource> playBundledCue(String cueName) async {
    await stop();
    try {
      await _audio.playAsset('audio/ar/$cueName.wav');
      return VoiceoverSource.bundledCue;
    } catch (_) {
      return VoiceoverSource.none;
    }
  }

  Future<void> stop() async {
    await _tts.stop();
    try {
      await _audio.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stop();
    await _tts.dispose();
    try {
      await _audio.dispose();
    } catch (_) {}
  }
}
