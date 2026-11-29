import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_info.dart';
import '../l10n/strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.75, curve: Curves.easeOut),
    );
    _scale = Tween<double>(
      begin: 0.86,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ScaleTransition(
          scale: reduceMotion ? const AlwaysStoppedAnimation(1) : _scale,
          child: FadeTransition(
            opacity: reduceMotion ? const AlwaysStoppedAnimation(1) : _fade,
            child: Container(
              width: 156,
              height: 156,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0x33FFFFFF), Color(0x00FFFFFF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9B7BFF).withAlpha(90),
                    blurRadius: 60,
                    spreadRadius: 6,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Image.asset(
                'assets/branding/splash_logo.png',
                filterQuality: FilterQuality.high,
                semanticLabel: s.t('appName'),
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        FadeTransition(
          opacity: reduceMotion ? const AlwaysStoppedAnimation(1) : _fade,
          child: Column(
            children: [
              Text(
                s.t('appName'),
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.t('appTagline'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withAlpha(190),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 38),
        SizedBox(
          width: 148,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: Color(0x22FFFFFF),
              color: Color(0xFFC7B8FF),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          s.t('splashPreparing'),
          style: TextStyle(
            color: Colors.white.withAlpha(140),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
        systemStatusBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF171037),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2A1756),
                    Color(0xFF171037),
                    Color(0xFF0D0820),
                  ],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
            Positioned(
              top: -120,
              right: -80,
              child: _blob(const Color(0x337C5CFF), 300),
            ),
            Positioned(
              bottom: 40,
              left: -110,
              child: _blob(const Color(0x2267E8F9), 320),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  content,
                  const Spacer(flex: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_outlined,
                        size: 14,
                        color: Colors.white.withAlpha(120),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.t('splashData'),
                        style: TextStyle(
                          color: Colors.white.withAlpha(120),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${s.t('version')} ${AppInfo.versionLabel}',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: Colors.white.withAlpha(90),
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
      ),
    );
  }
}
