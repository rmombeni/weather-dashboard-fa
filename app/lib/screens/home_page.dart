import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import '../utils/weather_codes.dart';
import '../widgets/common.dart';
import '../widgets/forecast_widgets.dart';
import '../widgets/glass.dart';
import '../widgets/hero.dart';
import '../widgets/occasions.dart';
import '../widgets/sheets.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onOpenSettings,
    required this.onOpenOccasions,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onOpenOccasions;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final s = context.s;
    final fa = controller.fa;
    final fmt = Fmt(fa: fa, metric: controller.metric);
    final data = controller.data;

    if (data == null) {
      return RefreshIndicator(
        onRefresh: () => controller.refresh(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
          children: [
            _HomeHeader(
              data: null,
              refreshing: controller.refreshing,
              onRefresh: () => controller.refresh(force: true),
              onOpenSettings: onOpenSettings,
            ),
            const SizedBox(height: 16),
            if (controller.loading)
              const _HomeSkeleton()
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
                icon: Icons.cloud_off_rounded,
                title: s.t('noData'),
                message: s.t('checkConnection'),
              ),
          ],
        ),
      );
    }

    final today = data.today;
    return RefreshIndicator(
      onRefresh: () => controller.refresh(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
        children: [
          _HomeHeader(
            data: data,
            refreshing: controller.refreshing,
            onRefresh: () => controller.refresh(force: true),
            onOpenSettings: onOpenSettings,
          ),
          const SizedBox(height: 16),
          if (controller.failure != null) ...[
            _OfflineBanner(
              message: s.t('offlineData'),
              retryLabel: s.t('retry'),
              onRetry: () => controller.refresh(force: true),
            ),
            const SizedBox(height: 12),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: WeatherHero(
              key: ValueKey(data.location.id),
              bundle: data,
              fmt: fmt,
              fa: fa,
              onTap: () =>
                  showCurrentDetails(context, bundle: data, fmt: fmt, fa: fa),
            ),
          ),
          const SizedBox(height: 14),
          _WeatherTipsRow(bundle: data, fmt: fmt),
          const SizedBox(height: 16),
          HourlyForecastCard(
            hours: data.next24Hours,
            fmt: fmt,
            fa: fa,
            onSeeAll: () =>
                showHourlyDetails(context, bundle: data, fmt: fmt, fa: fa),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: s.t('currentDetails'),
            actionLabel: s.t('moreDetails'),
            onAction: () =>
                showCurrentDetails(context, bundle: data, fmt: fmt, fa: fa),
            dense: true,
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          ),
          _HomeDetailsGrid(
            tiles: [
              _HomeMetricCard(
                label: s.t('humidity'),
                value: fmt.percent(data.current.humidity),
                subtitle: _humidityLabel(s, data.current.humidity),
                icon: Icons.water_drop_rounded,
                visual: _RingVisual(
                  value: ((data.current.humidity ?? 0) / 100).clamp(0.0, 1.0),
                  color: context.colors.accent,
                ),
              ),
              _HomeMetricCard(
                label: s.t('wind'),
                value: fmt.wind(data.current.windSpeedKmh),
                subtitle: windDirection(data.current.windDirectionDeg, fa),
                icon: Icons.air_rounded,
                visual: _CompassVisual(degrees: data.current.windDirectionDeg),
              ),
              _HomeMetricCard(
                label: s.t('windGust'),
                value: fmt.wind(data.current.windGustKmh),
                subtitle: s.t('momentary'),
                icon: Icons.storm_rounded,
              ),
              _HomeMetricCard(
                label: s.t('pressure'),
                value: _pressureValue(fmt, data.current.pressureHpa),
                subtitle: fmt.metric ? 'hPa' : 'inHg',
                icon: Icons.compress_rounded,
              ),
              _HomeMetricCard(
                label: s.t('cloudCover'),
                value: fmt.percent(data.current.cloudCover),
                subtitle: _cloudLabel(s, data.current.cloudCover),
                icon: Icons.cloud_rounded,
                visual: _RingVisual(
                  value: ((data.current.cloudCover ?? 0) / 100).clamp(0.0, 1.0),
                  color: context.colors.cloud,
                ),
              ),
              _HomeMetricCard(
                label: s.t('precipitation'),
                value: fmt.precip(data.current.precipitationMm),
                subtitle: (data.current.precipitationMm ?? 0) > 0
                    ? s.t('rain')
                    : s.t('noPrecipitationNow'),
                icon: Icons.umbrella_rounded,
              ),
              _HomeMetricCard(
                label: s.t('dewPoint'),
                value: fmt.temp(data.current.dewPointC),
                subtitle: s.t('dewPoint'),
                icon: Icons.grain_rounded,
              ),
              _HomeMetricCard(
                label: s.t('uvIndex'),
                value: data.current.uvIndex == null
                    ? '—'
                    : fmt.n(data.current.uvIndex, decimals: 1),
                subtitle: uvInfo(data.current.uvIndex, fa).label,
                icon: Icons.wb_sunny_rounded,
              ),
              _HomeMetricCard(
                label: s.t('visibility'),
                value: fmt.visibility(data.current.visibilityKm),
                subtitle: _visibilityLabel(s, data.current.visibilityKm),
                icon: Icons.visibility_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          DailyForecastCard(
            days: data.daily,
            fmt: fmt,
            fa: fa,
            onDayTap: (day) => showDayDetails(
              context,
              bundle: data,
              day: day,
              fmt: fmt,
              fa: fa,
            ),
          ),
          const SizedBox(height: 16),
          SunMoonCard(day: today, fa: fa),
          const SizedBox(height: 16),
          OccasionsHomeSection(onOpenCalendar: onOpenOccasions),
          const SizedBox(height: 16),
          _HomeAirQuality(air: data.airQuality, fmt: fmt, fa: fa),
          const SizedBox(height: 22),
          const AttributionText(),
        ],
      ),
    );
  }
}

String _humidityLabel(S s, int? humidity) {
  if (humidity == null) return '—';
  if (humidity >= 70) return s.t('humidityHigh');
  if (humidity >= 40) return s.t('humidityModerate');
  return s.t('humidityLow');
}

String _cloudLabel(S s, int? cloud) {
  if (cloud == null) return '—';
  if (cloud >= 85) return s.t('cloudFully');
  if (cloud >= 35) return s.t('cloudPartly');
  return s.t('cloudClear');
}

String _visibilityLabel(S s, double? visibility) {
  if (visibility == null) return '—';
  if (visibility >= 10) return s.t('visibilityGood');
  if (visibility >= 4) return s.t('visibilityModerate');
  return s.t('visibilityPoor');
}

String _pressureValue(Fmt fmt, double? hpa) {
  if (hpa == null) return '—';
  if (fmt.metric) return fmt.n(hpa);
  return fmt.n(hpa * 0.02953, decimals: 1);
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.data,
    required this.refreshing,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  final WeatherBundle? data;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final fa = s.fa;
    final location = data?.location;
    final date = data?.today?.date ?? data?.current.time;
    final dateText = date == null ? null : formatDate(date, fa: fa);
    final meta = [
      if (location != null && location.country(fa).isNotEmpty)
        location.country(fa),
      if (location != null && location.admin(fa).isNotEmpty) location.admin(fa),
    ].join(' · ');
    final subtitle = [
      if (meta.isNotEmpty) meta,
      if (dateText != null) dateText,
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
                      location?.name(fa) ?? s.t('appName'),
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
                    if (dateText != null)
                      TextSpan(
                        text: dateText,
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else
                      TextSpan(
                        text: s.t('appTagline'),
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
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CircleAction(
              icon: Icons.refresh_rounded,
              tooltip: s.t('refresh'),
              busy: refreshing,
              onTap: refreshing ? null : onRefresh,
            ),
            const SizedBox(width: 8),
            _CircleAction(
              icon: Icons.tune_rounded,
              tooltip: s.t('settings'),
              onTap: onOpenSettings,
            ),
          ],
        ),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.surface,
        shape: CircleBorder(side: BorderSide(color: p.lineStrong)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: p.accent,
                      ),
                    )
                  : Icon(icon, size: 18, color: p.accent2),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherTipsRow extends StatelessWidget {
  const _WeatherTipsRow({required this.bundle, required this.fmt});

  final WeatherBundle bundle;
  final Fmt fmt;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final current = bundle.current;
    final today = bundle.today;
    final visual = current.info.visual;
    final precip = today?.precipProbabilityMax ?? 0;
    final rainy =
        visual == WeatherVisual.rain ||
        visual == WeatherVisual.drizzle ||
        visual == WeatherVisual.thunder ||
        visual == WeatherVisual.snow ||
        visual == WeatherVisual.sleet ||
        precip >= 50 ||
        (current.precipitationMm ?? 0) > 0;
    final feels = current.feelsLikeC ?? current.tempC ?? 0;
    final wind = current.windSpeedKmh ?? 0;
    final clothing = feels <= 10
        ? s.t('tipWarm')
        : feels >= 28
        ? s.t('tipCool')
        : s.t('tipComfort');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _TipCard(
              icon: rainy ? Icons.umbrella_rounded : Icons.wb_sunny_rounded,
              title: rainy ? s.t('tipUmbrella') : s.t('tipNoRain'),
              subtitle: '${s.t('rainShort')} ${fmt.percent(precip)}',
              color: rainy ? p.rain : p.sun,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TipCard(
              icon: Icons.checkroom_rounded,
              title: clothing,
              subtitle: '${s.t('feelsLikeShort')} ${fmt.temp(feels)}',
              color: p.good,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TipCard(
              icon: Icons.air_rounded,
              title: wind >= 25 ? s.t('tipWindStrong') : s.t('tipWind'),
              subtitle: fmt.wind(wind),
              color: p.good,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.ink2, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _HomeDetailsGrid extends StatelessWidget {
  const _HomeDetailsGrid({required this.tiles, this.spacing = 8});

  final List<Widget> tiles;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - spacing * 2) / 3;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: tiles
              .map((tile) => SizedBox(width: width, height: 104, child: tile))
              .toList(),
        );
      },
    );
  }
}

class _HomeMetricCard extends StatelessWidget {
  const _HomeMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.visual,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Widget? visual;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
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
              const SizedBox(height: 14),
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
          if (visual != null) Positioned(left: 0, top: 24, child: visual!),
        ],
      ),
    );
  }
}

class _RingVisual extends StatelessWidget {
  const _RingVisual({required this.value, required this.color});

  final num value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: 1,
            strokeWidth: 5,
            color: p.line,
            strokeCap: StrokeCap.round,
          ),
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            strokeWidth: 5,
            color: color,
            strokeCap: StrokeCap.round,
          ),
        ],
      ),
    );
  }
}

class _CompassVisual extends StatelessWidget {
  const _CompassVisual({required this.degrees});

  final double? degrees;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return SizedBox(
      width: 34,
      height: 34,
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
            child: Icon(Icons.navigation_rounded, size: 18, color: p.accent2),
          ),
        ],
      ),
    );
  }
}

class _HomeAirQuality extends StatelessWidget {
  const _HomeAirQuality({
    required this.air,
    required this.fmt,
    required this.fa,
  });

  final AirQuality? air;
  final Fmt fmt;
  final bool fa;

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
    return GlassCard(
      blur: 0,
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: p.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.air_rounded, size: 17, color: p.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('airQuality'),
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value == null
                      ? s.t('airQualityUnavailable')
                      : '${s.t('aqiShort')} ${fmt.n(value)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.ink2, fontSize: 12),
                ),
              ],
            ),
          ),
          if (value != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: AppGradients.aqi(p, level),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                info.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(height: 286, radius: 32),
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
        SizedBox(height: 16),
        SkeletonBox(height: 220, radius: 24),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return GlassCard(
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
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.ink2),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
