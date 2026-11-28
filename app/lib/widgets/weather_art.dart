import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/weather_codes.dart';

class WeatherArt extends StatefulWidget {
  const WeatherArt({
    super.key,
    required this.code,
    required this.isDay,
    this.size = 150,
  });

  final int? code;
  final bool isDay;
  final double size;

  @override
  State<WeatherArt> createState() => _WeatherArtState();
}

class _WeatherArtState extends State<WeatherArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final visual = weatherInfo(widget.code).visual;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [_glow(p, visual, t), ..._layers(p, visual, t)],
          );
        },
      ),
    );
  }

  Color _accent(AppPalette p, WeatherVisual visual) {
    if (!widget.isDay) {
      if (visual == WeatherVisual.clear ||
          visual == WeatherVisual.partlyCloudy) {
        return p.moon;
      }
    }
    switch (visual) {
      case WeatherVisual.clear:
        return p.sun;
      case WeatherVisual.partlyCloudy:
        return p.sun;
      case WeatherVisual.cloudy:
        return p.cloud;
      case WeatherVisual.fog:
        return p.cloud;
      case WeatherVisual.drizzle:
      case WeatherVisual.rain:
        return p.rain;
      case WeatherVisual.snow:
        return p.snow;
      case WeatherVisual.thunder:
        return p.sun;
      case WeatherVisual.sleet:
        return p.snow;
    }
  }

  Widget _glow(AppPalette p, WeatherVisual visual, double t) {
    final color = _accent(p, visual);
    final pulse = 0.85 + math.sin(t * math.pi * 2) * 0.15;
    final size = widget.size;
    return Container(
      width: size * 0.9 * pulse,
      height: size * 0.9 * pulse,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withAlpha(p.isDark ? 62 : 38), color.withAlpha(0)],
        ),
      ),
    );
  }

  List<Widget> _layers(AppPalette p, WeatherVisual visual, double t) {
    final s = widget.size;
    switch (visual) {
      case WeatherVisual.clear:
        return [
          if (widget.isDay)
            Center(child: _sun(p, s, t))
          else
            Center(child: _moon(p, s, t)),
        ];
      case WeatherVisual.partlyCloudy:
        return [
          Positioned(
            left: s * 0.45,
            top: s * 0.02,
            child: widget.isDay ? _sun(p, s * 0.66, t) : _moon(p, s * 0.66, t),
          ),
          Positioned(
            left: s * 0.05,
            top: s * 0.42,
            child: _cloud(p, s * 0.8, s * 0.4, t, drift: 1),
          ),
        ];
      case WeatherVisual.cloudy:
        return [
          Positioned(
            left: s * 0.02,
            top: s * 0.18,
            child: _cloud(
              p,
              s * 0.62,
              s * 0.3,
              t,
              drift: -1,
              color: p.cloud.withAlpha(120),
            ),
          ),
          Positioned(
            left: s * 0.18,
            top: s * 0.4,
            child: _cloud(p, s * 0.82, s * 0.42, t, drift: 1),
          ),
        ];
      case WeatherVisual.fog:
        return [
          Positioned(
            left: s * 0.1,
            top: s * 0.12,
            child: _cloud(p, s * 0.8, s * 0.42, t, drift: 0.4),
          ),
          ..._fogLines(p, s, t),
        ];
      case WeatherVisual.drizzle:
        return [
          Positioned(
            left: s * 0.12,
            top: s * 0.08,
            child: _cloud(p, s * 0.78, s * 0.42, t, drift: 0.6),
          ),
          _rain(p, s, t, count: 7, snow: false),
        ];
      case WeatherVisual.rain:
        return [
          Positioned(
            left: s * 0.1,
            top: s * 0.04,
            child: _cloud(p, s * 0.8, s * 0.44, t, drift: 0.6),
          ),
          _rain(p, s, t, count: 14, snow: false),
        ];
      case WeatherVisual.snow:
        return [
          Positioned(
            left: s * 0.1,
            top: s * 0.04,
            child: _cloud(p, s * 0.8, s * 0.44, t, drift: 0.4),
          ),
          _rain(p, s, t, count: 13, snow: true),
        ];
      case WeatherVisual.thunder:
        return [
          Positioned(
            left: s * 0.1,
            top: s * 0.04,
            child: _cloud(p, s * 0.8, s * 0.44, t, drift: 0.4),
          ),
          Positioned(
            left: s * 0.38,
            top: s * 0.46,
            child: Opacity(
              opacity: 0.65 + math.sin(t * math.pi * 8).abs() * 0.35,
              child: Icon(
                Icons.bolt_rounded,
                size: s * 0.34,
                color: p.sun,
                shadows: [Shadow(color: p.sun.withAlpha(140), blurRadius: 24)],
              ),
            ),
          ),
          _rain(p, s, t, count: 8, snow: false),
        ];
      case WeatherVisual.sleet:
        return [
          Positioned(
            left: s * 0.1,
            top: s * 0.04,
            child: _cloud(p, s * 0.8, s * 0.44, t, drift: 0.4),
          ),
          _rain(p, s, t, count: 10, snow: false, snowMix: true),
        ];
    }
  }

  Widget _sun(AppPalette p, double s, double t) {
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: t * math.pi * 2,
            child: CustomPaint(
              size: Size(s * 0.92, s * 0.92),
              painter: _RaysPainter(color: p.sun.withAlpha(210)),
            ),
          ),
          Container(
            width: s * 0.44,
            height: s * 0.44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [const Color(0xFFFFF3C4), p.sun],
                stops: const [0.2, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: p.sun.withAlpha(120),
                  blurRadius: s * 0.18,
                  spreadRadius: s * 0.02,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _moon(AppPalette p, double s, double t) {
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...List.generate(4, (index) {
            final angle = t * math.pi * 2 + index * 1.7;
            return Transform.translate(
              offset: Offset(
                math.cos(angle) * s * 0.36,
                math.sin(angle) * s * 0.3,
              ),
              child: Container(
                width: 3 + (index % 2) * 2,
                height: 3 + (index % 2) * 2,
                decoration: BoxDecoration(
                  color: p.heroMuted,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
          CustomPaint(
            size: Size(s * 0.6, s * 0.6),
            painter: _MoonPainter(color: p.moon),
          ),
        ],
      ),
    );
  }

  Widget _cloud(
    AppPalette p,
    double w,
    double h,
    double t, {
    double drift = 1,
    Color? color,
  }) {
    final shift = math.sin(t * math.pi * 2) * 5 * drift;
    final cloudColor = color ?? p.cloud;
    return Transform.translate(
      offset: Offset(shift, 0),
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              bottom: 0,
              child: _blob(w * 0.52, h * 0.58, cloudColor),
            ),
            Positioned(
              left: w * 0.2,
              bottom: h * 0.12,
              child: _blob(w * 0.5, h * 0.8, cloudColor),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: _blob(w * 0.5, h * 0.54, cloudColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double w, double h, Color color) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(70),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }

  List<Widget> _fogLines(AppPalette p, double s, double t) {
    return List.generate(3, (index) {
      final offset = math.sin(t * math.pi * 2 + index) * 6;
      return Positioned(
        left: s * (0.12 + index * 0.02) + offset,
        top: s * (0.52 + index * 0.1),
        child: Container(
          width: s * (0.7 - index * 0.08),
          height: 7,
          decoration: BoxDecoration(
            color: p.cloud.withAlpha(150 - index * 30),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      );
    });
  }

  Widget _rain(
    AppPalette p,
    double s,
    double t, {
    required int count,
    required bool snow,
    bool snowMix = false,
  }) {
    return Positioned(
      left: s * 0.14,
      top: s * 0.52,
      width: s * 0.72,
      height: s * 0.4,
      child: CustomPaint(
        painter: _RainPainter(
          color: snow ? p.snow : p.rain,
          progress: t,
          count: count,
          snow: snow,
          snowMix: snowMix,
        ),
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final inner = size.width * 0.26;
    final outer = size.width * 0.46;
    for (var i = 0; i < 12; i++) {
      final angle = (math.pi * 2 / 12) * i;
      final start = center + Offset(math.cos(angle), math.sin(angle)) * inner;
      final end = center + Offset(math.cos(angle), math.sin(angle)) * outer;
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => oldDelegate.color != color;
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.42;
    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(radius * 0.5, -radius * 0.12),
          radius: radius * 0.94,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawShadow(crescent, color.withAlpha(120), 18, false);
    canvas.drawPath(
      crescent,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_MoonPainter oldDelegate) => oldDelegate.color != color;
}

class _RainPainter extends CustomPainter {
  const _RainPainter({
    required this.color,
    required this.progress,
    required this.count,
    required this.snow,
    this.snowMix = false,
  });

  final Color color;
  final double progress;
  final int count;
  final bool snow;
  final bool snowMix;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = snow ? 2.6 : 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final x = (i * 47.0 + 13) % size.width;
      final phase = (progress + i / count) % 1.0;
      final y = phase * size.height;
      final isSnow = snow || (snowMix && i.isEven);
      if (isSnow) {
        canvas.drawCircle(Offset(x, y), 2.4, paint);
      } else {
        canvas.drawLine(Offset(x, y), Offset(x - 5, y + 11), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_RainPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.count != count;
}

class WeatherGlyph extends StatelessWidget {
  const WeatherGlyph({
    super.key,
    required this.code,
    required this.isDay,
    this.size = 32,
  });

  final int? code;
  final bool isDay;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      weatherEmoji(code, isDay: isDay),
      style: TextStyle(
        fontSize: size,
        height: 1,
        shadows: [
          Shadow(
            color: context.colors.shadow,
            blurRadius: size * 0.18,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
    );
  }
}
