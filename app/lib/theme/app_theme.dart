import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.accent,
    required this.accentInk,
    required this.primary,
    required this.primaryInk,
    required this.headerFrom,
    required this.headerTo,
    required this.headerText,
    required this.headerMuted,
    required this.headerInput,
    required this.headerInputBg,
    required this.headerInputText,
    required this.headerPlaceholder,
    required this.detailItemBg,
    required this.link,
    required this.textMuted,
    required this.error,
    required this.shadow,
    required this.hourlyActiveBg,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color accent;
  final Color accentInk;
  final Color primary;
  final Color primaryInk;
  final Color headerFrom;
  final Color headerTo;
  final Color headerText;
  final Color headerMuted;
  final Color headerInput;
  final Color headerInputBg;
  final Color headerInputText;
  final Color headerPlaceholder;
  final Color detailItemBg;
  final Color link;
  final Color textMuted;
  final Color error;
  final Color shadow;
  final Color hourlyActiveBg;

  static const AppPalette light = AppPalette(
    isDark: false,
    bg: Color(0xFFF5F3EF),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF0EDE8),
    ink: Color(0xFF1A1D23),
    ink2: Color(0xFF4A5060),
    ink3: Color(0xFF7C8494),
    line: Color(0xFFE0DDD6),
    accent: Color(0xFF0E7C7B),
    accentInk: Color(0xFFFFFFFF),
    primary: Color(0xFFD4940A),
    primaryInk: Color(0xFF1A1D23),
    headerFrom: Color(0xFF142C4D),
    headerTo: Color(0xFF0E7C7B),
    headerText: Color(0xFFFFFFFF),
    headerMuted: Color(0xBFFFFFFF),
    headerInput: Color(0x1FFFFFFF),
    headerInputBg: Color(0xF2FFFFFF),
    headerInputText: Color(0xFF1A1D23),
    headerPlaceholder: Color(0xFF8A97A3),
    detailItemBg: Color(0xFFF5F3EF),
    link: Color(0xFF0E7C7B),
    textMuted: Color(0xFF7C8494),
    error: Color(0xFFC43E3E),
    shadow: Color(0x14000000),
    hourlyActiveBg: Color(0xFFE8F5F4),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    bg: Color(0xFF0C1219),
    surface: Color(0xFF151D28),
    surface2: Color(0xFF1C2633),
    ink: Color(0xFFE4EAF0),
    ink2: Color(0xFF98A8B8),
    ink3: Color(0xFF5E7082),
    line: Color(0xFF253040),
    accent: Color(0xFF26BFAE),
    accentInk: Color(0xFF0C1219),
    primary: Color(0xFFFFC233),
    primaryInk: Color(0xFF1A1D23),
    headerFrom: Color(0xFF080E16),
    headerTo: Color(0xFF0A3D3A),
    headerText: Color(0xFFE4EAF0),
    headerMuted: Color(0xA6E4EAF0),
    headerInput: Color(0x14FFFFFF),
    headerInputBg: Color(0xF2151D28),
    headerInputText: Color(0xFFE4EAF0),
    headerPlaceholder: Color(0xFF5E7082),
    detailItemBg: Color(0xFF1C2633),
    link: Color(0xFF26BFAE),
    textMuted: Color(0xFF5E7082),
    error: Color(0xFFFF6B6B),
    shadow: Color(0x66000000),
    hourlyActiveBg: Color(0xFF1A3A36),
  );
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).brightness == Brightness.dark
      ? AppPalette.dark
      : AppPalette.light;
}

class AppTheme {
  static ThemeData get light => _build(AppPalette.light);
  static ThemeData get dark => _build(AppPalette.dark);

  static ThemeData _build(AppPalette p) {
    final brightness = p.isDark ? Brightness.dark : Brightness.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: p.accent,
          brightness: brightness,
        ).copyWith(
          primary: p.accent,
          onPrimary: p.accentInk,
          secondary: p.primary,
          onSecondary: p.primaryInk,
          surface: p.surface,
          onSurface: p.ink,
          error: p.error,
          onError: Colors.white,
        );

    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      dividerColor: p.line,
      cardColor: p.surface,
      canvasColor: p.bg,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Vazirmatn',
        bodyColor: p.ink,
        displayColor: p.ink,
      ),
      splashColor: p.accent.withAlpha(24),
      highlightColor: p.accent.withAlpha(12),
    );
  }
}
