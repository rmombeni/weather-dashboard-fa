import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import '../utils/weather_codes.dart';
import 'glass.dart';

class WeatherHero extends StatelessWidget {
  const WeatherHero({
    super.key,
    required this.bundle,
    required this.fmt,
    required this.fa,
    this.onTap,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final current = bundle.current;
    final today = bundle.today;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 370;
        final tempSize = compact ? 78.0 : 96.0;
        final horizon = compact ? 18.0 : 22.0;

        return GlassCard(
          radius: 32,
          padding: EdgeInsets.zero,
          blur: 0,
          onTap: onTap,
          borderColor: Colors.white.withAlpha(46),
          gradient: AppGradients.hero(p),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              const Positioned.fill(child: HeroBackdrop()),
              Padding(
                padding: EdgeInsets.fromLTRB(horizon, 20, horizon, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${fmt.temp(current.tempC, withUnit: false)}°',
                      style: TextStyle(
                        color: p.heroInk,
                        fontSize: tempSize,
                        height: 1.02,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -4,
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(0, -3),
                      child: Text(
                        current.info.description(fa),
                        style: TextStyle(
                          color: p.heroInk,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.t('feelsLike')} ${fmt.temp(current.feelsLikeC)}',
                      style: TextStyle(color: p.heroMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (today?.tempMaxC != null)
                          Expanded(
                            child: HeroPill(
                              icon: Icons.arrow_upward_rounded,
                              label:
                                  '${s.t('high')} ${fmt.temp(today!.tempMaxC)}',
                            ),
                          ),
                        if (today?.tempMaxC != null &&
                            (today?.tempMinC != null ||
                                today?.precipProbabilityMax != null))
                          const SizedBox(width: 8),
                        if (today?.tempMinC != null)
                          Expanded(
                            child: HeroPill(
                              icon: Icons.arrow_downward_rounded,
                              label:
                                  '${s.t('low')} ${fmt.temp(today!.tempMinC)}',
                            ),
                          ),
                        if (today?.tempMinC != null &&
                            today?.precipProbabilityMax != null)
                          const SizedBox(width: 8),
                        if (today?.precipProbabilityMax != null)
                          Expanded(
                            child: HeroPill(
                              icon: Icons.water_drop_rounded,
                              tint: const Color(0xFF9BE7FF),
                              label:
                                  '${s.t('chance')} ${fmt.percent(today!.precipProbabilityMax)}',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    HeroAdviceBox(text: _heroAdvice(s, current, today)),
                    const SizedBox(height: 10),
                    Text(
                      '${s.t('updated')} ${relativeTime(bundle.fetchedAt, fa: fa)}',
                      style: TextStyle(
                        color: p.heroMuted.withAlpha(210),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _heroAdvice(S s, CurrentWeather current, DailyWeather? today) {
  final visual = current.info.visual;
  final precip = today?.precipProbabilityMax ?? 0;
  if (visual == WeatherVisual.rain ||
      visual == WeatherVisual.drizzle ||
      visual == WeatherVisual.thunder ||
      visual == WeatherVisual.snow ||
      visual == WeatherVisual.sleet ||
      precip >= 60 ||
      (current.precipitationMm ?? 0) > 0) {
    return s.t('adviceRain');
  }
  final wind = current.windSpeedKmh ?? 0;
  if (wind >= 35) return s.t('adviceWind');
  final feels = current.feelsLikeC ?? current.tempC ?? 0;
  if (feels <= 5) return s.t('adviceCold');
  if (feels >= 32) return s.t('adviceHot');
  if (visual == WeatherVisual.cloudy ||
      visual == WeatherVisual.partlyCloudy ||
      visual == WeatherVisual.fog) {
    return s.t('adviceCloud');
  }
  return s.t('adviceClear');
}

class HeroBackdrop extends StatelessWidget {
  const HeroBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        CustomPaint(
          painter: _HeroPatternPainter(color: Colors.white.withAlpha(18)),
        ),
        const _HeroSky(),
      ],
    );
  }
}

class HeroPill extends StatelessWidget {
  const HeroPill({
    super.key,
    required this.icon,
    required this.label,
    this.tint,
  });

  final IconData icon;
  final String label;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? Colors.white;
    final highlighted = tint != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted ? color.withAlpha(30) : Colors.white.withAlpha(41),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: highlighted
              ? color.withAlpha(110)
              : Colors.white.withAlpha(56),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeroAdviceBox extends StatelessWidget {
  const HeroAdviceBox({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(36),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(51)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSky extends StatefulWidget {
  const _HeroSky();

  @override
  State<_HeroSky> createState() => _HeroSkyState();
}

class _HeroSkyState extends State<_HeroSky>
    with SingleTickerProviderStateMixin {
  static const _dropLefts = [30.0, 56.0, 84.0, 112.0];
  static const _dropPhases = [0.0, 0.5, 1.0, 0.3];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0.3;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final drift = math.sin(t * math.pi * 2);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: 8 + drift * 8,
              top: 34,
              child: Icon(
                Icons.cloud_rounded,
                size: 110,
                color: Colors.white.withAlpha(58),
              ),
            ),
            Positioned(
              left: 70 - drift * 6,
              top: 12,
              child: Icon(
                Icons.cloud_rounded,
                size: 70,
                color: Colors.white.withAlpha(30),
              ),
            ),
            for (var i = 0; i < _dropLefts.length; i++)
              _drop(t, _dropLefts[i], _dropPhases[i]),
          ],
        );
      },
    );
  }

  Widget _drop(double t, double left, double phase) {
    final progress = (t + phase) % 1.0;
    final top = 96 + progress * 70;
    final opacity = math.sin(progress * math.pi).clamp(0.0, 1.0);
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: 2,
        height: 12,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha((opacity * 140).round()),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _HeroPatternPainter extends CustomPainter {
  const _HeroPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 40.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
