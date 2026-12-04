import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.bg,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.surface,
    required this.surface2,
    required this.glass,
    required this.glassStrong,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.accent,
    required this.accent2,
    required this.accentSoft,
    required this.primary,
    required this.primaryInk,
    required this.heroFrom,
    required this.heroTo,
    required this.heroInk,
    required this.heroMuted,
    required this.navBg,
    required this.navActive,
    required this.sun,
    required this.moon,
    required this.rain,
    required this.snow,
    required this.cloud,
    required this.good,
    required this.warn,
    required this.bad,
    required this.shadow,
    required this.inputBg,
    required this.inputBorder,
    required this.buttonFrom,
    required this.buttonTo,
    required this.buttonInk,
    required this.skeleton,
  });

  final bool isDark;
  final Color bg;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color surface;
  final Color surface2;
  final Color glass;
  final Color glassStrong;
  final Color line;
  final Color lineStrong;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color accent;
  final Color accent2;
  final Color accentSoft;
  final Color primary;
  final Color primaryInk;
  final Color heroFrom;
  final Color heroTo;
  final Color heroInk;
  final Color heroMuted;
  final Color navBg;
  final Color navActive;
  final Color sun;
  final Color moon;
  final Color rain;
  final Color snow;
  final Color cloud;
  final Color good;
  final Color warn;
  final Color bad;
  final Color shadow;
  final Color inputBg;
  final Color inputBorder;
  final Color buttonFrom;
  final Color buttonTo;
  final Color buttonInk;
  final Color skeleton;

  static const AppPalette light = AppPalette(
    isDark: false,
    bg: Color(0xFFF7F5FF),
    bgTop: Color(0xFFEAE4FF),
    bgMid: Color(0xFFF7F5FF),
    bgBottom: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF4F1FF),
    glass: Color(0xB3FFFFFF),
    glassStrong: Color(0xEBFFFFFF),
    line: Color(0xFFE6E0F8),
    lineStrong: Color(0xFFD8CCF2),
    ink: Color(0xFF1E1740),
    ink2: Color(0xFF5E5878),
    ink3: Color(0xFF8C84AD),
    accent: Color(0xFF7A5CFA),
    accent2: Color(0xFF5B3FD6),
    accentSoft: Color(0x1F7A5CFA),
    primary: Color(0xFFF5A623),
    primaryInk: Color(0xFF2A1A00),
    heroFrom: Color(0xFF7A5CFA),
    heroTo: Color(0xFF4A2FC0),
    heroInk: Color(0xFFFFFFFF),
    heroMuted: Color(0xCCFFFFFF),
    navBg: Color(0xEBFFFFFF),
    navActive: Color(0xFF5B3FD6),
    sun: Color(0xFFF5A623),
    moon: Color(0xFF8B7BD8),
    rain: Color(0xFF0B6FA8),
    snow: Color(0xFF60A5FA),
    cloud: Color(0xFF8C84AD),
    good: Color(0xFF1FB5A8),
    warn: Color(0xFFF5A623),
    bad: Color(0xFFEF4444),
    shadow: Color(0x1A5B3FD6),
    inputBg: Color(0xA6FFFFFF),
    inputBorder: Color(0xFFD8CCF2),
    buttonFrom: Color(0xFF7A5CFA),
    buttonTo: Color(0xFF5B3FD6),
    buttonInk: Color(0xFFFFFFFF),
    skeleton: Color(0xFFEDE8FF),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    bg: Color(0xFF0A0718),
    bgTop: Color(0xFF171037),
    bgMid: Color(0xFF24164F),
    bgBottom: Color(0xFF0A0718),
    surface: Color(0xFF17122B),
    surface2: Color(0xFF211A3D),
    glass: Color(0x12FFFFFF),
    glassStrong: Color(0x1FFFFFFF),
    line: Color(0x1AFFFFFF),
    lineStrong: Color(0x2EFFFFFF),
    ink: Color(0xFFF5F2FF),
    ink2: Color(0xFFB7AED6),
    ink3: Color(0xFF7F76A3),
    accent: Color(0xFFA78BFA),
    accent2: Color(0xFF7C5CFF),
    accentSoft: Color(0x2EA78BFA),
    primary: Color(0xFFFFB86B),
    primaryInk: Color(0xFF2A1A00),
    heroFrom: Color(0xFF4C2A85),
    heroTo: Color(0xFF221447),
    heroInk: Color(0xFFFFFFFF),
    heroMuted: Color(0xBFFFFFFF),
    navBg: Color(0xF2120D26),
    navActive: Color(0xFF8B6CFF),
    sun: Color(0xFFFFD166),
    moon: Color(0xFFC4B5FD),
    rain: Color(0xFF67E8F9),
    snow: Color(0xFFE0F2FE),
    cloud: Color(0xFFA5B4FC),
    good: Color(0xFF34D399),
    warn: Color(0xFFFBBF24),
    bad: Color(0xFFFB7185),
    shadow: Color(0x73000000),
    inputBg: Color(0x0FFFFFFF),
    inputBorder: Color(0x1FFFFFFF),
    buttonFrom: Color(0xFF8B6CFF),
    buttonTo: Color(0xFF6D4AFF),
    buttonInk: Color(0xFFFFFFFF),
    skeleton: Color(0xFF211A3D),
  );

  static AppPalette tinted(AppPalette base, Color seed) {
    final accent = base.isDark ? Color.lerp(seed, Colors.white, 0.18)! : seed;
    final accent2 = base.isDark
        ? Color.lerp(seed, Colors.black, 0.28)!
        : Color.lerp(seed, Colors.black, 0.18)!;
    final accentSoft = accent.withAlpha(base.isDark ? 46 : 31);
    final heroFrom = base.isDark
        ? Color.lerp(accent, Colors.black, 0.52)!
        : accent;
    final heroTo = base.isDark
        ? Color.lerp(accent, Colors.black, 0.74)!
        : accent2;
    return AppPalette(
      isDark: base.isDark,
      bg: base.bg,
      bgTop: base.bgTop,
      bgMid: base.bgMid,
      bgBottom: base.bgBottom,
      surface: base.surface,
      surface2: base.surface2,
      glass: base.glass,
      glassStrong: base.glassStrong,
      line: base.line,
      lineStrong: base.lineStrong,
      ink: base.ink,
      ink2: base.ink2,
      ink3: base.ink3,
      accent: accent,
      accent2: accent2,
      accentSoft: accentSoft,
      primary: base.primary,
      primaryInk: base.primaryInk,
      heroFrom: heroFrom,
      heroTo: heroTo,
      heroInk: base.heroInk,
      heroMuted: base.heroMuted,
      navBg: base.navBg,
      navActive: accent,
      sun: base.sun,
      moon: base.moon,
      rain: base.rain,
      snow: base.snow,
      cloud: base.cloud,
      good: base.good,
      warn: base.warn,
      bad: base.bad,
      shadow: base.shadow,
      inputBg: base.inputBg,
      inputBorder: base.inputBorder,
      buttonFrom: accent,
      buttonTo: accent2,
      buttonInk: base.buttonInk,
      skeleton: base.skeleton,
    );
  }
}

extension AppColorsX on BuildContext {
  AppPalette get colors {
    final theme = Theme.of(this);
    final base = theme.brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    if (theme.colorScheme.primary != base.accent) {
      return AppPalette.tinted(base, theme.colorScheme.primary);
    }
    return base;
  }

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppGradients {
  const AppGradients._();

  static LinearGradient background(AppPalette p) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [p.bgTop, p.bgMid, p.bgBottom],
    stops: const [0, 0.45, 1],
  );

  static LinearGradient hero(AppPalette p) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: p.isDark
        ? [p.heroFrom, p.heroTo]
        : [p.heroFrom, p.heroTo, p.accent2],
    stops: p.isDark ? null : const [0.0, 0.6, 1.0],
  );

  static LinearGradient accent(AppPalette p) => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [p.buttonFrom, p.buttonTo],
  );

  static LinearGradient aqi(AppPalette p, int level) {
    final colors = switch (level) {
      0 => [p.good, const Color(0xFF34D399)],
      1 => [const Color(0xFFA3E635), p.good],
      2 => [p.warn, const Color(0xFFFBBF24)],
      3 => [const Color(0xFFFB923C), p.warn],
      4 => [p.bad, const Color(0xFFF43F5E)],
      _ => [const Color(0xFF7F1D1D), p.bad],
    };
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: colors,
    );
  }
}

class AppTheme {
  static ThemeData get light => lightFor(null);
  static ThemeData get dark => darkFor(null);

  static ThemeData lightFor(ColorScheme? dynamic) => _build(
    dynamic == null
        ? AppPalette.light
        : AppPalette.tinted(AppPalette.light, dynamic.primary),
    dynamic: dynamic,
  );

  static ThemeData darkFor(ColorScheme? dynamic) => _build(
    dynamic == null
        ? AppPalette.dark
        : AppPalette.tinted(AppPalette.dark, dynamic.primary),
    dynamic: dynamic,
  );

  static ThemeData _build(AppPalette p, {ColorScheme? dynamic}) {
    final brightness = p.isDark ? Brightness.dark : Brightness.light;
    final scheme =
        (dynamic ??
                ColorScheme.fromSeed(
                  seedColor: p.accent,
                  brightness: brightness,
                ))
            .copyWith(
              primary: p.accent,
              onPrimary: p.buttonInk,
              secondary: p.accent2,
              onSecondary: p.buttonInk,
              tertiary: p.primary,
              onTertiary: p.primaryInk,
              surface: p.surface,
              onSurface: p.ink,
              surfaceContainerHighest: p.surface2,
              outline: p.lineStrong,
              error: p.bad,
              onError: Colors.white,
              shadow: p.shadow,
            );

    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      cardColor: p.surface,
      dividerColor: p.line,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
    );

    final text = base.textTheme
        .apply(fontFamily: 'Vazirmatn', bodyColor: p.ink, displayColor: p.ink)
        .copyWith(
          displayLarge: base.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.w300,
            letterSpacing: -2,
            height: 0.95,
          ),
          displayMedium: base.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w300,
            letterSpacing: -1.5,
          ),
          headlineLarge: base.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: -0.6,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: -0.4,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
          labelSmall: base.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w400,
            letterSpacing: 0.4,
          ),
        );

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text.apply(
        bodyColor: p.heroInk,
        displayColor: p.heroInk,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: p.ink),
      ),
      iconTheme: IconThemeData(color: p.ink2, size: 22),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.inputBg,
        hintStyle: text.bodyMedium?.copyWith(color: p.ink3),
        prefixIconColor: p.ink3,
        suffixIconColor: p.ink3,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: p.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: p.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: p.accent, width: 1.4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surface2,
        contentTextStyle: text.bodyMedium?.copyWith(color: p.ink),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.all(16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.isDark ? p.surface : Colors.white,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.isDark ? p.surface : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        showDragHandle: true,
        dragHandleColor: p.ink3,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.titleLarge?.copyWith(color: p.ink),
        contentTextStyle: text.bodyMedium?.copyWith(color: p.ink2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: p.accentSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? p.navActive : p.ink3,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            color: selected ? p.navActive : p.ink3,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.buttonInk,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(0, 48),
          side: BorderSide(color: p.lineStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : p.ink3,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.accentSoft : p.line,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
