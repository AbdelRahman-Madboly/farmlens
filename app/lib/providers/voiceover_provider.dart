import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/live_data.dart';
import '../providers/live_provider.dart';
import '../providers/settings_provider.dart';
import '../services/api_service.dart';
import '../services/voiceover_service.dart';

class VoiceoverProvider extends ChangeNotifier {
  VoiceoverProvider({VoiceoverService? service})
      : _service = service ?? VoiceoverService() {
    _completeSub = _service.onAudioComplete.listen((_) {
      if (_isSpeaking) {
        _isSpeaking = false;
        _activeCycleId = null;
        notifyListeners();
      }
    });
  }

  final VoiceoverService _service;
  StreamSubscription<void>? _completeSub;

  bool _isSpeaking = false;
  bool _isLoading = false;
  String? _activeCycleId;
  VoiceoverSource _activeSource = VoiceoverSource.none;
  String _currentText = '';
  String _lastAutoSpokenCycleId = '';

  bool get isSpeaking => _isSpeaking;
  bool get isLoading => _isLoading;
  String? get activeCycleId => _activeCycleId;
  VoiceoverSource get activeSource => _activeSource;
  String get currentText => _currentText;

  bool isSpeakingCycle(String cycleId) =>
      _isSpeaking && _activeCycleId == cycleId;

  Future<void> speakText({
    required String text,
    required String lang,
    ApiService? api,
    String? cycleId,
    String? cueAsset,
    double rate = 0.48,
    bool toggleIfSame = true,
  }) async {
    if (toggleIfSame &&
        _isSpeaking &&
        cycleId != null &&
        _activeCycleId == cycleId) {
      await stop();
      return;
    }

    _isLoading = true;
    _activeCycleId = cycleId;
    _currentText = text;
    notifyListeners();

    final source = await _service.speak(
      text: text,
      lang: lang,
      api: api,
      cueAsset: cueAsset,
      rate: rate,
    );

    _isLoading = false;
    _activeSource = source;
    if (source == VoiceoverSource.piPiper ||
        source == VoiceoverSource.bundledCue) {
      _isSpeaking = true;
      notifyListeners();
    } else if (source == VoiceoverSource.deviceTts) {
      // FlutterTtsAdapter awaits completion when awaitSpeakCompletion(true) is set.
      _isSpeaking = false;
      _activeCycleId = null;
      notifyListeners();
    } else {
      _isSpeaking = false;
      _activeCycleId = null;
      notifyListeners();
    }
  }

  Future<void> playCue(String cueName) async {
    _isLoading = true;
    notifyListeners();
    final source = await _service.playBundledCue(cueName);
    _isLoading = false;
    _activeSource = source;
    _isSpeaking = source == VoiceoverSource.bundledCue;
    notifyListeners();
  }

  Future<void> stop() async {
    await _service.stop();
    _isLoading = false;
    _isSpeaking = false;
    _activeCycleId = null;
    notifyListeners();
  }

  /// Auto-speaks newly arriving alerts when enabled in SettingsProvider.
  Future<void> handleLiveUpdate(
    LiveData data, {
    required SettingsProvider settings,
  }) async {
    if (!settings.voiceoverEnabled || !settings.autoSpeakAlerts) return;
    if (!isNewAlert(data, _lastAutoSpokenCycleId)) return;
    _lastAutoSpokenCycleId = data.cycleId;
    final lang = settings.locale.languageCode;
    final text = data.speechTextForLocale(lang);
    if (text.trim().isEmpty) return;
    await speakText(
      text: text,
      lang: lang,
      api: settings.api(),
      cycleId: data.cycleId,
      cueAsset: VoiceoverService.cueAssetForDiagnosis(
        data.diagnosisCode,
        alert: data.alert,
      ),
      rate: settings.ttsRate,
      toggleIfSame: false,
    );
  }

  Future<void> cycleSpeed(SettingsProvider settings) async {
    final current = settings.ttsRate;
    final next = current < 0.45
        ? 0.48
        : current < 0.56
            ? 0.60
            : 0.42;
    await settings.setTtsRate(next);
  }

  @override
  void dispose() {
    _completeSub?.cancel();
    _service.dispose();
    super.dispose();
  }
}
