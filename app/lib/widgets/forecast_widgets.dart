import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../models/weather_source.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'charts.dart';
import 'glass.dart';
import 'weather_art.dart';

class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.hours,
    required this.fmt,
    required this.fa,
    this.onSeeAll,
  });

  final List<HourlyWeather> hours;
  final Fmt fmt;
  final bool fa;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    if (hours.isEmpty) return const SizedBox.shrink();
    return GlassCard(
      blur: 0,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.t('hourlyForecast'),
            subtitle: s.t('next24Hours'),
            actionLabel: s.t('seeAll'),
            onAction: onSeeAll,
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 4),
          ),
          SizedBox(
            height: 148,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                itemCount: hours.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return HourPill(
                    hour: hours[index],
                    fmt: fmt,
                    fa: fa,
                    highlighted: index == 0,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HourPill extends StatelessWidget {
  const HourPill({
    super.key,
    required this.hour,
    required this.fmt,
    required this.fa,
    this.highlighted = false,
  });

  final HourlyWeather hour;
  final Fmt fmt;
  final bool fa;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final fg = highlighted ? p.buttonInk : p.ink;
    final muted = highlighted ? p.buttonInk.withAlpha(190) : p.ink3;
    final probability = hour.precipProbability ?? 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: 74,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        gradient: highlighted ? AppGradients.accent(p) : null,
        color: highlighted ? null : p.glass,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: highlighted ? Colors.transparent : p.line),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: p.accent.withAlpha(80),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            highlighted ? s.t('now') : formatHour(hour.time, fa: fa),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: muted,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          WeatherGlyph(code: hour.weatherCode, isDay: hour.isDay, size: 28),
          Text(
            fmt.temp(hour.tempC, withUnit: false),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w700),
          ),
          SizedBox(
            height: 16,
            child: probability > 0
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.water_drop_rounded,
                        size: 10,
                        color: highlighted ? p.buttonInk : p.rain,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        fmt.percent(probability),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: muted, fontSize: 10),
                      ),
                    ],
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class DailyForecastCard extends StatelessWidget {
  const DailyForecastCard({
    super.key,
    required this.days,
    required this.fmt,
    required this.fa,
    this.onDayTap,
  });

  final List<DailyWeather> days;
  final Fmt fmt;
  final bool fa;
  final ValueChanged<DailyWeather>? onDayTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    if (days.isEmpty) return const SizedBox.shrink();
    final minValues = days
        .map((day) => day.tempMinC)
        .whereType<double>()
        .toList();
    final maxValues = days
        .map((day) => day.tempMaxC)
        .whereType<double>()
        .toList();
    final globalMin = minValues.isEmpty
        ? 0.0
        : minValues.reduce((a, b) => a < b ? a : b);
    final globalMax = maxValues.isEmpty
        ? 1.0
        : maxValues.reduce((a, b) => a > b ? a : b);
    final span = (globalMax - globalMin).abs() < 1
        ? 1.0
        : globalMax - globalMin;

    return GlassCard(
      blur: 0,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.t('weeklyForecast'),
            subtitle: s.t('next7Days'),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
          ),
          ...List.generate(days.length, (index) {
            final day = days[index];
            return DayRow(
              day: day,
              index: index,
              fmt: fmt,
              fa: fa,
              globalMin: globalMin,
              span: span,
              onTap: onDayTap == null ? null : () => onDayTap!(day),
              showDivider: index != days.length - 1,
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class DayRow extends StatelessWidget {
  const DayRow({
    super.key,
    required this.day,
    required this.index,
    required this.fmt,
    required this.fa,
    required this.globalMin,
    required this.span,
    this.onTap,
    this.showDivider = true,
  });

  final DailyWeather day;
  final int index;
  final Fmt fmt;
  final bool fa;
  final double globalMin;
  final double span;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final label = index == 0
        ? s.t('today')
        : index == 1
        ? s.t('tomorrow')
        : weekdayShort(day.date, fa);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: p.line))
              : null,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showCondition = constraints.maxWidth > 360;
            return Row(
              children: [
                SizedBox(
                  width: 62,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        formatDateShort(day.date, fa: fa),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: p.ink3, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                WeatherGlyph(code: day.weatherCode, isDay: true, size: 24),
                const SizedBox(width: 8),
                if (showCondition)
                  Expanded(
                    child: Text(
                      day.info.description(fa),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: p.ink2),
                    ),
                  )
                else
                  const Spacer(),
                if (day.precipProbabilityMax != null &&
                    day.precipProbabilityMax! > 0) ...[
                  Icon(Icons.water_drop_rounded, size: 11, color: p.rain),
                  const SizedBox(width: 2),
                  Text(
                    fmt.percent(day.precipProbabilityMax),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.rain, fontSize: 10),
                  ),
                  const SizedBox(width: 8),
                ],
                TempRangeBar(
                  minC: day.tempMinC,
                  maxC: day.tempMaxC,
                  globalMin: globalMin,
                  span: span,
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 36,
                  child: Text(
                    fmt.temp(day.tempMaxC, withUnit: false),
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    fmt.temp(day.tempMinC, withUnit: false),
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: p.ink3),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class TempRangeBar extends StatelessWidget {
  const TempRangeBar({
    super.key,
    required this.minC,
    required this.maxC,
    required this.globalMin,
    required this.span,
  });

  final double? minC;
  final double? maxC;
  final double globalMin;
  final double span;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    if (minC == null || maxC == null) {
      return SizedBox(width: 62, height: 6, child: ColoredBox(color: p.line));
    }
    final start = ((minC! - globalMin) / span).clamp(0.0, 1.0);
    final end = ((maxC! - globalMin) / span).clamp(0.0, 1.0);
    final width = (end - start).clamp(0.08, 1.0);
    return SizedBox(
      width: 62,
      height: 6,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: constraints.maxWidth * start,
                width: constraints.maxWidth * width,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [p.rain, p.sun, p.primary],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class DetailsGrid extends StatelessWidget {
  const DetailsGrid({
    super.key,
    required this.tiles,
    this.spacing = 10,
    this.columns = 2,
  });

  final List<Widget> tiles;
  final double spacing;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: tiles
              .map((tile) => SizedBox(width: width, height: 116, child: tile))
              .toList(),
        );
      },
    );
  }
}

class SunMoonCard extends StatelessWidget {
  const SunMoonCard({
    super.key,
    required this.day,
    required this.fa,
    this.compact = false,
  });

  final DailyWeather? day;
  final bool fa;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final moon = day?.moon;
    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_twilight_rounded, size: 18, color: p.sun),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.t('sunAndMoon'),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (moon != null)
                Text(moon.emoji, style: const TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 4),
          SunArc(
            sunrise: day?.sunrise,
            sunset: day?.sunset,
            now: DateTime.now(),
            fa: fa,
            height: compact ? 104 : 126,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.light_mode_rounded,
                  label: s.t('daylight'),
                  value: formatDuration(day?.daylightSeconds, fa: fa),
                  color: p.sun,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                  icon: Icons.wb_sunny_rounded,
                  label: s.t('sunshine'),
                  value: formatDuration(day?.sunshineSeconds, fa: fa),
                  color: p.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                  icon: Icons.nightlight_round,
                  label: s.t('moon'),
                  value: moon == null
                      ? '—'
                      : '${(moon.illumination * 100).round()}%',
                  color: p.moon,
                ),
              ),
            ],
          ),
          if (moon != null) ...[
            const SizedBox(height: 12),
            Divider(color: p.line, height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  moon.name(fa),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: p.ink2, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                Text(
                  '${(moon.illumination * 100).round()}% ${s.t('moonIllumination')}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class AirQualityCard extends StatelessWidget {
  const AirQualityCard({
    super.key,
    required this.air,
    required this.fa,
    required this.fmt,
    this.compact = false,
  });

  final AirQuality? air;
  final bool fa;
  final Fmt fmt;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final value = air?.europeanAqi ?? air?.usAqi;
    final info = aqiInfo(value, fa);
    final level = info.level < 0
        ? 0
        : info.level > 5
        ? 5
        : info.level;
    final gradient = AppGradients.aqi(p, level);
    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.air_rounded, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.t('airQuality'),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (value != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    info.label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (value == null)
            Text(
              s.t('airQualityUnavailable'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.ink3),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fmt.n(value),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w300,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    s.t('europeanAqi'),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3),
                  ),
                ),
                const Spacer(),
                if (air?.usAqi != null)
                  Text(
                    '${s.t('usAqi')}: ${fmt.n(air!.usAqi)}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: gradient),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (!compact)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Pollutant(
                    label: s.t('pm25'),
                    value: air?.pm25,
                    unit: 'µg/m³',
                    fmt: fmt,
                  ),
                  _Pollutant(
                    label: s.t('pm10'),
                    value: air?.pm10,
                    unit: 'µg/m³',
                    fmt: fmt,
                  ),
                  _Pollutant(
                    label: s.t('co'),
                    value: air?.co,
                    unit: 'µg/m³',
                    fmt: fmt,
                  ),
                  _Pollutant(
                    label: s.t('no2'),
                    value: air?.no2,
                    unit: 'µg/m³',
                    fmt: fmt,
                  ),
                  _Pollutant(
                    label: s.t('so2'),
                    value: air?.so2,
                    unit: 'µg/m³',
                    fmt: fmt,
                  ),
                  _Pollutant(
                    label: s.t('o3'),
                    value: air?.o3,
                    unit: 'µg/m³',
                    fmt: fmt,
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _Pollutant extends StatelessWidget {
  const _Pollutant({
    required this.label,
    required this.value,
    required this.unit,
    required this.fmt,
  });

  final String label;
  final double? value;
  final String unit;
  final Fmt fmt;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: p.glass,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: p.ink3, fontSize: 9),
          ),
          const SizedBox(height: 2),
          Text(
            value == null ? '—' : '${fmt.n(value, decimals: 1)} $unit',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: p.ink,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: p.glass,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(fontWeight: FontWeight.w700, fontSize: 10),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: p.ink3, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class AttributionText extends StatelessWidget {
  const AttributionText({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final controller = AppScope.of(context);
    final s = context.s;
    final source = controller.source.name(controller.fa);
    final airBy = controller.source.kind == WeatherSourceKind.wttr
        ? ' · ${s.t('airQualityBy')}'
        : '';
    return Padding(
      padding: padding,
      child: Text(
        '${s.t('dataBy')} $source$airBy · ${s.t('geocodingBy')}',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: p.ink3, height: 1.6),
      ),
    );
  }
}
