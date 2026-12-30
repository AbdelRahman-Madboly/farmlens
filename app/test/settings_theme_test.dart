import 'package:farmlens/l10n/app_localizations.dart';
import 'package:farmlens/l10n/disease_l10n.dart';
import 'package:farmlens/providers/settings_provider.dart';
import 'package:farmlens/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('SettingsProvider defaults to English light mode and persists updates', () async {
    final s = SettingsProvider();
    await s.loadFromPrefs();
    expect(s.locale.languageCode, 'en');
    expect(s.themeMode, ThemeMode.light);
    expect(s.autoSpeakAlerts, isFalse);
    expect(s.ttsRate, 0.48);

    await s.setLocale(const Locale('ar'));
    await s.setThemeMode(ThemeMode.dark);
    await s.setAutoSpeakAlerts(true);
    await s.setTtsRate(0.55);

    final s2 = SettingsProvider();
    await s2.loadFromPrefs();
    expect(s2.locale.languageCode, 'ar');
    expect(s2.isArabic, isTrue);
    expect(s2.themeMode, ThemeMode.dark);
    expect(s2.isDarkMode, isTrue);
    expect(s2.autoSpeakAlerts, isTrue);
    expect(s2.ttsRate, 0.55);
  });

  test('buildFarmLensTheme selects Cairo for Arabic and PlusJakartaSans for English', () {
    final enLight = buildFarmLensTheme(
      locale: const Locale('en'),
      brightness: Brightness.light,
    );
    final arDark = buildFarmLensTheme(
      locale: const Locale('ar'),
      brightness: Brightness.dark,
    );

    expect(enLight.textTheme.bodyMedium?.fontFamily, 'PlusJakartaSans');
    expect(enLight.extension<FarmLensPalette>()?.isDark, isFalse);
    expect(arDark.textTheme.bodyMedium?.fontFamily, 'Cairo');
    expect(arDark.extension<FarmLensPalette>()?.isDark, isTrue);
    expect(arDark.scaffoldBackgroundColor, const Color(0xFF091511));
  });

  test('disease_l10n localizes all classes in English and Arabic', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));

    expect(localizeDetectionClass(en, 'Tomato_Late_blight'), 'Tomato: Late Blight');
    expect(localizeDetectionClass(ar, 'Tomato_Late_blight'), contains('اللفحة'));
    expect(localizeDetectionClass(en, 'Leaf_chlorosis'), 'Leaf: Chlorosis (Yellowing)');
    expect(localizeDetectionClass(ar, 'Leaf_chlorosis'), contains('اصفرار'));
    expect(localizeAiMode(ar, 'heuristic'), 'تحليل OpenCV');
    expect(localizeDiagnosisCode(en, 'WATER_STRESS'), 'Soil Water Stress');
  });
}
