import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'glass.dart';

class ModernMetricGrid extends StatelessWidget {
  const ModernMetricGrid({super.key, required this.tiles, this.spacing = 8});

  final List<Widget> tiles;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560
            ? 4
            : constraints.maxWidth < 320
            ? 2
            : 3;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final tile in tiles)
              SizedBox(width: width, height: 104, child: tile),
          ],
        );
      },
    );
  }
}

class ModernMetricCard extends StatelessWidget {
  const ModernMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.visual,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Widget? visual;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return GlassCard(
      blur: 0,
      shadow: false,
      radius: 20,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Stack(
        children: [
          if (visual != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: Opacity(
                opacity: 0.35,
                child: SizedBox(width: 42, height: 42, child: visual!),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: p.accent2),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.ink2, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.ink3, fontSize: 11),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class MetricRing extends StatelessWidget {
  const MetricRing({super.key, required this.value, required this.color});

  final num value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: 1,
            strokeWidth: 6,
            color: p.line,
            strokeCap: StrokeCap.round,
          ),
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            strokeWidth: 6,
            color: color,
            strokeCap: StrokeCap.round,
          ),
        ],
      ),
    );
  }
}

class MetricCompass extends StatelessWidget {
  const MetricCompass({super.key, required this.degrees, this.color});

  final double? degrees;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.line, width: 2),
            ),
          ),
          Transform.rotate(
            angle: ((degrees ?? 0) * math.pi) / 180,
            child: Icon(
              Icons.navigation_rounded,
              size: 20,
              color: color ?? p.accent2,
            ),
          ),
        ],
      ),
    );
  }
}
