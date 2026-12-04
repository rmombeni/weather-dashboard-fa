import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/strings.dart';
import 'screens/cities_page.dart';
import 'screens/forecast_page.dart';
import 'screens/home_page.dart';
import 'screens/occasions_page.dart';
import 'screens/splash_screen.dart';
import 'state/app_controller.dart';
import 'state/app_scope.dart';
import 'theme/app_theme.dart';
import 'widgets/glass.dart';
import 'widgets/settings_sheet.dart';

class WeatherApp extends StatelessWidget {
  const WeatherApp({
    super.key,
    required this.controller,
    this.skipSplash = false,
  });

  final AppController controller;
  final bool skipSplash;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              final useDynamic = controller.settings.materialYou;
              return MaterialApp(
                onGenerateTitle: (context) => context.s.t('appName'),
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightFor(
                  useDynamic ? lightDynamic?.primary : null,
                ),
                darkTheme: AppTheme.darkFor(
                  useDynamic ? darkDynamic?.primary : null,
                ),
                themeMode: controller.effectiveThemeMode,
                locale: Locale(controller.settings.language),
                supportedLocales: const [Locale('fa'), Locale('en')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: skipSplash
                    ? const RootShell()
                    : _Bootstrap(controller: controller),
              );
            },
          );
        },
      ),
    );
  }
}

class _Bootstrap extends StatefulWidget {
  const _Bootstrap({required this.controller});

  final AppController controller;

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  static const _minimumSplash = Duration(milliseconds: 600);
  static const _maximumSplash = Duration(seconds: 6);

  bool _ready = false;
  bool _minimumElapsed = false;
  Timer? _minimumTimer;
  Timer? _maximumTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_maybeFinish);
    _minimumTimer = Timer(_minimumSplash, () {
      _minimumElapsed = true;
      _maybeFinish();
    });
    _maximumTimer = Timer(_maximumSplash, _finish);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(widget.controller.refresh(force: true));
    });
  }

  void _maybeFinish() {
    if (_ready || !_minimumElapsed) return;
    if (widget.controller.loading) return;
    _finish();
  }

  void _finish() {
    if (_ready || !mounted) return;
    setState(() => _ready = true);
    _minimumTimer?.cancel();
    _maximumTimer?.cancel();
    widget.controller.removeListener(_maybeFinish);
  }

  @override
  void dispose() {
    _minimumTimer?.cancel();
    _maximumTimer?.cancel();
    widget.controller.removeListener(_maybeFinish);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: _ready
          ? const RootShell(key: ValueKey('root'))
          : const SplashScreen(key: ValueKey('splash')),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with WidgetsBindingObserver {
  final _pageController = PageController();
  AppController? _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller = AppScope.of(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final controller = _controller;
    if (controller == null) return;
    final data = controller.data;
    final stale =
        data == null ||
        DateTime.now().difference(data.fetchedAt) > const Duration(minutes: 15);
    if (stale && !controller.loading && !controller.refreshing) {
      unawaited(controller.refresh());
    }
  }

  void _go(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _handleBack() async {
    if (_index != 0) {
      _go(0);
      return;
    }
    final shouldExit = await _confirmExit();
    if (!mounted) return;
    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  Future<bool?> _confirmExit() {
    final s = context.s;
    final p = context.colors;
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withAlpha(130),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 36),
          child: GlassCard(
            radius: 28,
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: p.warn.withAlpha(24),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.logout_rounded, color: p.warn, size: 26),
                ),
                const SizedBox(height: 14),
                Text(
                  s.t('exitTitle'),
                  textAlign: TextAlign.center,
                  style: Theme.of(dialogContext).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  s.t('exitBody'),
                  textAlign: TextAlign.center,
                  style: Theme.of(dialogContext).textTheme.bodyMedium
                      ?.copyWith(color: p.ink2, height: 1.7),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: BorderSide(color: p.lineStrong),
                            foregroundColor: p.ink,
                          ),
                          child: Text(
                            s.t('exitStay'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GradientButton(
                        label: s.t('exitConfirm'),
                        icon: Icons.logout_rounded,
                        height: 48,
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    );

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_handleBack());
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: Scaffold(
          extendBody: true,
          backgroundColor: Colors.transparent,
          body: AppBackground(
            child: SafeArea(
              bottom: false,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _index = index),
                children: [
                  _PageFrame(
                    child: HomePage(
                      onOpenSettings: () => showSettingsSheet(context),
                      onOpenOccasions: () => _go(2),
                    ),
                  ),
                  _PageFrame(
                    child: ForecastPage(
                      onOpenSettings: () => showSettingsSheet(context),
                    ),
                  ),
                  _PageFrame(
                    child: OccasionsPage(
                      onOpenSettings: () => showSettingsSheet(context),
                    ),
                  ),
                  _PageFrame(child: CitiesPage(onCitySelected: () => _go(0))),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: _BottomNav(index: _index, onTap: _go),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: child,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final items = [
      (Icons.home_rounded, s.t('home')),
      (Icons.calendar_month_rounded, s.t('forecast')),
      (Icons.celebration_rounded, s.t('occasions')),
      (Icons.location_city_rounded, s.t('cities')),
    ];
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GlassCard(
        blur: 22,
        radius: 32,
        padding: const EdgeInsets.all(8),
        color: p.navBg,
        borderColor: p.line,
        child: Row(
          children: List.generate(items.length, (i) {
            final selected = i == index;
            final item = items[i];
            return Expanded(
              flex: selected ? 14 : 10,
              child: Semantics(
                selected: selected,
                button: true,
                label: item.$2,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      gradient: selected ? AppGradients.accent(p) : null,
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.$1,
                          size: selected ? 19 : 20,
                          color: selected ? p.buttonInk : p.ink3,
                        ),
                        if (selected) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              item.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: p.buttonInk,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
