class FarmLensConstants {
  FarmLensConstants._();

  /// Port the node's FastAPI server listens on (node/rpi, API_PORT).
  static const String defaultDevicePort = '8000';

  /// mDNS name the Pi setup script gives the node (node/rpi/setup.sh).
  static const String defaultHostname = 'farmlens.local';
  static const String nodeId = 'FL-001';
  static const int pollIntervalSeconds = 5;
  static const int apiTimeoutSeconds = 8;

  /// Offline is declared after this many failed polls in a row.
  static const int offlineAfterFailures = 3;

  /// Maximum alerts kept in memory.
  static const int maxAlerts = 200;

  static const String prefKeyBaseUrl = 'device_base_url';
  static const String prefKeyRecentUrls = 'recent_urls';
  static const String prefKeyApiKey = 'device_api_key';

  // Bilingual UI, theme, and voiceover preferences
  static const String prefKeyLocale = 'app_locale';
  static const String prefKeyThemeMode = 'app_theme_mode';
  static const String prefKeyAutoSpeakAlerts = 'voiceover_auto_speak';
  static const String prefKeyTtsRate = 'voiceover_tts_rate';
  static const String prefKeyVoiceoverEnabled = 'voiceover_enabled';
}
