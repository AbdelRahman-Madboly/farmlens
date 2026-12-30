import 'package:farmlens/l10n/app_localizations.dart';
import 'package:farmlens/models/cycle_log.dart';
import 'package:farmlens/models/live_data.dart';
import 'package:farmlens/providers/connection_provider.dart';
import 'package:farmlens/providers/live_provider.dart';
import 'package:farmlens/providers/log_provider.dart';
import 'package:farmlens/providers/settings_provider.dart';
import 'package:farmlens/providers/voiceover_provider.dart';
import 'package:farmlens/screens/alerts_screen.dart';
import 'package:farmlens/screens/camera_screen.dart';
import 'package:farmlens/screens/connection_screen.dart';
import 'package:farmlens/screens/dashboard_screen.dart';
import 'package:farmlens/screens/log_detail_screen.dart';
import 'package:farmlens/screens/log_screen.dart';
import 'package:farmlens/screens/main_shell.dart';
import 'package:farmlens/screens/settings_screen.dart';
import 'package:farmlens/services/voiceover_service.dart';
import 'package:farmlens/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models_test.dart' show nodeCycleJson;
import 'voiceover_test.dart' show FakeAudioAdapter, FakeTtsAdapter;

Future<void> _pumpAtViewport(
  WidgetTester tester,
  Widget child, {
  required Locale locale,
  required ThemeMode themeMode,
  required double textScale,
  LiveProvider? liveProvider,
  LogProvider? logProvider,
}) async {
  tester.view.physicalSize = const Size(320, 680);
  tester.view.devicePixelRatio = 1.0;

  final settings = SettingsProvider();
  await settings.setLocale(locale);
  await settings.setThemeMode(themeMode);

  final voiceover = VoiceoverProvider(
    service: VoiceoverService(
      audioAdapter: FakeAudioAdapter(),
      ttsAdapter: FakeTtsAdapter(),
    ),
  );

  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => child),
  ]);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ConnectionProvider()),
        ChangeNotifierProvider(create: (_) => liveProvider ?? LiveProvider()),
        ChangeNotifierProvider(create: (_) => logProvider ?? LogProvider()),
        ChangeNotifierProvider.value(value: voiceover),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(320, 680),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildFarmLensTheme(
            locale: locale,
            brightness: Brightness.light,
          ),
          darkTheme: buildFarmLensTheme(
            locale: locale,
            brightness: Brightness.dark,
          ),
          themeMode: themeMode,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

LiveProvider _seededLive() {
  return LiveProvider()
    ..handleLiveData(LiveData.fromJson({
      ...nodeCycleJson(cycleId: 'FL-001-rtl', alert: true),
      'detection_class': 'Tomato_YellowLeaf_Curl_Virus',
      'ai_mode': 'heuristic',
      'diagnosis_code': 'COMBINED_STRESS',
      'guidance_ar':
          'تَنْبِيه مُزْدَوَج: رُصِدَتْ أَعْرَاضُ فِيرُوسِ تَجَعُّدِ وَاصْفِرَارِ الأَوْرَاقِ مَعَ إِجْهَادٍ فِي الرَّيّ.',
      'guidance_en': 'Combined alert detected on foliage and soil moisture.',
      'speech_text_ar': 'تَنْبِيه. رُطُوبَة التُّرْبَة عشرون بِالمِائَة.',
      'top_predictions': [
        {'class': 'Tomato_YellowLeaf_Curl_Virus', 'prob': 0.72},
        {'class': 'Leaf_chlorosis', 'prob': 0.18},
      ],
    }));
}

LogProvider _seededLogs() {
  return LogProvider()
    ..addCycle(CycleLog.fromJson({
      ...nodeCycleJson(cycleId: 'FL-001-rtl', alert: true),
      'detection_class': 'Tomato_YellowLeaf_Curl_Virus',
      'top_predictions': [
        {'class': 'Tomato_YellowLeaf_Curl_Virus', 'prob': 0.72},
        {'class': 'Leaf_chlorosis', 'prob': 0.18},
      ],
    }));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final configs = [
    (locale: const Locale('ar'), theme: ThemeMode.dark, scale: 1.3),
    (locale: const Locale('ar'), theme: ThemeMode.light, scale: 2.0),
    (locale: const Locale('en'), theme: ThemeMode.dark, scale: 2.0),
  ];

  for (final cfg in configs) {
    final tag =
        '${cfg.locale.languageCode}_${cfg.theme.name}_x${cfg.scale}';

    testWidgets('No RenderFlex overflow at 320px ($tag) across screens',
        (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final screens = <(String, Widget)>[
        ('ConnectionScreen', const ConnectionScreen()),
        ('MainShell', const MainShell()),
        ('DashboardScreen', const DashboardScreen()),
        ('CameraScreen', const CameraScreen(active: false)),
        ('AlertsScreen', const AlertsScreen()),
        ('LogScreen', const LogScreen()),
        ('LogDetailScreen', const LogDetailScreen(cycleId: 'FL-001-rtl')),
        ('SettingsScreen', const SettingsScreen()),
      ];

      for (final (name, screen) in screens) {
        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpAtViewport(
          tester,
          screen,
          locale: cfg.locale,
          themeMode: cfg.theme,
          textScale: cfg.scale,
          liveProvider: _seededLive(),
          logProvider: _seededLogs(),
        );
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).first)),
          cfg.locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          reason: 'Directionality mismatch on $name',
        );
      }
    });
  }
}
