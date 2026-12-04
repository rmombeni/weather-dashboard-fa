import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import 'glass.dart';

class ClimateComparisonCard extends StatelessWidget {
  const ClimateComparisonCard({
    super.key,
    required this.bundle,
    required this.comparison,
    required this.fmt,
    required this.fa,
    this.loading = false,
  });

  final WeatherBundle bundle;
  final ClimateComparison? comparison;
  final Fmt fmt;
  final bool fa;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final comparison = this.comparison;
    if (comparison == null && !loading) return const SizedBox.shrink();
    final s = context.s;
    final p = context.colors;
    final days = bundle.daily.take(7).toList();
    final currentMax = _average(days.map((day) => day.tempMaxC));
    final delta = currentMax == null || comparison?.normalMaxC == null
        ? null
        : currentMax - comparison!.normalMaxC!;

    final deltaLabel = switch (delta) {
      null => s.t('climateUnavailable'),
      final value when value.abs() < 0.8 => s.t('climateNormal'),
      final value when value > 0 =>
        s
            .t('climateWarmer')
            .replaceAll('{value}', fmt.temp(value, decimals: 1)),
      final value =>
        s
            .t('climateCooler')
            .replaceAll('{value}', fmt.temp(value.abs(), decimals: 1)),
    };
    final deltaColor = delta == null
        ? p.ink3
        : delta.abs() < 0.8
        ? p.good
        : delta > 0
        ? p.warn
        : p.rain;

    return GlassCard(
      blur: 0,
      radius: 26,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.history_rounded, size: 20, color: p.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('climateTitle'),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s
                          .t('climateSubtitle')
                          .replaceAll(
                            '{years}',
                            (comparison?.years ?? 5).toString(),
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: p.ink3, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (loading)
            Row(
              children: const [
                Expanded(child: SkeletonBox(height: 58, radius: 16)),
                SizedBox(width: 8),
                Expanded(child: SkeletonBox(height: 58, radius: 16)),
                SizedBox(width: 8),
                Expanded(child: SkeletonBox(height: 58, radius: 16)),
              ],
            )
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: deltaColor.withAlpha(22),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: deltaColor.withAlpha(70)),
              ),
              child: Row(
                children: [
                  Icon(
                    delta == null
                        ? Icons.help_outline_rounded
                        : delta.abs() < 0.8
                        ? Icons.balance_rounded
                        : delta > 0
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    size: 18,
                    color: deltaColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      deltaLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: deltaColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ClimateMetric(
                    icon: Icons.arrow_upward_rounded,
                    label: s.t('climateHigh'),
                    value: fmt.temp(comparison?.normalMaxC),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ClimateMetric(
                    icon: Icons.arrow_downward_rounded,
                    label: s.t('climateLow'),
                    value: fmt.temp(comparison?.normalMinC),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ClimateMetric(
                    icon: Icons.umbrella_rounded,
                    label: s.t('climateRain'),
                    value: fmt.precip(comparison?.normalPrecipMm),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              s
                  .t('climateYears')
                  .replaceAll('{years}', (comparison?.years ?? 5).toString()),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: p.ink3),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClimateMetric extends StatelessWidget {
  const _ClimateMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: p.ink3),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

double? _average(Iterable<double?> values) {
  var sum = 0.0;
  var count = 0;
  for (final value in values) {
    if (value == null) continue;
    sum += value;
    count++;
  }
  return count == 0 ? null : sum / count;
}
