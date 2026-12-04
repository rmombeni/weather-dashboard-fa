import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import '../utils/weather_codes.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/forecast_widgets.dart';
import '../widgets/glass.dart';
import '../widgets/hero.dart';
import '../widgets/metric_cards.dart';
import '../widgets/sheets.dart';
import '../widgets/weather_art.dart';
import '../widgets/weather_share.dart';

class ForecastPage extends StatefulWidget {
  const ForecastPage({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final s = context.s;
    final fa = controller.fa;
    final fmt = Fmt(fa: fa, metric: controller.metric);
    final data = controller.data;

    if (data == null || data.daily.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.refresh(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
          children: [
            _ForecastHeader(
              onOpenSettings: widget.onOpenSettings,
              onRefresh: () => controller.refresh(force: true),
              refreshing: controller.refreshing,
            ),
            const SizedBox(height: 16),
            if (controller.loading)
              const _ForecastSkeleton()
            else if (controller.failure != null)
              ErrorView(
                title: s.t('errorTitle'),
                message: s.t(controller.failure!.key),
                detail: controller.failure!.detail,
                retryLabel: s.t('retry'),
                onRetry: () => controller.refresh(force: true),
              )
            else
              EmptyView(
                icon: Icons.calendar_month_rounded,
                title: s.t('noData'),
                message: s.t('checkConnection'),
              ),
          ],
        ),
      );
    }

    final todayDate = data.today?.date;
    final upcoming = todayDate == null
        ? data.daily
        : data.daily
              .where((d) => !_isSameDate(d.date, todayDate))
              .toList(growable: false);
    final days = upcoming.isEmpty ? data.daily : upcoming;
    final index = _index.clamp(0, days.length - 1);
    final day = days[index];
    final hours = data.hoursForDay(day);
    final p = context.colors;

    return RefreshIndicator(
      onRefresh: () => controller.refresh(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
        children: [
          _ForecastHeader(
            onOpenSettings: widget.onOpenSettings,
            onRefresh: () => controller.refresh(force: true),
            refreshing: controller.refreshing,
          ),
          const SizedBox(height: 16),
          if (controller.failure != null) ...[
            GlassCard(
              blur: 0,
              shadow: false,
              radius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: p.warn.withAlpha(22),
              borderColor: p.warn.withAlpha(80),
              child: Row(
                children: [
                  Icon(Icons.cloud_off_rounded, size: 18, color: p.warn),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.t('offlineData'),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: p.ink2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            height: 104,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  return _DayChip(
                    day: days[i],
                    todayDate: todayDate,
                    fa: fa,
                    fmt: fmt,
                    selected: i == index,
                    onTap: () => setState(() => _index = i),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _DayHero(
              key: ValueKey('${data.location.id}-${day.date}'),
              day: day,
              fmt: fmt,
              fa: fa,
              onTap: () => showDayDetails(
                context,
                bundle: data,
                day: day,
                fmt: fmt,
                fa: fa,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _DayTipsRow(day: day, fmt: fmt),
          const SizedBox(height: 16),
          HourlyForecastCard(
            hours: hours,
            fmt: fmt,
            fa: fa,
            subtitle: formatDate(day.date, fa: fa, withWeekday: true),
            highlightFirst: false,
            onSeeAll: () => showHourlyDetails(
              context,
              bundle: data,
              fmt: fmt,
              fa: fa,
              hours: hours,
              title: s.t('hourlyForecast'),
              subtitle: formatDate(day.date, fa: fa, withWeekday: true),
            ),
          ),
          if (hours.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DayTrendCard(hours: hours, fmt: fmt, fa: fa),
          ],
          const SizedBox(height: 16),
          SunMoonCard(
            day: day,
            fa: fa,
            location: data.location,
            utcOffsetSeconds: data.utcOffsetSeconds,
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: s.t('moreDetails'),
            subtitle: s.t('allValues'),
            actionLabel: s.t('seeAll'),
            onAction: () => showDayDetails(
              context,
              bundle: data,
              day: day,
              fmt: fmt,
              fa: fa,
            ),
            dense: true,
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          ),
          ModernMetricGrid(
            tiles: [
              ModernMetricCard(
                label: s.t('tempMax'),
                value: fmt.temp(day.tempMaxC),
                subtitle: s.t('high'),
                icon: Icons.arrow_upward_rounded,
              ),
              ModernMetricCard(
                label: s.t('tempMin'),
                value: fmt.temp(day.tempMinC),
                subtitle: s.t('low'),
                icon: Icons.arrow_downward_rounded,
              ),
              ModernMetricCard(
                label: s.t('feelsMax'),
                value: fmt.temp(day.feelsMaxC),
                subtitle: s.t('feelsLike'),
                icon: Icons.emoji_emotions_outlined,
              ),
              ModernMetricCard(
                label: s.t('feelsMin'),
                value: fmt.temp(day.feelsMinC),
                subtitle: s.t('feelsLike'),
                icon: Icons.emoji_emotions_outlined,
              ),
              ModernMetricCard(
                label: s.t('uvMax'),
                value: day.uvMax == null ? '—' : fmt.n(day.uvMax, decimals: 1),
                subtitle: uvInfo(day.uvMax, fa).label,
                icon: Icons.wb_sunny_rounded,
                visual: MetricRing(
                  value: ((day.uvMax ?? 0) / 11).clamp(0.0, 1.0),
                  color: p.sun,
                ),
              ),
              ModernMetricCard(
                label: s.t('precipSum'),
                value: fmt.precip(day.precipSumMm),
                subtitle: s.t('rainShort'),
                icon: Icons.umbrella_rounded,
                visual: MetricRing(
                  value: ((day.precipSumMm ?? 0) / 10).clamp(0.0, 1.0),
                  color: p.rain,
                ),
              ),
              ModernMetricCard(
                label: s.t('precipProbMax'),
                value: fmt.percent(day.precipProbabilityMax),
                subtitle: s.t('chance'),
                icon: Icons.water_drop_rounded,
                visual: MetricRing(
                  value: ((day.precipProbabilityMax ?? 0) / 100).clamp(
                    0.0,
                    1.0,
                  ),
                  color: p.rain,
                ),
              ),
              ModernMetricCard(
                label: s.t('windMax'),
                value: fmt.wind(day.windMaxKmh),
                subtitle: windDirection(day.windDirectionDeg, fa),
                icon: Icons.air_rounded,
                visual: MetricCompass(degrees: day.windDirectionDeg),
              ),
              ModernMetricCard(
                label: s.t('windGustMax'),
                value: fmt.wind(day.windGustMaxKmh),
                subtitle: s.t('momentary'),
                icon: Icons.storm_rounded,
              ),
              ModernMetricCard(
                label: s.t('sunrise'),
                value: day.sunrise == null
                    ? '—'
                    : formatTime(day.sunrise!, fa: fa),
                icon: Icons.wb_twilight_rounded,
              ),
              ModernMetricCard(
                label: s.t('sunset'),
                value: day.sunset == null
                    ? '—'
                    : formatTime(day.sunset!, fa: fa),
                icon: Icons.nights_stay_rounded,
              ),
              ModernMetricCard(
                label: s.t('daylight'),
                value: formatDuration(day.daylightSeconds, fa: fa),
                subtitle:
                    '${s.t('sunshine')} ${formatDuration(day.sunshineSeconds, fa: fa)}',
                icon: Icons.light_mode_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _WeeklyTrendCard(days: days, fmt: fmt, fa: fa),
          const SizedBox(height: 16),
          WeatherShareBar(
            kind: WeatherShareKind.weekly,
            bundle: data,
            days: days,
            fmt: fmt,
            fa: fa,
          ),
        ],
      ),
    );
  }
}

bool _isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class _ForecastHeader extends StatelessWidget {
  const _ForecastHeader({
    required this.onOpenSettings,
    required this.onRefresh,
    required this.refreshing,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onRefresh;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final controller = AppScope.of(context);
    final data = controller.data;
    final fa = controller.fa;
    final location = data?.location;
    final date = data?.today?.date ?? data?.current.time;
    final meta = [
      if (location != null && location.country(fa).isNotEmpty)
        location.country(fa),
      if (location != null && location.admin(fa).isNotEmpty) location.admin(fa),
    ].join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_rounded, size: 16, color: p.accent),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      location?.name(fa) ?? s.t('forecast'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    if (meta.isNotEmpty)
                      TextSpan(
                        text: '$meta · ',
                        style: TextStyle(color: p.ink2, fontSize: 12),
                      ),
                    TextSpan(
                      text: s.t('forecast'),
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (date != null)
                      TextSpan(
                        text:
                            ' · ${formatDate(date, fa: fa, withWeekday: true)}',
                        style: TextStyle(color: p.ink2, fontSize: 12),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconCircle(
          icon: Icons.refresh_rounded,
          tooltip: s.t('refresh'),
          onTap: refreshing ? null : onRefresh,
          size: 44,
          iconSize: 18,
          color: refreshing ? p.ink3 : p.accent2,
        ),
        const SizedBox(width: 8),
        IconCircle(
          icon: Icons.tune_rounded,
          tooltip: s.t('settings'),
          onTap: onOpenSettings,
          size: 44,
          iconSize: 18,
          color: p.accent2,
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.todayDate,
    required this.fa,
    required this.fmt,
    required this.selected,
    required this.onTap,
  });

  final DailyWeather day;
  final DateTime? todayDate;
  final bool fa;
  final Fmt fmt;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final tomorrow = todayDate == null
        ? null
        : DateTime(todayDate!.year, todayDate!.month, todayDate!.day + 1);
    final label = todayDate != null && _isSameDate(day.date, todayDate!)
        ? s.t('today')
        : tomorrow != null && _isSameDate(day.date, tomorrow)
        ? s.t('tomorrow')
        : weekdayShort(day.date, fa);
    final fg = selected ? p.buttonInk : p.ink;
    final muted = selected ? p.buttonInk.withAlpha(190) : p.ink3;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        width: 70,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.accent(p) : null,
          color: selected ? null : p.surface2,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? Colors.transparent : p.line),
          boxShadow: selected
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
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: muted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            WeatherGlyph(code: day.weatherCode, isDay: true, size: 25),
            Text(
              '${fmt.temp(day.tempMaxC, withUnit: false)}° / ${fmt.temp(day.tempMinC, withUnit: false)}°',
              maxLines: 1,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHero extends StatelessWidget {
  const _DayHero({
    super.key,
    required this.day,
    required this.fmt,
    required this.fa,
    this.onTap,
  });

  final DailyWeather day;
  final Fmt fmt;
  final bool fa;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 370;
        final tempSize = compact ? 72.0 : 88.0;
        final horizon = compact ? 18.0 : 22.0;
        return GlassCard(
          radius: 32,
          padding: EdgeInsets.zero,
          blur: 0,
          onTap: onTap,
          gradient: AppGradients.hero(p),
          borderColor: Colors.white.withAlpha(46),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              const Positioned.fill(child: HeroBackdrop()),
              Padding(
                padding: EdgeInsets.fromLTRB(horizon, 18, horizon, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatDate(
                        day.date,
                        fa: fa,
                        withWeekday: true,
                        withYear: true,
                      ),
                      style: TextStyle(color: p.heroMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          day.tempMaxC == null
                              ? '—'
                              : '${fmt.temp(day.tempMaxC, withUnit: false)}°',
                          style: TextStyle(
                            color: p.heroInk,
                            fontSize: tempSize,
                            height: 1.02,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -3,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  day.info.description(fa),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.heroInk,
                                    fontSize: 18,
                                    height: 1.3,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${s.t('feelsLike')} ${fmt.temp(day.feelsMaxC)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.heroMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (day.tempMaxC != null)
                          Expanded(
                            child: HeroPill(
                              icon: Icons.arrow_upward_rounded,
                              label: '${s.t('high')} ${fmt.temp(day.tempMaxC)}',
                            ),
                          ),
                        if (day.tempMaxC != null &&
                            (day.tempMinC != null ||
                                day.precipProbabilityMax != null))
                          const SizedBox(width: 8),
                        if (day.tempMinC != null)
                          Expanded(
                            child: HeroPill(
                              icon: Icons.arrow_downward_rounded,
                              label: '${s.t('low')} ${fmt.temp(day.tempMinC)}',
                            ),
                          ),
                        if (day.tempMinC != null &&
                            day.precipProbabilityMax != null)
                          const SizedBox(width: 8),
                        if (day.precipProbabilityMax != null)
                          Expanded(
                            child: HeroPill(
                              icon: Icons.water_drop_rounded,
                              tint: const Color(0xFF9BE7FF),
                              label:
                                  '${s.t('chance')} ${fmt.percent(day.precipProbabilityMax)}',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    HeroAdviceBox(text: _dayAdvice(s, day)),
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

String _dayAdvice(S s, DailyWeather day) {
  final visual = day.info.visual;
  final precip = day.precipProbabilityMax ?? 0;
  if (visual == WeatherVisual.rain ||
      visual == WeatherVisual.drizzle ||
      visual == WeatherVisual.thunder ||
      visual == WeatherVisual.snow ||
      visual == WeatherVisual.sleet ||
      precip >= 60 ||
      (day.precipSumMm ?? 0) > 0) {
    return s.t('adviceRain');
  }
  final wind = day.windMaxKmh ?? 0;
  if (wind >= 35) return s.t('adviceWind');
  final feels = day.feelsMaxC ?? day.tempMaxC ?? 0;
  if (feels <= 5) return s.t('adviceCold');
  if (feels >= 32) return s.t('adviceHot');
  if (visual == WeatherVisual.cloudy ||
      visual == WeatherVisual.partlyCloudy ||
      visual == WeatherVisual.fog) {
    return s.t('adviceCloud');
  }
  return s.t('adviceClear');
}

class _DayTipsRow extends StatelessWidget {
  const _DayTipsRow({required this.day, required this.fmt});

  final DailyWeather day;
  final Fmt fmt;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final fa = s.fa;
    final precip = day.precipProbabilityMax ?? 0;
    final rainy =
        (day.precipSumMm ?? 0) > 0 ||
        precip >= 50 ||
        day.info.visual == WeatherVisual.rain ||
        day.info.visual == WeatherVisual.drizzle ||
        day.info.visual == WeatherVisual.thunder ||
        day.info.visual == WeatherVisual.snow ||
        day.info.visual == WeatherVisual.sleet;
    final wind = day.windMaxKmh ?? 0;
    final strongWind = wind >= 25;
    final uv = day.uvMax;
    final uvLabel = uvInfo(uv, fa).label;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TipCard(
              icon: rainy ? Icons.umbrella_rounded : Icons.wb_sunny_rounded,
              title: rainy ? s.t('tipUmbrella') : s.t('tipNoRain'),
              subtitle: '${s.t('rainShort')} ${fmt.percent(precip)}',
              color: rainy ? p.rain : p.sun,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TipCard(
              icon: Icons.air_rounded,
              title: strongWind ? s.t('tipWindStrong') : s.t('tipWind'),
              subtitle: fmt.wind(wind),
              color: strongWind ? p.warn : p.good,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TipCard(
              icon: Icons.wb_sunny_rounded,
              title: uvLabel,
              subtitle:
                  '${s.t('uvIndexShort')} ${uv == null ? '—' : fmt.n(uv, decimals: 1)}',
              color: p.sun,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyTrendCard extends StatelessWidget {
  const _WeeklyTrendCard({
    required this.days,
    required this.fmt,
    required this.fa,
  });

  final List<DailyWeather> days;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    return GlassCard(
      blur: 0,
      radius: 26,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.t('weeklyTrend'),
            subtitle: s.t('weeklyTrendHint'),
            dense: true,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: WeeklyTrendChart(days: days, fmt: fmt, fa: fa, height: 190),
          ),
          Divider(height: 1, color: p.line, indent: 14, endIndent: 14),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(
              children: [
                _LegendDot(color: p.accent, label: s.t('high')),
                const SizedBox(width: 14),
                _LegendDot(color: p.rain, label: s.t('low')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: p.ink3),
        ),
      ],
    );
  }
}

class _DayTrendCard extends StatelessWidget {
  const _DayTrendCard({
    required this.hours,
    required this.fmt,
    required this.fa,
  });

  final List<HourlyWeather> hours;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    return GlassCard(
      blur: 0,
      radius: 26,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.t('temperature'),
            subtitle: s.t('hourlyForecast'),
            dense: true,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
            child: TemperatureChart(
              hours: hours,
              fmt: fmt,
              fa: fa,
              height: 190,
            ),
          ),
          Divider(height: 1, color: p.line, indent: 14, endIndent: 14),
          SectionHeader(
            title: s.t('precipitationProbability'),
            subtitle: s.t('hourlyForecast'),
            dense: true,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 12),
            child: PrecipitationChart(hours: hours, fa: fa, height: 140),
          ),
        ],
      ),
    );
  }
}

class _ForecastSkeleton extends StatelessWidget {
  const _ForecastSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(height: 104, radius: 22),
        SizedBox(height: 14),
        SkeletonBox(height: 300, radius: 32),
        SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 96, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 96, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 96, radius: 20)),
          ],
        ),
        SizedBox(height: 16),
        SkeletonBox(height: 196, radius: 24),
        SizedBox(height: 16),
        SkeletonBox(height: 430, radius: 26),
        SizedBox(height: 16),
        SkeletonBox(height: 20, width: 140, radius: 8),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 104, radius: 20)),
          ],
        ),
      ],
    );
  }
}
