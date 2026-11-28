import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/forecast_widgets.dart';
import '../widgets/glass.dart';
import '../widgets/sheets.dart';
import '../widgets/weather_art.dart';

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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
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

    final days = data.daily;
    final index = _index.clamp(0, days.length - 1);
    final day = days[index];
    final hours = data.hoursForDay(day);
    final p = context.colors;

    return RefreshIndicator(
      onRefresh: () => controller.refresh(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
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
            height: 102,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  return _DayChip(
                    day: days[i],
                    index: i,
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
            duration: const Duration(milliseconds: 350),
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
          const SizedBox(height: 16),
          SunMoonCard(day: day, fa: fa),
          if (hours.isNotEmpty) ...[
            SectionHeader(
              title: s.t('temperature'),
              subtitle: s.t('hourlyForecast'),
            ),
            GlassCard(
              blur: 0,
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
              child: TemperatureChart(
                hours: hours,
                fmt: fmt,
                fa: fa,
                height: 200,
              ),
            ),
            SectionHeader(
              title: s.t('precipitationProbability'),
              subtitle: s.t('hourlyForecast'),
            ),
            GlassCard(
              blur: 0,
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
              child: PrecipitationChart(hours: hours, fa: fa, height: 150),
            ),
          ],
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
          ),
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
                label: s.t('precipSum'),
                value: fmt.precip(day.precipSumMm),
                icon: Icons.umbrella_rounded,
                color: p.rain,
              ),
              MetricTile(
                label: s.t('precipProbMax'),
                value: fmt.percent(day.precipProbabilityMax),
                icon: Icons.water_drop_rounded,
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
            ],
          ),
          if (hours.isNotEmpty) ...[
            SectionHeader(
              title: s.t('allValues'),
              subtitle: s.t('hourlyForecast'),
            ),
            HourlyDetailList(hours: hours, fmt: fmt, fa: fa),
          ],
          const SizedBox(height: 20),
          const AttributionText(),
        ],
      ),
    );
  }
}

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
    final data = AppScope.of(context).data;
    final fa = AppScope.of(context).fa;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('forecast'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              if (data != null)
                Text(
                  '${data.location.name(fa)} · ${formatDate(data.current.time, fa: fa, withWeekday: true)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3),
                ),
            ],
          ),
        ),
        IconCircle(
          icon: Icons.refresh_rounded,
          tooltip: s.t('refresh'),
          onTap: refreshing ? null : onRefresh,
          size: 42,
          iconSize: 20,
          color: refreshing ? p.ink3 : p.ink2,
        ),
        const SizedBox(width: 8),
        IconCircle(
          icon: Icons.tune_rounded,
          tooltip: s.t('settings'),
          onTap: onOpenSettings,
          size: 42,
          iconSize: 20,
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.index,
    required this.fa,
    required this.fmt,
    required this.selected,
    required this.onTap,
  });

  final DailyWeather day;
  final int index;
  final bool fa;
  final Fmt fmt;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final label = index == 0
        ? s.t('today')
        : index == 1
        ? s.t('tomorrow')
        : weekdayShort(day.date, fa);
    final fg = selected ? p.buttonInk : p.ink;
    final muted = selected ? p.buttonInk.withAlpha(190) : p.ink3;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        width: 76,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.accent(p) : null,
          color: selected ? null : p.glass,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? Colors.transparent : p.line),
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
            WeatherGlyph(code: day.weatherCode, isDay: true, size: 24),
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
    return GlassCard(
      blur: 0,
      padding: EdgeInsets.zero,
      onTap: onTap,
      gradient: AppGradients.hero(p),
      borderColor: p.heroMuted.withAlpha(42),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Expanded(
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
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.heroMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.info.description(fa),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: p.heroInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.t('high')} ${fmt.temp(day.tempMaxC)} · ${s.t('low')} ${fmt.temp(day.tempMinC)}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: p.heroMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${s.t('feelsLike')} ${fmt.temp(day.feelsMaxC)} / ${fmt.temp(day.feelsMinC)}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.heroMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (day.precipProbabilityMax != null)
                        AppPill(
                          icon: Icons.water_drop_rounded,
                          label:
                              '${fmt.percent(day.precipProbabilityMax)} ${s.t('chance')}',
                          color: p.heroInk,
                          background: p.heroInk.withAlpha(24),
                        ),
                      if (day.windMaxKmh != null)
                        AppPill(
                          icon: Icons.air_rounded,
                          label: fmt.wind(day.windMaxKmh),
                          color: p.heroInk,
                          background: p.heroInk.withAlpha(24),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            WeatherArt(code: day.weatherCode, isDay: true, size: 120),
          ],
        ),
      ),
    );
  }
}

class _ForecastSkeleton extends StatelessWidget {
  const _ForecastSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SkeletonBox(height: 102, radius: 22),
        const SizedBox(height: 14),
        const SkeletonBox(height: 220, radius: 30),
        const SizedBox(height: 16),
        const SkeletonBox(height: 210, radius: 28),
        const SizedBox(height: 16),
        const SkeletonBox(height: 300, radius: 28),
      ],
    );
  }
}
