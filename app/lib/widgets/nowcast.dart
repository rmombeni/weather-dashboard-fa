import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'glass.dart';

class NowcastCard extends StatelessWidget {
  const NowcastCard({
    super.key,
    required this.bundle,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final items = bundle.next2Hours;
    if (items.isEmpty) return const SizedBox.shrink();

    final s = context.s;
    final p = context.colors;
    final maxValue = items
        .map((item) => item.totalMm)
        .reduce((a, b) => math.max(a, b));
    final wet = items.where((item) => item.totalMm > 0.01).toList();
    final summary = _summary(s, items);

    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.radar_rounded, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.t('nowcastTitle'),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (wet.isNotEmpty)
                AppPill(
                  label: s.t('precipitation'),
                  icon: Icons.water_drop_rounded,
                  color: p.rain,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            summary,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: p.ink2, height: 1.6),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 62,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height:
                                4 +
                                34 *
                                    (maxValue <= 0
                                        ? 0
                                        : (items[i].totalMm / maxValue).clamp(
                                            0.0,
                                            1.0,
                                          )),
                            decoration: BoxDecoration(
                              color: items[i].totalMm > 0.01
                                  ? p.rain
                                  : p.ink3.withAlpha(50),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatHour(items[i].time, fa: fa),
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: p.ink3, fontSize: 7),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _summary(S s, List<MinutelyWeather> items) {
    final currentlyWet = items.first.totalMm > 0.01;
    if (currentlyWet) {
      final dryIndex = items.indexWhere((item) => item.totalMm <= 0.01);
      if (dryIndex > 0) {
        return s.t('nowcastEnding').replaceAll('{n}', fmt.n(dryIndex * 15));
      }
      return s.t('nowcastRaining');
    }
    final wetIndex = items.indexWhere((item) => item.totalMm > 0.01);
    if (wetIndex > 0) {
      return s.t('nowcastStarting').replaceAll('{n}', fmt.n(wetIndex * 15));
    }
    return s.t('nowcastDry');
  }
}
