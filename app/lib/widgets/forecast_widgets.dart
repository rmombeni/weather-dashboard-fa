import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import '../utils/sun.dart';
import 'charts.dart';
import 'glass.dart';
import 'weather_art.dart';

class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.hours,
    required this.fmt,
    required this.fa,
    this.subtitle,
    this.highlightFirst = true,
    this.onSeeAll,
  });

  final List<HourlyWeather> hours;
  final Fmt fmt;
  final bool fa;
  final String? subtitle;
  final bool highlightFirst;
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
            subtitle: subtitle ?? s.t('next24Hours'),
            actionLabel: s.t('seeAll'),
            onAction: onSeeAll,
            dense: true,
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 0),
          ),
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              itemCount: hours.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return HourPill(
                  hour: hours[index],
                  fmt: fmt,
                  fa: fa,
                  highlighted: highlightFirst && index == 0,
                );
              },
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
    final muted = highlighted ? p.buttonInk.withAlpha(200) : p.ink3;
    final probability = hour.precipProbability ?? 0;
    final factor = (probability / 100).clamp(0.04, 1.0).toDouble();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: 66,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        gradient: highlighted ? AppGradients.accent(p) : null,
        color: highlighted ? null : p.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: highlighted ? Colors.transparent : p.line),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: p.accent.withAlpha(70),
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
            fmt.temp(hour.tempC, withUnit: false),
            style: TextStyle(
              color: fg,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          WeatherGlyph(code: hour.weatherCode, isDay: hour.isDay, size: 28),
          SizedBox(
            width: 14,
            height: 60,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: highlighted ? Colors.white.withAlpha(64) : p.line,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      widthFactor: 1,
                      heightFactor: factor,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: highlighted ? Colors.white : null,
                          gradient: highlighted
                              ? null
                              : LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [p.good, p.rain],
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            fmt.percent(probability),
            style: TextStyle(
              color: highlighted ? p.buttonInk : p.rain,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            highlighted ? s.t('now') : formatHour(hour.time, fa: fa),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            ),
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
            dense: true,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: p.line))
              : null,
        ),
        child: Row(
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
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    formatDateShort(day.date, fa: fa),
                    style: TextStyle(color: p.ink2, fontSize: 11),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 28,
              child: Center(
                child: WeatherGlyph(
                  code: day.weatherCode,
                  isDay: true,
                  size: 22,
                ),
              ),
            ),
            SizedBox(
              width: 42,
              child: day.precipProbabilityMax == null
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.water_drop_rounded, size: 10, color: p.rain),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            fmt.percent(day.precipProbabilityMax),
                            maxLines: 1,
                            style: TextStyle(
                              color: p.rain,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            SizedBox(
              width: 28,
              child: Text(
                fmt.temp(day.tempMinC, withUnit: false),
                textAlign: TextAlign.center,
                style: TextStyle(color: p.ink2, fontSize: 13),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: TempRangeBar(
                minC: day.tempMinC,
                maxC: day.tempMaxC,
                globalMin: globalMin,
                span: span,
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 30,
              child: Text(
                fmt.temp(day.tempMaxC, withUnit: false),
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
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
    this.width = double.infinity,
  });

  final double? minC;
  final double? maxC;
  final double globalMin;
  final double span;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    if (minC == null || maxC == null) {
      return SizedBox(
        width: width,
        height: 6,
        child: ColoredBox(color: p.line),
      );
    }
    final start = ((minC! - globalMin) / span).clamp(0.0, 1.0);
    final end = ((maxC! - globalMin) / span).clamp(0.0, 1.0);
    final barWidth = (end - start).clamp(0.08, 1.0);
    return SizedBox(
      width: width,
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
                width: constraints.maxWidth * barWidth,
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
    this.location,
    this.utcOffsetSeconds = 0,
  });

  final DailyWeather? day;
  final bool fa;
  final bool compact;
  final GeoLocation? location;
  final int utcOffsetSeconds;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final moon = day?.moon;
    final sun = (day == null || location == null)
        ? null
        : computeSunTimes(
            date: day!.date,
            latitude: location!.latitude,
            longitude: location!.longitude,
            utcOffsetSeconds: utcOffsetSeconds,
          );
    final moonValue = moon == null
        ? '—'
        : '${formatNumber((moon.illumination * 100).round(), fa: fa)}${fa ? '٪' : '%'} ${s.t('moon')}';
    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.t('sunAndMoon'),
            dense: true,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 4),
          SunArc(
            sunrise: day?.sunrise,
            sunset: day?.sunset,
            now: DateTime.now(),
            fa: fa,
            height: compact ? 104 : 118,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: s.t('daylight'),
                  value: formatDuration(day?.daylightSeconds, fa: fa),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                  label: s.t('sunshine'),
                  value: formatDuration(day?.sunshineSeconds, fa: fa),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                  label: moon?.name(fa) ?? s.t('moon'),
                  value: moonValue,
                ),
              ),
            ],
          ),
          if (sun != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: s.t('civilTwilight'),
                    value: _twilight(sun.civilDawn, sun.civilDusk, fa),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    label: s.t('nauticalTwilight'),
                    value: _twilight(sun.nauticalDawn, sun.nauticalDusk, fa),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    label: s.t('astronomicalTwilight'),
                    value: _twilight(
                      sun.astronomicalDawn,
                      sun.astronomicalDusk,
                      fa,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _twilight(DateTime? dawn, DateTime? dusk, bool fa) {
  if (dawn == null || dusk == null) return '—';
  return '${formatTime(dawn, fa: fa)} – ${formatTime(dusk, fa: fa)}';
}

class AirQualityCard extends StatelessWidget {
  const AirQualityCard({
    super.key,
    required this.air,
    required this.fa,
    required this.fmt,
    this.compact = false,
    this.now,
  });

  final AirQuality? air;
  final bool fa;
  final Fmt fmt;
  final bool compact;
  final DateTime? now;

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
            if ((air?.hours.isNotEmpty ?? false)) ...[
              const SizedBox(height: 14),
              Text(
                s.t('hourlyAirQuality'),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.ink3, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _AqiHourStrip(hours: air!.hours, fa: fa, fmt: fmt, now: now),
            ],
          ],
        ],
      ),
    );
  }
}

class _AqiHourStrip extends StatelessWidget {
  const _AqiHourStrip({
    required this.hours,
    required this.fa,
    required this.fmt,
    this.now,
  });

  final List<AirQualityHour> hours;
  final bool fa;
  final Fmt fmt;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final start = now ?? DateTime.now();
    final visible = hours
        .where(
          (h) => !h.time.isBefore(
            DateTime(start.year, start.month, start.day, start.hour),
          ),
        )
        .take(24)
        .toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: visible.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final hour = visible[index];
          final value = hour.aqi;
          final info = aqiInfo(value, fa);
          final fraction = value == null
              ? 0.08
              : ((value / 150).clamp(0.08, 1.0)).toDouble();
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                value == null ? '—' : fmt.n(value),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: p.ink2,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 14,
                height: 34 * fraction,
                decoration: BoxDecoration(
                  gradient: AppGradients.aqi(
                    p,
                    info.level < 0 ? 0 : (info.level > 5 ? 5 : info.level),
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatHour(hour.time, fa: fa),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.ink3, fontSize: 8),
              ),
            ],
          );
        },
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
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.ink2, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
