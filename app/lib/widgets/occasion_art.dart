import 'package:flutter/material.dart';

import '../models/occasion.dart';

class OccasionPalette {
  const OccasionPalette({
    required this.from,
    required this.to,
    required this.ink,
  });

  final Color from;
  final Color to;
  final Color ink;
}

OccasionPalette occasionPalette(OccasionTheme theme) {
  switch (theme) {
    case OccasionTheme.yalda:
      return const OccasionPalette(
        from: Color(0xFF6D0F28),
        to: Color(0xFFC2185B),
        ink: Colors.white,
      );
    case OccasionTheme.nowruz:
      return const OccasionPalette(
        from: Color(0xFF1B7A3D),
        to: Color(0xFF63C174),
        ink: Colors.white,
      );
    case OccasionTheme.spring:
      return const OccasionPalette(
        from: Color(0xFF2E7D32),
        to: Color(0xFF81C784),
        ink: Colors.white,
      );
    case OccasionTheme.fire:
      return const OccasionPalette(
        from: Color(0xFFBF360C),
        to: Color(0xFFFF7043),
        ink: Colors.white,
      );
    case OccasionTheme.mehregan:
      return const OccasionPalette(
        from: Color(0xFF8D5A00),
        to: Color(0xFFF5B301),
        ink: Color(0xFF2A1A00),
      );
    case OccasionTheme.national:
      return const OccasionPalette(
        from: Color(0xFF14532D),
        to: Color(0xFF2E9E5B),
        ink: Colors.white,
      );
    case OccasionTheme.mourning:
      return const OccasionPalette(
        from: Color(0xFF2B2230),
        to: Color(0xFF5A4A62),
        ink: Colors.white,
      );
    case OccasionTheme.celebration:
      return const OccasionPalette(
        from: Color(0xFF5B21B6),
        to: Color(0xFFA855F7),
        ink: Colors.white,
      );
    case OccasionTheme.general:
      return const OccasionPalette(
        from: Color(0xFF5B3FD1),
        to: Color(0xFF8B6CFF),
        ink: Colors.white,
      );
  }
}

class OccasionArt extends StatelessWidget {
  const OccasionArt({
    super.key,
    required this.theme,
    this.size = 56,
    this.plain = false,
  });

  final OccasionTheme theme;
  final double size;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final palette = occasionPalette(theme);
    if (plain) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: _symbol(palette)),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.from, palette.to],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: palette.to.withAlpha(80),
            blurRadius: size * 0.32,
            offset: Offset(0, size * 0.14),
          ),
        ],
      ),
      child: Center(child: _symbol(palette)),
    );
  }

  Widget _symbol(OccasionPalette palette) {
    if (theme == OccasionTheme.yalda) {
      return SizedBox(
        width: size * 0.66,
        height: size * 0.66,
        child: const CustomPaint(painter: _PomegranatePainter()),
      );
    }
    return Icon(_iconFor(theme), color: palette.ink, size: size * 0.5);
  }

  static IconData _iconFor(OccasionTheme theme) {
    switch (theme) {
      case OccasionTheme.nowruz:
        return Icons.local_florist_rounded;
      case OccasionTheme.spring:
        return Icons.park_rounded;
      case OccasionTheme.fire:
        return Icons.local_fire_department_rounded;
      case OccasionTheme.mehregan:
        return Icons.spa_rounded;
      case OccasionTheme.national:
        return Icons.flag_rounded;
      case OccasionTheme.mourning:
        return Icons.nightlight_round;
      case OccasionTheme.celebration:
        return Icons.celebration_rounded;
      case OccasionTheme.yalda:
        return Icons.nightlight_round;
      case OccasionTheme.general:
        return Icons.event_available_rounded;
    }
  }
}

class _PomegranatePainter extends CustomPainter {
  const _PomegranatePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyRect = Rect.fromCircle(
      center: Offset(w * 0.5, h * 0.6),
      radius: w * 0.36,
    );

    final bodyPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.4),
        radius: 0.95,
        colors: [Color(0xFFFF8A80), Color(0xFFD32F2F), Color(0xFF7B0F1E)],
        stops: [0, 0.55, 1],
      ).createShader(bodyRect);
    canvas.drawCircle(bodyRect.center, bodyRect.width / 2, bodyPaint);

    final crownPaint = Paint()..color = const Color(0xFFFFE0B2);
    final crown = Path()
      ..moveTo(w * 0.41, h * 0.3)
      ..lineTo(w * 0.45, h * 0.13)
      ..lineTo(w * 0.5, h * 0.28)
      ..lineTo(w * 0.55, h * 0.12)
      ..lineTo(w * 0.59, h * 0.3)
      ..close();
    canvas.drawPath(crown, crownPaint);

    canvas.drawCircle(
      Offset(w * 0.39, h * 0.53),
      w * 0.075,
      Paint()..color = Colors.white.withAlpha(130),
    );
  }

  @override
  bool shouldRepaint(covariant _PomegranatePainter oldDelegate) => false;
}
