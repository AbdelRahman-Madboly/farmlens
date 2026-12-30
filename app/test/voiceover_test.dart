import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:farmlens/models/live_data.dart';
import 'package:farmlens/providers/live_provider.dart';
import 'package:farmlens/providers/settings_provider.dart';
import 'package:farmlens/providers/voiceover_provider.dart';
import 'package:farmlens/services/api_service.dart';
import 'package:farmlens/services/voiceover_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models_test.dart' show nodeCycleJson;

class FakeAudioAdapter implements AudioPlaybackAdapter {
  final _completeController = StreamController<void>.broadcast();
  final List<Uint8List> playedBytes = [];
  final List<String> playedAssets = [];
  int stopCalls = 0;

  @override
  Stream<void> get onComplete => _completeController.stream;

  @override
  Future<void> playBytes(Uint8List bytes) async {
    playedBytes.add(bytes);
  }

  @override
  Future<void> playAsset(String assetPath) async {
    playedAssets.add(assetPath);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  void complete() => _completeController.add(null);

  @override
  Future<void> dispose() async {
    await _completeController.close();
  }
}

class FakeTtsAdapter implements DeviceTtsAdapter {
  FakeTtsAdapter({this.shouldSucceed = true});

  bool shouldSucceed;
  final List<String> spokenTexts = [];
  final List<String> spokenLangs = [];
  final List<double> spokenRates = [];
  int stopCalls = 0;

  @override
  Future<bool> speak(
    String text, {
    required String lang,
    required double rate,
  }) async {
    if (!shouldSucceed) return false;
    spokenTexts.add(text);
    spokenLangs.add(lang);
    spokenRates.add(rate);
    return true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('VoiceoverService 3-layer offline cascade', () {
    test('uses Layer 1 Pi Piper WAV when POST /api/tts returns 200', () async {
      final audio = FakeAudioAdapter();
      final tts = FakeTtsAdapter();
      final service = VoiceoverService(audioAdapter: audio, ttsAdapter: tts);

      final wav = Uint8List(64)..setAll(0, [0x52, 0x49, 0x46, 0x46]);
      final client = MockClient((_) async => http.Response.bytes(wav, 200));
      final api = ApiService('http://node.test:8000', client: client);

      final source = await service.speak(
        text: 'رطوبة التربة أربعون بالمائة',
        lang: 'ar',
        api: api,
        cueAsset: 'audio/ar/healthy.wav',
      );

      expect(source, VoiceoverSource.piPiper);
      expect(audio.playedBytes, hasLength(1));
      expect(tts.spokenTexts, isEmpty);
      await service.dispose();
    });

    test('falls back to Layer 3 device TTS when Pi returns 501', () async {
      final audio = FakeAudioAdapter();
      final tts = FakeTtsAdapter(shouldSucceed: true);
      final service = VoiceoverService(audioAdapter: audio, ttsAdapter: tts);

      final client = MockClient((_) async => http.Response('not installed', 501));
      final api = ApiService('http://node.test:8000', client: client);

      final source = await service.speak(
        text: 'تَنْبِيه. إِجْهَاد مَائِيّ.',
        lang: 'ar',
        api: api,
        rate: 0.48,
      );

      expect(source, VoiceoverSource.deviceTts);
      expect(tts.spokenTexts, ['تَنْبِيه. إِجْهَاد مَائِيّ.']);
      expect(tts.spokenLangs, ['ar']);
      expect(tts.spokenRates, [0.48]);
      await service.dispose();
    });

    test('falls back to Layer 2 bundled audio cue when device TTS fails', () async {
      final audio = FakeAudioAdapter();
      final tts = FakeTtsAdapter(shouldSucceed: false);
      final service = VoiceoverService(audioAdapter: audio, ttsAdapter: tts);

      final source = await service.speak(
        text: 'تنبيه إجهاد مائي',
        lang: 'ar',
        cueAsset: VoiceoverService.cueAssetForDiagnosis('WATER_STRESS'),
      );

      expect(source, VoiceoverSource.bundledCue);
      expect(audio.playedAssets, ['audio/ar/water_stress.wav']);
      await service.dispose();
    });
  });

  group('VoiceoverProvider', () {
    test('auto-speaks new alerts once when enabled, and respects speed cycling', () async {
      final audio = FakeAudioAdapter();
      final tts = FakeTtsAdapter();
      final service = VoiceoverService(audioAdapter: audio, ttsAdapter: tts);
      final vp = VoiceoverProvider(service: service);
      final settings = SettingsProvider();
      await settings.loadFromPrefs();
      await settings.setLocale(const Locale('ar'));
      await settings.setAutoSpeakAlerts(true);

      final alertData = LiveData.fromJson({
        ...nodeCycleJson(cycleId: 'FL-001-a1', alert: true),
        'diagnosis_code': 'COMBINED_STRESS',
        'speech_text_ar': 'تَنْبِيه. رُطُوبَة التُّرْبَة عشرون بِالمِائَة.',
      });

      await vp.handleLiveUpdate(alertData, settings: settings);
      await vp.handleLiveUpdate(alertData, settings: settings); // deduped
      expect(tts.spokenTexts, hasLength(1));

      expect(settings.ttsRate, 0.48);
      await vp.cycleSpeed(settings);
      expect(settings.ttsRate, 0.60);
      await vp.cycleSpeed(settings);
      expect(settings.ttsRate, 0.42);
      await vp.cycleSpeed(settings);
      expect(settings.ttsRate, 0.48);

      vp.dispose();
    });
  });

  group('LiveProvider scanNow', () {
    test('scanNow updates latest and raises alert immediately', () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/api/scan');
        return http.Response(
          jsonEncode(nodeCycleJson(cycleId: 'FL-001-now', alert: true)),
          200,
        );
      });
      final api = ApiService('http://node.test:8000', client: client);
      final live = LiveProvider();

      final result = await live.scanNow(api);
      expect(result, isNotNull);
      expect(live.latest.cycleId, 'FL-001-now');
      expect(live.unreadAlertCount, 1);
      live.dispose();
    });
  });
}
