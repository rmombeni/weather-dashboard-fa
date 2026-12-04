import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/links.dart';
import '../services/weather_summary.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'charts.dart';
import 'common.dart';
import 'forecast_widgets.dart';
import 'glass.dart';
import 'weather_art.dart';

Future<void> showCurrentDetails(
  BuildContext context, {
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
}) {
  return showAppSheet<void>(
    context,
    child: _CurrentDetailsSheet(bundle: bundle, fmt: fmt, fa: fa),
  );
}

class _CurrentDetailsSheet extends StatelessWidget {
  const _CurrentDetailsSheet({
    required this.bundle,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final current = bundle.current;
    final today = bundle.today;
    final air = bundle.airQuality;
    final aqiValue = air?.europeanAqi ?? air?.usAqi;
    final aqi = aqiInfo(aqiValue, fa);
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        SheetHeader(
          title: bundle.location.name(fa),
          subtitle:
              '${formatDate(today?.date ?? current.time, fa: fa, withWeekday: true, withYear: true)} · ${bundle.timezoneAbbreviation}',
          trailing: _WeatherActions(bundle: bundle, fmt: fmt, fa: fa),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailsGrid(
                tiles: [
                  MetricTile(
                    label: s.t('temperature'),
                    value: fmt.temp(current.tempC),
                    icon: Icons.thermostat_rounded,
                    color: p(context).primary,
                  ),
                  MetricTile(
                    label: s.t('feelsLike'),
                    value: fmt.temp(current.feelsLikeC),
                    icon: Icons.emoji_emotions_outlined,
                    color: p(context).accent,
                  ),
                  MetricTile(
                    label: s.t('humidity'),
                    value: fmt.percent(current.humidity),
                    icon: Icons.water_drop_rounded,
                    color: p(context).rain,
                  ),
                  MetricTile(
                    label: s.t('wind'),
                    value: fmt.wind(current.windSpeedKmh),
                    subtitle: windDirection(current.windDirectionDeg, fa),
                    icon: Icons.air_rounded,
                    color: p(context).accent2,
                  ),
                  MetricTile(
                    label: s.t('windGust'),
                    value: fmt.wind(current.windGustKmh),
                    icon: Icons.storm_rounded,
                    color: p(context).warn,
                  ),
                  MetricTile(
                    label: s.t('pressure'),
                    value: fmt.pressure(current.pressureHpa),
                    icon: Icons.compress_rounded,
                    color: p(context).moon,
                  ),
                  MetricTile(
                    label: s.t('visibility'),
                    value: fmt.visibility(current.visibilityKm),
                    icon: Icons.visibility_rounded,
                    color: p(context).cloud,
                  ),
                  MetricTile(
                    label: s.t('cloudCover'),
                    value: fmt.percent(current.cloudCover),
                    icon: Icons.cloud_rounded,
                    color: p(context).cloud,
                  ),
                  MetricTile(
                    label: s.t('precipitation'),
                    value: fmt.precip(current.precipitationMm),
                    icon: Icons.umbrella_rounded,
                    color: p(context).rain,
                  ),
                  MetricTile(
                    label: s.t('uvIndex'),
                    value: fmt.n(current.uvIndex, decimals: 1),
                    subtitle: uvInfo(current.uvIndex, fa).label,
                    icon: Icons.wb_sunny_rounded,
                    color: p(context).sun,
                  ),
                  MetricTile(
                    label: s.t('dewPoint'),
                    value: fmt.temp(current.dewPointC),
                    icon: Icons.grain_rounded,
                    color: p(context).rain,
                  ),
                  MetricTile(
                    label: s.t('airQuality'),
                    value: fmt.aqi(aqiValue),
                    subtitle: aqi.label,
                    icon: Icons.air_rounded,
                    color: p(context).good,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SunMoonCard(
                day: today,
                fa: fa,
                location: bundle.location,
                utcOffsetSeconds: bundle.utcOffsetSeconds,
              ),
              const SizedBox(height: 14),
              AirQualityCard(
                air: air,
                fa: fa,
                fmt: fmt,
                now: bundle.current.time,
              ),
              const SizedBox(height: 14),
              _AllCurrentValues(bundle: bundle, fmt: fmt, fa: fa),
            ],
          ),
        ),
      ],
    );
  }

  AppPalette p(BuildContext context) => context.colors;
}

class _AllCurrentValues extends StatelessWidget {
  const _AllCurrentValues({
    required this.bundle,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    final c = bundle.current;
    final air = bundle.airQuality;
    final loc = bundle.location;
    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.list_alt_rounded, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Text(
                s.t('allValues'),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InfoRow(
            label: s.t('localTime'),
            value: formatTime(c.time, fa: fa),
            icon: Icons.schedule_rounded,
          ),
          InfoRow(
            label: s.t('isDay'),
            value: c.isDay ? s.t('isDay') : s.t('isNight'),
            icon: Icons.wb_twilight_rounded,
          ),
          InfoRow(
            label: s.t('rain'),
            value: fmt.precip(c.rainMm),
            icon: Icons.water_drop_rounded,
          ),
          InfoRow(
            label: s.t('showers'),
            value: fmt.precip(c.showersMm),
            icon: Icons.grain_rounded,
          ),
          InfoRow(
            label: s.t('snow'),
            value: fmt.snow(c.snowfallCm),
            icon: Icons.ac_unit_rounded,
          ),
          InfoRow(
            label: s.t('surfacePressure'),
            value: fmt.pressure(c.surfacePressureHpa),
            icon: Icons.compress_rounded,
          ),
          InfoRow(
            label: s.t('windDirection'),
            value: windDirection(c.windDirectionDeg, fa),
            icon: Icons.explore_rounded,
          ),
          InfoRow(
            label: s.t('coordinates'),
            value: fmt.coordinates(loc.latitude, loc.longitude),
            icon: Icons.my_location_rounded,
          ),
          InfoRow(
            label: s.t('timezone'),
            value: bundle.timezone,
            icon: Icons.public_rounded,
          ),
          InfoRow(
            label: s.t('utcOffset'),
            value: formatUtcOffset(bundle.utcOffsetSeconds, fa: fa),
            icon: Icons.schedule_rounded,
          ),
          InfoRow(
            label: s.t('elevation'),
            value: fmt.elevation(bundle.elevation),
            icon: Icons.terrain_rounded,
          ),
          InfoRow(
            label: s.t('population'),
            value: fmt.population(loc.population),
            icon: Icons.people_alt_rounded,
            divider: false,
          ),
          if (air != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.air_rounded, size: 18, color: p.good),
                const SizedBox(width: 8),
                Text(
                  s.t('airQuality'),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            InfoRow(
              label: s.t('europeanAqi'),
              value: fmt.aqi(air.europeanAqi),
              icon: Icons.eco_rounded,
            ),
            InfoRow(
              label: s.t('usAqi'),
              value: fmt.aqi(air.usAqi),
              icon: Icons.flag_rounded,
            ),
            InfoRow(
              label: s.t('pm25'),
              value: air.pm25 == null
                  ? '—'
                  : '${fmt.n(air.pm25, decimals: 1)} µg/m³',
              icon: Icons.blur_on_rounded,
            ),
            InfoRow(
              label: s.t('pm10'),
              value: air.pm10 == null
                  ? '—'
                  : '${fmt.n(air.pm10, decimals: 1)} µg/m³',
              icon: Icons.blur_on_rounded,
            ),
            InfoRow(
              label: s.t('co'),
              value: air.co == null
                  ? '—'
                  : '${fmt.n(air.co, decimals: 1)} µg/m³',
              icon: Icons.science_rounded,
            ),
            InfoRow(
              label: s.t('no2'),
              value: air.no2 == null
                  ? '—'
                  : '${fmt.n(air.no2, decimals: 1)} µg/m³',
              icon: Icons.science_rounded,
            ),
            InfoRow(
              label: s.t('so2'),
              value: air.so2 == null
                  ? '—'
                  : '${fmt.n(air.so2, decimals: 1)} µg/m³',
              icon: Icons.science_rounded,
            ),
            InfoRow(
              label: s.t('o3'),
              value: air.o3 == null
                  ? '—'
                  : '${fmt.n(air.o3, decimals: 1)} µg/m³',
              icon: Icons.science_rounded,
              divider: false,
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showDayDetails(
  BuildContext context, {
  required WeatherBundle bundle,
  required DailyWeather day,
  required Fmt fmt,
  required bool fa,
}) {
  return showAppSheet<void>(
    context,
    child: _DayDetailsSheet(bundle: bundle, day: day, fmt: fmt, fa: fa),
  );
}

class _DayDetailsSheet extends StatelessWidget {
  const _DayDetailsSheet({
    required this.bundle,
    required this.day,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final DailyWeather day;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final hours = bundle.hoursForDay(day);
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        SheetHeader(
          title: formatDate(
            day.date,
            fa: fa,
            withWeekday: true,
            withYear: true,
          ),
          subtitle: day.info.description(fa),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                blur: 0,
                padding: EdgeInsets.zero,
                borderColor: p.heroMuted.withAlpha(40),
                gradient: AppGradients.hero(p),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              day.info.description(fa),
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: p.heroInk,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${s.t('high')} ${fmt.temp(day.tempMaxC)} · ${s.t('low')} ${fmt.temp(day.tempMinC)}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: p.heroMuted),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${s.t('feelsLike')} ${fmt.temp(day.feelsMaxC)} / ${fmt.temp(day.feelsMinC)}',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: p.heroMuted),
                            ),
                            if (day.precipProbabilityMax != null) ...[
                              const SizedBox(height: 8),
                              AppPill(
                                icon: Icons.water_drop_rounded,
                                label:
                                    '${fmt.percent(day.precipProbabilityMax)} ${s.t('chance')}',
                                color: p.heroInk,
                                background: p.heroInk.withAlpha(24),
                              ),
                            ],
                          ],
                        ),
                      ),
                      WeatherArt(code: day.weatherCode, isDay: true, size: 108),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SunMoonCard(
                day: day,
                fa: fa,
                location: bundle.location,
                utcOffsetSeconds: bundle.utcOffsetSeconds,
              ),
              const SizedBox(height: 14),
              if (hours.isNotEmpty) ...[
                _SectionTitle(
                  icon: Icons.show_chart_rounded,
                  title: s.t('temperature'),
                  subtitle: s.t('hourlyForecast'),
                ),
                const SizedBox(height: 8),
                GlassCard(
                  blur: 0,
                  padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
                  child: TemperatureChart(
                    hours: hours,
                    fmt: fmt,
                    fa: fa,
                    height: 190,
                  ),
                ),
                const SizedBox(height: 14),
                _SectionTitle(
                  icon: Icons.water_drop_rounded,
                  title: s.t('precipitationProbability'),
                  subtitle: s.t('hourlyForecast'),
                ),
                const SizedBox(height: 8),
                GlassCard(
                  blur: 0,
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                  child: PrecipitationChart(hours: hours, fa: fa, height: 150),
                ),
              ],
              const SizedBox(height: 16),
              _SectionTitle(
                icon: Icons.tune_rounded,
                title: s.t('moreDetails'),
                subtitle: s.t('allValues'),
              ),
              const SizedBox(height: 8),
              DetailsGrid(
                tiles: [
                  MetricTile(
                    label: s.t('tempMax'),
                    value: fmt.temp(day.tempMaxC),
                    icon: Icons.arrow_upward_rounded,
                    color: p.warn,
                  ),
                  MetricTile(
                    label: s.t('tempMin'),
                    value: fmt.temp(day.tempMinC),
                    icon: Icons.arrow_downward_rounded,
                    color: p.rain,
                  ),
                  MetricTile(
                    label: s.t('feelsMax'),
                    value: fmt.temp(day.feelsMaxC),
                    icon: Icons.emoji_emotions_outlined,
                    color: p.accent,
                  ),
                  MetricTile(
                    label: s.t('feelsMin'),
                    value: fmt.temp(day.feelsMinC),
                    icon: Icons.emoji_emotions_outlined,
                    color: p.accent2,
                  ),
                  MetricTile(
                    label: s.t('uvMax'),
                    value: fmt.n(day.uvMax, decimals: 1),
                    subtitle: uvInfo(day.uvMax, fa).label,
                    icon: Icons.wb_sunny_rounded,
                    color: p.sun,
                  ),
                  MetricTile(
                    label: s.t('uvClearSkyMax'),
                    value: fmt.n(day.uvClearSkyMax, decimals: 1),
                    icon: Icons.light_mode_rounded,
                    color: p.sun,
                  ),
                  MetricTile(
                    label: s.t('precipSum'),
                    value: fmt.precip(day.precipSumMm),
                    icon: Icons.umbrella_rounded,
                    color: p.rain,
                  ),
                  MetricTile(
                    label: s.t('rainSum'),
                    value: fmt.precip(day.rainSumMm),
                    icon: Icons.water_drop_rounded,
                    color: p.rain,
                  ),
                  MetricTile(
                    label: s.t('showersSum'),
                    value: fmt.precip(day.showersSumMm),
                    icon: Icons.grain_rounded,
                    color: p.rain,
                  ),
                  MetricTile(
                    label: s.t('snowfallSum'),
                    value: fmt.snow(day.snowfallSumCm),
                    icon: Icons.ac_unit_rounded,
                    color: p.snow,
                  ),
                  MetricTile(
                    label: s.t('precipProbMax'),
                    value: fmt.percent(day.precipProbabilityMax),
                    icon: Icons.water_drop_rounded,
                    color: p.rain,
                  ),
                  MetricTile(
                    label: s.t('precipitationHours'),
                    value: fmt.n(day.precipHours, decimals: 1),
                    icon: Icons.schedule_rounded,
                    color: p.rain,
                  ),
                  MetricTile(
                    label: s.t('windMax'),
                    value: fmt.wind(day.windMaxKmh),
                    subtitle: windDirection(day.windDirectionDeg, fa),
                    icon: Icons.air_rounded,
                    color: p.accent2,
                  ),
                  MetricTile(
                    label: s.t('windGustMax'),
                    value: fmt.wind(day.windGustMaxKmh),
                    icon: Icons.storm_rounded,
                    color: p.warn,
                  ),
                  MetricTile(
                    label: s.t('windDirDominant'),
                    value: windDirection(day.windDirectionDeg, fa),
                    icon: Icons.explore_rounded,
                    color: p.accent,
                  ),
                  MetricTile(
                    label: s.t('radiationSum'),
                    value: day.radiationSum == null
                        ? '—'
                        : '${fmt.n(day.radiationSum, decimals: 1)} MJ/m²',
                    icon: Icons.flare_rounded,
                    color: p.sun,
                  ),
                  MetricTile(
                    label: s.t('et0'),
                    value: fmt.et0(day.et0Mm),
                    icon: Icons.grass_rounded,
                    color: p.good,
                  ),
                  MetricTile(
                    label: s.t('sunrise'),
                    value: day.sunrise == null
                        ? '—'
                        : formatTime(day.sunrise!, fa: fa),
                    icon: Icons.wb_twilight_rounded,
                    color: p.sun,
                  ),
                  MetricTile(
                    label: s.t('sunset'),
                    value: day.sunset == null
                        ? '—'
                        : formatTime(day.sunset!, fa: fa),
                    icon: Icons.nights_stay_rounded,
                    color: p.primary,
                  ),
                  MetricTile(
                    label: s.t('daylight'),
                    value: formatDuration(day.daylightSeconds, fa: fa),
                    icon: Icons.light_mode_rounded,
                    color: p.sun,
                  ),
                  MetricTile(
                    label: s.t('sunshine'),
                    value: formatDuration(day.sunshineSeconds, fa: fa),
                    icon: Icons.wb_sunny_rounded,
                    color: p.primary,
                  ),
                  MetricTile(
                    label: s.t('moonPhase'),
                    value: day.moon.name(fa),
                    subtitle:
                        '${(day.moon.illumination * 100).round()}% ${s.t('moonIllumination')}',
                    icon: Icons.nightlight_round,
                    color: p.moon,
                  ),
                ],
              ),
              if (hours.isNotEmpty) ...[
                const SizedBox(height: 18),
                _SectionTitle(
                  icon: Icons.table_rows_rounded,
                  title: s.t('allValues'),
                  subtitle: s.t('hourlyForecast'),
                ),
                const SizedBox(height: 8),
                HourlyDetailList(hours: hours, fmt: fmt, fa: fa),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> showHourlyDetails(
  BuildContext context, {
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
  List<HourlyWeather>? hours,
  String? title,
  String? subtitle,
}) {
  return showAppSheet<void>(
    context,
    child: _HourlyDetailsSheet(
      bundle: bundle,
      fmt: fmt,
      fa: fa,
      hours: hours,
      title: title,
      subtitle: subtitle,
    ),
  );
}

class _HourlyDetailsSheet extends StatelessWidget {
  const _HourlyDetailsSheet({
    required this.bundle,
    required this.fmt,
    required this.fa,
    this.hours,
    this.title,
    this.subtitle,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;
  final List<HourlyWeather>? hours;
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final selectedHours = hours ?? bundle.next24Hours;
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        SheetHeader(
          title: title ?? s.t('hourlyForecast'),
          subtitle: subtitle ?? s.t('next24Hours'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selectedHours.isNotEmpty) ...[
                GlassCard(
                  blur: 0,
                  padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
                  child: TemperatureChart(
                    hours: selectedHours,
                    fmt: fmt,
                    fa: fa,
                    height: 190,
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  blur: 0,
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                  child: PrecipitationChart(
                    hours: selectedHours,
                    fa: fa,
                    height: 150,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              HourlyDetailList(hours: selectedHours, fmt: fmt, fa: fa),
            ],
          ),
        ),
      ],
    );
  }
}

class HourlyDetailList extends StatelessWidget {
  const HourlyDetailList({
    super.key,
    required this.hours,
    required this.fmt,
    required this.fa,
  });

  final List<HourlyWeather> hours;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    if (hours.isEmpty) {
      return GlassCard(
        blur: 0,
        child: Text(
          s.t('noData'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: p.ink3),
        ),
      );
    }
    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 600,
          child: Column(
            children: [
              _HourRow.header(fa: fa, fmt: fmt),
              Divider(color: p.line, height: 1),
              ...hours.map((hour) => _HourRow(hour: hour, fa: fa, fmt: fmt)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HourRow extends StatelessWidget {
  const _HourRow({required this.hour, required this.fa, required this.fmt});

  const _HourRow.header({required this.fa, required this.fmt}) : hour = null;

  final HourlyWeather? hour;
  final bool fa;
  final Fmt fmt;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    final h = hour;
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: p.ink2, fontSize: 10);
    final bold = style?.copyWith(color: p.ink, fontWeight: FontWeight.w700);
    final isHeader = h == null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _cell(
            isHeader ? s.t('localTimeShort') : formatHour(h.time, fa: fa),
            width: 58,
            style: isHeader ? bold : style,
          ),
          SizedBox(
            width: 28,
            child: isHeader
                ? Icon(Icons.wb_cloudy_rounded, size: 14, color: p.ink3)
                : WeatherGlyph(code: h.weatherCode, isDay: h.isDay, size: 18),
          ),
          _cell(
            isHeader ? s.t('temperature') : fmt.temp(h.tempC, withUnit: false),
            width: 46,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader
                ? s.t('feelsLike')
                : fmt.temp(h.feelsLikeC, withUnit: false),
            width: 46,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader ? s.t('rainShort') : fmt.percent(h.precipProbability),
            width: 46,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader ? s.t('precipShort') : fmt.precip(h.precipMm),
            width: 58,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader ? s.t('windShort') : fmt.wind(h.windSpeedKmh),
            width: 82,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader ? s.t('humidityShort') : fmt.percent(h.humidity),
            width: 50,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader ? s.t('uvShort') : fmt.n(h.uvIndex, decimals: 1),
            width: 42,
            style: isHeader ? bold : style,
          ),
          _cell(
            isHeader ? s.t('cloudShort') : fmt.percent(h.cloudCover),
            width: 48,
            style: isHeader ? bold : style,
          ),
        ],
      ),
    );
  }

  Widget _cell(String text, {required double width, TextStyle? style}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      children: [
        Icon(icon, size: 18, color: p.accent),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (subtitle != null) ...[
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '· $subtitle',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: p.ink3),
            ),
          ),
        ],
      ],
    );
  }
}

class _WeatherActions extends StatelessWidget {
  const _WeatherActions({
    required this.bundle,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    return PopupMenuButton<String>(
      tooltip: s.t('moreDetails'),
      icon: Icon(Icons.more_vert_rounded, color: p.ink2),
      onSelected: (value) {
        switch (value) {
          case 'share':
            shareWeatherSummary(context, bundle: bundle, fmt: fmt, fa: fa);
          case 'copy':
            copyWeatherSummary(context, bundle: bundle, fmt: fmt, fa: fa);
          case 'map':
            openMap(
              context,
              latitude: bundle.location.latitude,
              longitude: bundle.location.longitude,
            );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'share',
          child: _MenuRow(
            icon: Icons.ios_share_rounded,
            label: s.t('shareSummary'),
          ),
        ),
        PopupMenuItem(
          value: 'copy',
          child: _MenuRow(
            icon: Icons.copy_all_rounded,
            label: s.t('copySummary'),
          ),
        ),
        PopupMenuItem(
          value: 'map',
          child: _MenuRow(icon: Icons.map_rounded, label: s.t('openMaps')),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      children: [
        Icon(icon, size: 18, color: p.ink2),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}
