import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';

class TemperatureChart extends StatelessWidget {
  const TemperatureChart({
    super.key,
    required this.hours,
    required this.fmt,
    required this.fa,
    this.height = 190,
  });

  final List<HourlyWeather> hours;
  final Fmt fmt;
  final bool fa;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final points = hours.where((h) => h.tempC != null).toList();
    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('—', style: TextStyle(color: p.ink3)),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TempPainter(hours: points, fmt: fmt, fa: fa, palette: p),
      ),
    );
  }
}

class _TempPainter extends CustomPainter {
  _TempPainter({
    required this.hours,
    required this.fmt,
    required this.fa,
    required this.palette,
  });

  final List<HourlyWeather> hours;
  final Fmt fmt;
  final bool fa;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0;
    const right = 8.0;
    const top = 22.0;
    const bottom = 28.0;
    final chartWidth = math.max(1.0, size.width - left - right);
    final chartHeight = math.max(1.0, size.height - top - bottom);

    final values = hours.map((h) => h.tempC!).toList();
    var min = values.reduce(math.min);
    var max = values.reduce(math.max);
    if ((max - min).abs() < 1) {
      max += 1;
      min -= 1;
    }
    final range = max - min;

    final gridPaint = Paint()
      ..color = palette.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = top + chartHeight * i / 2;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = left + chartWidth * i / (values.length - 1);
      final y = top + chartHeight * (1 - (values[i] - min) / range);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, top + chartHeight)
      ..lineTo(points.first.dx, top + chartHeight)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.accent.withAlpha(90), palette.accent.withAlpha(0)],
        ).createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      canvas.drawCircle(point, 4.2, Paint()..color = palette.surface);
      canvas.drawCircle(point, 2.6, Paint()..color = palette.accent);
    }

    final labelStyle = TextStyle(
      color: palette.ink3,
      fontSize: 10,
      fontFamily: 'Vazirmatn',
      fontWeight: FontWeight.w500,
    );
    final maxLabel = TextPainter(
      text: TextSpan(text: fmt.temp(max, withUnit: false), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    maxLabel.paint(canvas, const Offset(left, 2));

    final minLabel = TextPainter(
      text: TextSpan(text: fmt.temp(min, withUnit: false), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    minLabel.paint(
      canvas,
      Offset(left, size.height - bottom - minLabel.height - 2),
    );

    final step = math.max(1, (hours.length / 6).ceil());
    for (var i = 0; i < hours.length; i += step) {
      final x = left + chartWidth * i / (hours.length - 1);
      final label = TextPainter(
        text: TextSpan(
          text: formatHour(hours[i].time, fa: fa),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(
          (x - label.width / 2).clamp(0, size.width - label.width),
          size.height - bottom + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_TempPainter oldDelegate) =>
      oldDelegate.hours != hours ||
      oldDelegate.palette != palette ||
      oldDelegate.fmt.fa != fmt.fa ||
      oldDelegate.fmt.metric != fmt.metric;
}

class PrecipitationChart extends StatelessWidget {
  const PrecipitationChart({
    super.key,
    required this.hours,
    required this.fa,
    this.height = 150,
  });

  final List<HourlyWeather> hours;
  final bool fa;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    if (hours.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('—', style: TextStyle(color: p.ink3)),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _PrecipPainter(hours: hours, fa: fa, palette: p),
      ),
    );
  }
}

class _PrecipPainter extends CustomPainter {
  _PrecipPainter({
    required this.hours,
    required this.fa,
    required this.palette,
  });

  final List<HourlyWeather> hours;
  final bool fa;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 6.0;
    const right = 6.0;
    const top = 12.0;
    const bottom = 26.0;
    final chartWidth = math.max(1.0, size.width - left - right);
    final chartHeight = math.max(1.0, size.height - top - bottom);
    final n = hours.length;
    final slot = chartWidth / n;
    final barWidth = math.max(2.0, slot * 0.55);

    final baseline = Paint()
      ..color = palette.line
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(left, top + chartHeight),
      Offset(size.width - right, top + chartHeight),
      baseline,
    );

    final labelStyle = TextStyle(
      color: palette.ink3,
      fontSize: 10,
      fontFamily: 'Vazirmatn',
      fontWeight: FontWeight.w500,
    );

    for (var i = 0; i < n; i++) {
      final probability = (hours[i].precipProbability ?? 0).clamp(0, 100);
      final value = probability / 100;
      final barHeight = math.max(2.0, chartHeight * value);
      final x = left + slot * i + (slot - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top + chartHeight - barHeight, barWidth, barHeight),
        const Radius.circular(999),
      );
      final color = Color.lerp(
        palette.accent.withAlpha(90),
        palette.rain,
        value,
      )!;
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [color.withAlpha(150), color],
          ).createShader(rect.outerRect),
      );
    }

    final step = math.max(1, (n / 6).ceil());
    for (var i = 0; i < n; i += step) {
      final x = left + slot * i + slot / 2;
      final label = TextPainter(
        text: TextSpan(
          text: formatHour(hours[i].time, fa: fa),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(
          (x - label.width / 2).clamp(0, size.width - label.width),
          size.height - bottom + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_PrecipPainter oldDelegate) =>
      oldDelegate.hours != hours || oldDelegate.palette != palette;
}

class SunArc extends StatelessWidget {
  const SunArc({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.now,
    required this.fa,
    this.height = 130,
  });

  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime now;
  final bool fa;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SunArcPainter(
          sunrise: sunrise,
          sunset: sunset,
          now: now,
          palette: p,
          fa: fa,
        ),
      ),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  _SunArcPainter({
    required this.sunrise,
    required this.sunset,
    required this.now,
    required this.palette,
    required this.fa,
  });

  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime now;
  final AppPalette palette;
  final bool fa;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(18, 14, size.width - 36, size.height * 1.15);
    final arcPaint = Paint()
      ..color = palette.lineStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, arcPaint);

    final rise = sunrise;
    final set = sunset;
    if (rise == null || set == null || set.isBefore(rise)) return;

    final total = set.difference(rise).inSeconds;
    if (total <= 0) return;
    final elapsed = now.difference(rise).inSeconds;
    final progress = (elapsed / total).clamp(0.0, 1.0);
    final angle = math.pi + math.pi * progress;
    final center = rect.center;
    final radiusX = rect.width / 2;
    final radiusY = rect.height;
    final sun = Offset(
      center.dx + math.cos(angle) * radiusX,
      center.dy + math.sin(angle) * radiusY,
    );

    final progressRect = Rect.fromCenter(
      center: center,
      width: rect.width,
      height: rect.height,
    );
    canvas.drawArc(
      progressRect,
      math.pi,
      math.pi * progress,
      false,
      Paint()
        ..shader = LinearGradient(colors: [palette.sun, palette.primary])
            .createShader(progressRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(sun, 13, Paint()..color = palette.sun.withAlpha(55));
    canvas.drawCircle(sun, 7, Paint()..color = palette.sun);
    canvas.drawCircle(
      sun,
      7,
      Paint()
        ..color = Colors.white.withAlpha(180)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final labelStyle = TextStyle(
      color: palette.ink3,
      fontSize: 11,
      fontFamily: 'Vazirmatn',
      fontWeight: FontWeight.w500,
    );
    final riseLabel = TextPainter(
      text: TextSpan(
        text: formatTime(rise, fa: fa),
        style: labelStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    riseLabel.paint(canvas, Offset(8, size.height - 18));

    final setLabel = TextPainter(
      text: TextSpan(
        text: formatTime(set, fa: fa),
        style: labelStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    setLabel.paint(
      canvas,
      Offset(size.width - setLabel.width - 8, size.height - 18),
    );
  }

  @override
  bool shouldRepaint(_SunArcPainter oldDelegate) =>
      oldDelegate.now != now ||
      oldDelegate.sunrise != sunrise ||
      oldDelegate.sunset != sunset ||
      oldDelegate.palette != palette;
}

class WeeklyTrendChart extends StatelessWidget {
  const WeeklyTrendChart({
    super.key,
    required this.days,
    required this.fmt,
    required this.fa,
    this.height = 190,
  });

  final List<DailyWeather> days;
  final Fmt fmt;
  final bool fa;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final points = days.where((d) => d.tempMaxC != null).toList();
    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('—', style: TextStyle(color: p.ink3)),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(constraints.maxWidth, points.length * 58.0);
        return InteractiveViewer(
          constrained: false,
          minScale: 1,
          maxScale: 3,
          panAxis: PanAxis.horizontal,
          boundaryMargin: const EdgeInsets.symmetric(horizontal: 18),
          child: SizedBox(
            width: width,
            height: height,
            child: CustomPaint(
              painter: _WeeklyPainter(
                days: points,
                fmt: fmt,
                fa: fa,
                palette: p,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeeklyPainter extends CustomPainter {
  _WeeklyPainter({
    required this.days,
    required this.fmt,
    required this.fa,
    required this.palette,
  });

  final List<DailyWeather> days;
  final Fmt fmt;
  final bool fa;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 26.0;
    const right = 10.0;
    const top = 22.0;
    const bottom = 28.0;
    final chartWidth = math.max(1.0, size.width - left - right);
    final chartHeight = math.max(1.0, size.height - top - bottom);
    final values = <double>[
      for (final day in days) ...[
        if (day.tempMaxC != null) day.tempMaxC!,
        if (day.tempMinC != null) day.tempMinC!,
      ],
    ];
    var min = values.reduce(math.min);
    var max = values.reduce(math.max);
    if ((max - min).abs() < 1) {
      max += 1;
      min -= 1;
    }
    final range = max - min;
    final slot = chartWidth / days.length;

    final gridPaint = Paint()
      ..color = palette.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = top + chartHeight * i / 2;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    Offset pointFor(double value, int index) {
      final x = left + slot * index + slot / 2;
      final y = top + chartHeight * (1 - (value - min) / range);
      return Offset(x, y);
    }

    final maxPoints = <Offset?>[
      for (var i = 0; i < days.length; i++)
        days[i].tempMaxC == null ? null : pointFor(days[i].tempMaxC!, i),
    ];
    final minPoints = <Offset?>[
      for (var i = 0; i < days.length; i++)
        days[i].tempMinC == null ? null : pointFor(days[i].tempMinC!, i),
    ];

    final maxPath = _smoothPath(maxPoints);
    final minPath = _smoothPath(minPoints);
    if (maxPath == null || minPath == null) return;

    final band = Path.from(maxPath);
    final minReversed = minPoints.whereType<Offset>().toList().reversed;
    band.lineTo(minReversed.first.dx, minReversed.first.dy);
    for (final point in minReversed.skip(1)) {
      band.lineTo(point.dx, point.dy);
    }
    band.close();

    canvas.drawPath(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.accent.withAlpha(52), palette.accent.withAlpha(8)],
        ).createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight)),
    );
    canvas.drawPath(
      maxPath,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      minPath,
      Paint()
        ..color = palette.rain
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (final point in maxPoints.whereType<Offset>()) {
      canvas.drawCircle(point, 3.8, Paint()..color = palette.surface);
      canvas.drawCircle(point, 2.4, Paint()..color = palette.accent);
    }
    for (final point in minPoints.whereType<Offset>()) {
      canvas.drawCircle(point, 3.4, Paint()..color = palette.surface);
      canvas.drawCircle(point, 2.1, Paint()..color = palette.rain);
    }

    final labelStyle = TextStyle(
      color: palette.ink3,
      fontSize: 9.5,
      fontFamily: 'Vazirmatn',
      fontWeight: FontWeight.w600,
    );
    for (var i = 0; i < days.length; i++) {
      final x = left + slot * i + slot / 2;
      final label = TextPainter(
        text: TextSpan(
          text: formatDateShort(days[i].date, fa: fa),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(
          (x - label.width / 2).clamp(0, size.width - label.width),
          size.height - bottom + 8,
        ),
      );
    }

    final maxLabel = TextPainter(
      text: TextSpan(text: fmt.temp(max, withUnit: false), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    maxLabel.paint(canvas, const Offset(2, top - 13));
    final minLabel = TextPainter(
      text: TextSpan(text: fmt.temp(min, withUnit: false), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    minLabel.paint(canvas, Offset(2, top + chartHeight - minLabel.height + 2));
  }

  Path? _smoothPath(List<Offset?> points) {
    final visible = <Offset>[];
    for (final point in points) {
      if (point != null) visible.add(point);
    }
    if (visible.length < 2) return null;
    final path = Path()..moveTo(visible.first.dx, visible.first.dy);
    for (var i = 0; i < visible.length - 1; i++) {
      final p0 = visible[i];
      final p1 = visible[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(_WeeklyPainter oldDelegate) =>
      oldDelegate.days != days ||
      oldDelegate.palette != palette ||
      oldDelegate.fmt.fa != fmt.fa ||
      oldDelegate.fmt.metric != fmt.metric;
}
