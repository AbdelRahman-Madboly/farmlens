---
name: flutter-production-rtl
description: "Builds and reviews FarmLens Flutter screens so Arabic RTL and English LTR both render cleanly with no RenderFlex overflow, while preserving Provider, go_router, http, bundled fonts, and existing widget test keys. Use when editing app/lib screens, theme, navigation, localization (ARB), Cairo/Plus Jakarta Sans fonts, or responsive layouts. Don't use for backend FastAPI work or ESP32 firmware."
---

# Flutter Production & RTL Craft (FarmLens)

## Non-negotiables for this repo

| Area | Required | Forbidden |
|---|---|---|
| State | `provider` (`ChangeNotifierProvider`, `context.watch/read`) | Riverpod, Bloc, MobX, GetX |
| Navigation | `go_router` (`app/lib/router.dart`) | Navigator 1.0 rewrites, auto_route |
| HTTP | `http` via `app/lib/services/api_service.dart` | Dio, Chopper |
| Storage | `shared_preferences` | Hive/Isar migrations |
| Fonts | Bundled `assets/fonts/` | `google_fonts`, CDN |
| Layout | Directional APIs | `left:`, `right:`, `EdgeInsets.only(left:)` |

Do not change pubspec dependencies unless the task explicitly requires it.
Never remove widget keys: `about-version`, `find-node`, `camera-frame`,
`camera-status`, `splash-message`, `scan-empty`, `api-key-field`, `found-*`.

## RTL checklist (apply before writing widgets)

1. Use `EdgeInsetsDirectional.only(start:, end:)`, `AlignmentDirectional`,
   `BorderRadiusDirectional`, `BorderDirectional`, `PositionedDirectional`.
2. Use `textAlign: TextAlign.start/end`; never `left/right`.
3. For row order that must mirror, use `Row` + `Directionality` (automatic).
   For icons that must NOT mirror (camera, play), wrap in
   `Directionality(textDirection: TextDirection.ltr, child: ...)`.
4. Numbers, percentages, versions (`v0.2.0`), and IP addresses should stay LTR:
   wrap with `Directionality(textDirection: TextDirection.ltr, child: Text(...))`.
5. Replace fixed widths with `Flexible`/`Expanded`/`Wrap` or
   `LayoutBuilder`. Never place long Arabic labels in a bare `Row`.
6. Prefer `minHeight` + padding over fixed-height buttons; Arabic descenders and
   Cairo line height need room.
7. Test at 320 px width and `MediaQuery.textScaler` 1.3 / 2.0. Use
   `flutter test` with `tester.binding.window.physicalSizeTestValue` or the
   modern `tester.view.physicalSize` equivalent already used in `app/test`.

## Localization workflow

- Add `flutter_localizations` (SDK) and `intl` only when the sprint requires it.
- Enable `generate: true` in `app/pubspec.yaml`, create
  `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then
  `flutter gen-l10n`. Use `AppLocalizations.of(context)!` everywhere.
- Set `supportedLocales: const [Locale('en'), Locale('ar')]` and let
  `MaterialApp.router` resolve directionality. Do not hardcode
  `Directionality(textDirection: TextDirection.rtl)` around the whole app.
- Keep the language switch persisted in `SettingsProvider` via
  `shared_preferences`; do not add a second storage layer.
- Disease labels and sensor states are user-visible: localize them with a
  mapping, not by displaying raw API values such as `Tomato_Late_blight`.

## Fonts

- Register in `app/pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Cairo
      fonts:
        - asset: assets/fonts/Cairo-Regular.ttf
        - asset: assets/fonts/Cairo-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Cairo-Bold.ttf
          weight: 700
    - family: PlusJakartaSans
      fonts:
        - asset: assets/fonts/PlusJakartaSans-Regular.ttf
        - asset: assets/fonts/PlusJakartaSans-SemiBold.ttf
          weight: 600
```

- Use Cairo for Arabic (`fontFamily: 'Cairo'`) and Plus Jakarta Sans for Latin.
  A simple approach is a `ThemeData` text theme per locale, applied in
  `app/lib/theme.dart`; do not add `google_fonts`.
- Verify the files really exist under `app/assets/fonts/` before referencing
  them; a missing asset fails the build, not the analyzer.

## Visual quality bar (avoid the flat Material 3 look)

- Use the existing palette in `app/lib/theme.dart` (`FarmLensColors`) as the
  source of truth: primary `#1D9E75`, amber `#BA7517`, alert `#E24B4A`,
  background `#F5F5F0`.
- Build hierarchy with spacing (4/8/12/16/24), typographic scale, and one clear
  accent per screen. Avoid rows of identical white cards with identical shadows.
- Field screens must stay legible in sunlight: body text contrast >= 4.5:1,
  no light-gray-on-white labels.
- Touch targets >= 48x48 dp, 8 dp minimum gap, visible pressed/loading states.
- Use Material icons or bundled SVGs; never emoji as icons.
- Prefer `CustomScrollView`/`Sliver` for dashboards, `SafeArea` on every screen,
  and `AnimatedSwitcher` for status changes (150-250 ms).

## Verification commands (run from `app/`)

```bash
flutter pub get
flutter analyze
flutter test
```

All three must pass before claiming completion. If a widget test fails because
of an intentional layout change, update the test's expectations — never delete
the test or its key.
