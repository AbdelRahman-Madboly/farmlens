import 'package:flutter/material.dart';

class FarmLensColors {
  FarmLensColors._();

  static const Color primary = Color(0xFF0D5C46);
  static const Color accent = Color(0xFF18B87D);
  static const Color amber = Color(0xFFBA7517);
  static const Color alert = Color(0xFFD9383A);
  static const Color background = Color(0xFFF3F7F4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF10241D);
  static const Color textSecondary = Color(0xFF526A60);
  static const Color border = Color(0xFFD8E4DC);

  static Color ccombinedColor(double value) {
    if (value < 0.4) return primary;
    if (value < 0.65) return amber;
    return alert;
  }
}

@immutable
class FarmLensPalette extends ThemeExtension<FarmLensPalette> {
  final Color primary;
  final Color accent;
  final Color amber;
  final Color alert;
  final Color surface;
  final Color card;
  final Color cardElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color chipBg;
  final Color heroHealthyStart;
  final Color heroHealthyEnd;
  final Color heroWarnStart;
  final Color heroWarnEnd;
  final Color heroAlertStart;
  final Color heroAlertEnd;
  final bool isDark;

  const FarmLensPalette({
    required this.primary,
    required this.accent,
    required this.amber,
    required this.alert,
    required this.surface,
    required this.card,
    required this.cardElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.chipBg,
    required this.heroHealthyStart,
    required this.heroHealthyEnd,
    required this.heroWarnStart,
    required this.heroWarnEnd,
    required this.heroAlertStart,
    required this.heroAlertEnd,
    required this.isDark,
  });

  static const FarmLensPalette light = FarmLensPalette(
    primary: Color(0xFF0D5C46),
    accent: Color(0xFF18B87D),
    amber: Color(0xFFBA7517),
    alert: Color(0xFFD9383A),
    surface: Color(0xFFF3F7F4),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFF8FBF9),
    border: Color(0xFFD8E4DC),
    textPrimary: Color(0xFF10241D),
    textSecondary: Color(0xFF526A60),
    chipBg: Color(0xFFE5F4ED),
    heroHealthyStart: Color(0xFF0D5C46),
    heroHealthyEnd: Color(0xFF18B87D),
    heroWarnStart: Color(0xFF9A5B0B),
    heroWarnEnd: Color(0xFFD98E2B),
    heroAlertStart: Color(0xFFA61E22),
    heroAlertEnd: Color(0xFFD9383A),
    isDark: false,
  );

  static const FarmLensPalette dark = FarmLensPalette(
    primary: Color(0xFF22D394),
    accent: Color(0xFF18B87D),
    amber: Color(0xFFF5A623),
    alert: Color(0xFFFF6B6B),
    surface: Color(0xFF091511),
    card: Color(0xFF11241E),
    cardElevated: Color(0xFF162E26),
    border: Color(0xFF1E3D33),
    textPrimary: Color(0xFFEAF4EF),
    textSecondary: Color(0xFF9AB8AC),
    chipBg: Color(0xFF163329),
    heroHealthyStart: Color(0xFF0A3A2C),
    heroHealthyEnd: Color(0xFF14684D),
    heroWarnStart: Color(0xFF593607),
    heroWarnEnd: Color(0xFF8C5610),
    heroAlertStart: Color(0xFF5B171A),
    heroAlertEnd: Color(0xFF96262B),
    isDark: true,
  );

  Color statusColorFor(double ccombined) {
    if (ccombined < 0.4) return primary;
    if (ccombined < 0.65) return amber;
    return alert;
  }

  @override
  FarmLensPalette copyWith({
    Color? primary,
    Color? accent,
    Color? amber,
    Color? alert,
    Color? surface,
    Color? card,
    Color? cardElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? chipBg,
    Color? heroHealthyStart,
    Color? heroHealthyEnd,
    Color? heroWarnStart,
    Color? heroWarnEnd,
    Color? heroAlertStart,
    Color? heroAlertEnd,
    bool? isDark,
  }) {
    return FarmLensPalette(
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      amber: amber ?? this.amber,
      alert: alert ?? this.alert,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      chipBg: chipBg ?? this.chipBg,
      heroHealthyStart: heroHealthyStart ?? this.heroHealthyStart,
      heroHealthyEnd: heroHealthyEnd ?? this.heroHealthyEnd,
      heroWarnStart: heroWarnStart ?? this.heroWarnStart,
      heroWarnEnd: heroWarnEnd ?? this.heroWarnEnd,
      heroAlertStart: heroAlertStart ?? this.heroAlertStart,
      heroAlertEnd: heroAlertEnd ?? this.heroAlertEnd,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  FarmLensPalette lerp(ThemeExtension<FarmLensPalette>? other, double t) {
    if (other is! FarmLensPalette) return this;
    return FarmLensPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      alert: Color.lerp(alert, other.alert, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
      heroHealthyStart: Color.lerp(heroHealthyStart, other.heroHealthyStart, t)!,
      heroHealthyEnd: Color.lerp(heroHealthyEnd, other.heroHealthyEnd, t)!,
      heroWarnStart: Color.lerp(heroWarnStart, other.heroWarnStart, t)!,
      heroWarnEnd: Color.lerp(heroWarnEnd, other.heroWarnEnd, t)!,
      heroAlertStart: Color.lerp(heroAlertStart, other.heroAlertStart, t)!,
      heroAlertEnd: Color.lerp(heroAlertEnd, other.heroAlertEnd, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension FarmLensThemeContext on BuildContext {
  FarmLensPalette get palette =>
      Theme.of(this).extension<FarmLensPalette>() ?? FarmLensPalette.light;
}

String fontFamilyForLocale(Locale locale) =>
    locale.languageCode == 'ar' ? 'Cairo' : 'PlusJakartaSans';

ThemeData buildFarmLensTheme({
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) {
  final isDark = brightness == Brightness.dark;
  final p = isDark ? FarmLensPalette.dark : FarmLensPalette.light;
  final fontFamily = fontFamilyForLocale(locale);
  const fallbackFonts = ['Cairo', 'PlusJakartaSans', 'sans-serif'];

  final scheme = ColorScheme.fromSeed(
    seedColor: p.primary,
    brightness: brightness,
    primary: p.primary,
    secondary: p.accent,
    error: p.alert,
    surface: p.surface,
  );

  final baseTextTheme = ThemeData(brightness: brightness).textTheme;
  final textTheme = baseTextTheme
      .apply(
        fontFamily: fontFamily,
        fontFamilyFallback: fallbackFonts,
        bodyColor: p.textPrimary,
        displayColor: p.textPrimary,
      )
      .copyWith(
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fallbackFonts,
          color: p.textPrimary,
          height: 1.35,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fallbackFonts,
          color: p.textPrimary,
          height: 1.35,
        ),
        bodySmall: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fallbackFonts,
          color: p.textSecondary,
          height: 1.35,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fallbackFonts,
          color: p.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fallbackFonts,
          color: p.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: fontFamily,
    fontFamilyFallback: fallbackFonts,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.surface,
    cardColor: p.card,
    dividerColor: p.border,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.surface,
      foregroundColor: p.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: p.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.border, width: 1),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.border,
      thickness: 0.8,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    textTheme: textTheme,
  );
}

ThemeData farmLensTheme() => buildFarmLensTheme();
