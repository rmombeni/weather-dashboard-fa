import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../widgets/common.dart';
import '../widgets/forecast_widgets.dart';
import '../widgets/glass.dart';
import '../widgets/hero.dart';
import '../widgets/sheets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            _HomeHeader(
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
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          _HomeHeader(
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
          SectionHeader(
            title: s.t('currentDetails'),
            actionLabel: s.t('moreDetails'),
            onAction: () =>
                showCurrentDetails(context, bundle: data, fmt: fmt, fa: fa),
          ),
          DetailsGrid(
            tiles: [
              MetricTile(
                label: s.t('feelsLike'),
                value: fmt.temp(data.current.feelsLikeC),
                icon: Icons.emoji_emotions_outlined,
                color: context.colors.accent,
              ),
              MetricTile(
                label: s.t('humidity'),
                value: fmt.percent(data.current.humidity),
                icon: Icons.water_drop_rounded,
                color: context.colors.rain,
              ),
              MetricTile(
                label: s.t('wind'),
                value: fmt.wind(data.current.windSpeedKmh),
                subtitle: windDirection(data.current.windDirectionDeg, fa),
                icon: Icons.air_rounded,
                color: context.colors.accent2,
              ),
              MetricTile(
                label: s.t('uvIndex'),
                value: fmt.n(data.current.uvIndex, decimals: 1),
                subtitle: uvInfo(data.current.uvIndex, fa).label,
                icon: Icons.wb_sunny_rounded,
                color: context.colors.sun,
              ),
            ],
          ),
          const SizedBox(height: 16),
          HourlyForecastCard(
            hours: data.next24Hours,
            fmt: fmt,
            fa: fa,
            onSeeAll: () =>
                showHourlyDetails(context, bundle: data, fmt: fmt, fa: fa),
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
          AirQualityCard(air: data.airQuality, fa: fa, fmt: fmt, compact: true),
          const SizedBox(height: 16),
          SunMoonCard(day: today, fa: fa),
          SectionHeader(
            title: s.t('moreDetails'),
            subtitle: s.t('allValues'),
            actionLabel: s.t('seeAll'),
            onAction: () =>
                showCurrentDetails(context, bundle: data, fmt: fmt, fa: fa),
          ),
          DetailsGrid(
            tiles: [
              MetricTile(
                label: s.t('pressure'),
                value: fmt.pressure(data.current.pressureHpa),
                icon: Icons.compress_rounded,
                color: context.colors.moon,
              ),
              MetricTile(
                label: s.t('visibility'),
                value: fmt.visibility(data.current.visibilityKm),
                icon: Icons.visibility_rounded,
                color: context.colors.cloud,
              ),
              MetricTile(
                label: s.t('cloudCover'),
                value: fmt.percent(data.current.cloudCover),
                icon: Icons.cloud_rounded,
                color: context.colors.cloud,
              ),
              MetricTile(
                label: s.t('precipitation'),
                value: fmt.precip(data.current.precipitationMm),
                icon: Icons.umbrella_rounded,
                color: context.colors.rain,
              ),
              MetricTile(
                label: s.t('windGust'),
                value: fmt.wind(data.current.windGustKmh),
                icon: Icons.storm_rounded,
                color: context.colors.warn,
              ),
              MetricTile(
                label: s.t('dewPoint'),
                value: fmt.temp(data.current.dewPointC),
                icon: Icons.grain_rounded,
                color: context.colors.rain,
              ),
            ],
          ),
          const SizedBox(height: 22),
          const AttributionText(),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.refreshing,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: AppGradients.accent(p),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: p.accent.withAlpha(70),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(Icons.cloud_rounded, color: p.buttonInk, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('appName'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                s.t('appTagline'),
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

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonBox(height: 310, radius: 34),
        const SizedBox(height: 20),
        const SkeletonBox(width: 140, height: 20, radius: 8),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(child: SkeletonBox(height: 108, radius: 22)),
            SizedBox(width: 10),
            Expanded(child: SkeletonBox(height: 108, radius: 22)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: const [
            Expanded(child: SkeletonBox(height: 108, radius: 22)),
            SizedBox(width: 10),
            Expanded(child: SkeletonBox(height: 108, radius: 22)),
          ],
        ),
        const SizedBox(height: 20),
        const SkeletonBox(height: 190, radius: 28),
        const SizedBox(height: 16),
        const SkeletonBox(height: 260, radius: 28),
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
