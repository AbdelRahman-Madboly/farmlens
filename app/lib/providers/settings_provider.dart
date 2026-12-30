import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/fusion_settings.dart';
import '../services/api_service.dart';

class SettingsProvider extends ChangeNotifier {
  String _deviceBaseUrl = '';
  String _apiKey = '';
  bool _loaded = false;
  FusionSettings _fusionSettings = FusionSettings.defaults();

  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.light;
  bool _autoSpeakAlerts = false;
  double _ttsRate = 0.48;
  bool _voiceoverEnabled = true;

  String get deviceBaseUrl => _deviceBaseUrl;
  String get apiKey => _apiKey;
  bool get isLoaded => _loaded;
  FusionSettings get fusionSettings => _fusionSettings;
  bool get isConfigured => _deviceBaseUrl.isNotEmpty;

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get autoSpeakAlerts => _autoSpeakAlerts;
  double get ttsRate => _ttsRate;
  bool get voiceoverEnabled => _voiceoverEnabled;

  /// An API client for the saved node, carrying the saved key.
  ApiService api() => ApiService(_deviceBaseUrl, apiKey: _apiKey);

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _deviceBaseUrl = prefs.getString(FarmLensConstants.prefKeyBaseUrl) ?? '';
    _apiKey = prefs.getString(FarmLensConstants.prefKeyApiKey) ?? '';

    final lang = prefs.getString(FarmLensConstants.prefKeyLocale) ?? 'en';
    _locale = Locale(lang == 'ar' ? 'ar' : 'en');

    final themeStr = prefs.getString(FarmLensConstants.prefKeyThemeMode) ?? 'light';
    _themeMode = themeStr == 'dark' ? ThemeMode.dark : ThemeMode.light;

    _autoSpeakAlerts =
        prefs.getBool(FarmLensConstants.prefKeyAutoSpeakAlerts) ?? false;
    _ttsRate =
        (prefs.getDouble(FarmLensConstants.prefKeyTtsRate) ?? 0.48).clamp(0.35, 0.70);
    _voiceoverEnabled =
        prefs.getBool(FarmLensConstants.prefKeyVoiceoverEnabled) ?? true;

    _loaded = true;
    notifyListeners();
  }

  Future<void> saveDeviceUrl(String url, {String? apiKey}) async {
    _deviceBaseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(FarmLensConstants.prefKeyBaseUrl, url);
    if (apiKey != null) {
      _apiKey = apiKey;
      await prefs.setString(FarmLensConstants.prefKeyApiKey, apiKey);
    }
    notifyListeners();
  }

  Future<void> clearDeviceUrl() async {
    _deviceBaseUrl = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(FarmLensConstants.prefKeyBaseUrl);
    notifyListeners();
  }

  void updateFusionSettings(FusionSettings s) {
    _fusionSettings = s;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode == 'ar' ? 'ar' : 'en';
    if (_locale.languageCode == code) return;
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(FarmLensConstants.prefKeyLocale, code);
  }

  Future<void> toggleLocale() =>
      setLocale(Locale(isArabic ? 'en' : 'ar'));

  Future<void> setThemeMode(ThemeMode mode) async {
    final normalized = mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == normalized) return;
    _themeMode = normalized;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      FarmLensConstants.prefKeyThemeMode,
      normalized == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> toggleThemeMode() =>
      setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);

  Future<void> setAutoSpeakAlerts(bool enabled) async {
    if (_autoSpeakAlerts == enabled) return;
    _autoSpeakAlerts = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(FarmLensConstants.prefKeyAutoSpeakAlerts, enabled);
  }

  Future<void> setTtsRate(double rate) async {
    final clamped = double.parse(rate.clamp(0.35, 0.70).toStringAsFixed(2));
    if (_ttsRate == clamped) return;
    _ttsRate = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(FarmLensConstants.prefKeyTtsRate, clamped);
  }

  Future<void> setVoiceoverEnabled(bool enabled) async {
    if (_voiceoverEnabled == enabled) return;
    _voiceoverEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(FarmLensConstants.prefKeyVoiceoverEnabled, enabled);
  }
}
