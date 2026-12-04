import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import 'glass.dart';

class WeatherAlertsCard extends StatelessWidget {
  const WeatherAlertsCard({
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
    final s = context.s;
    final alerts = _buildAlerts(context, s);
    if (alerts.isEmpty) return const SizedBox.shrink();
    return GlassCard(
      blur: 0,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.t('alertsTitle'),
            dense: true,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < alerts.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _AlertRow(alert: alerts[i]),
          ],
        ],
      ),
    );
  }

  List<_Alert> _buildAlerts(BuildContext context, S s) {
    final p = context.colors;
    final day = bundle.today;
    final air = bundle.airQuality;
    final alerts = <_Alert>[];

    final rain = day?.precipSumMm;
    if (rain != null && rain >= 10) {
      alerts.add(
        _Alert(
          icon: Icons.thunderstorm_rounded,
          color: p.rain,
          title: s.t('alertRain'),
          body: s.t('alertRainBody').replaceAll('{value}', fmt.precip(rain)),
        ),
      );
    }

    final gust = day?.windGustMaxKmh;
    if (gust != null && gust >= 60) {
      alerts.add(
        _Alert(
          icon: Icons.air_rounded,
          color: p.warn,
          title: s.t('alertWind'),
          body: s.t('alertWindBody').replaceAll('{value}', fmt.wind(gust)),
        ),
      );
    }

    final high = day?.tempMaxC;
    if (high != null && high >= 40) {
      alerts.add(
        _Alert(
          icon: Icons.local_fire_department_rounded,
          color: p.bad,
          title: s.t('alertHeat'),
          body: s.t('alertHeatBody').replaceAll('{value}', fmt.temp(high)),
        ),
      );
    }

    final low = day?.tempMinC;
    if (low != null && low <= 0) {
      alerts.add(
        _Alert(
          icon: Icons.ac_unit_rounded,
          color: p.cloud,
          title: s.t('alertCold'),
          body: s.t('alertColdBody').replaceAll('{value}', fmt.temp(low)),
        ),
      );
    }

    final snow = day?.snowfallSumCm;
    if (snow != null && snow >= 2) {
      alerts.add(
        _Alert(
          icon: Icons.severe_cold_rounded,
          color: p.snow,
          title: s.t('alertSnow'),
          body: s.t('alertSnowBody').replaceAll('{value}', fmt.snow(snow)),
        ),
      );
    }

    final aqi = air?.europeanAqi ?? air?.usAqi;
    final aqiLimit = air?.europeanAqi != null ? 60 : 100;
    if (aqi != null && aqi >= aqiLimit) {
      alerts.add(
        _Alert(
          icon: Icons.masks_rounded,
          color: p.warn,
          title: s.t('alertAir'),
          body: s.t('alertAirBody').replaceAll('{value}', fmt.n(aqi)),
        ),
      );
    }

    final uv = day?.uvMax;
    if (uv != null && uv >= 8) {
      alerts.add(
        _Alert(
          icon: Icons.wb_sunny_rounded,
          color: p.sun,
          title: s.t('alertUv'),
          body: s
              .t('alertUvBody')
              .replaceAll('{value}', fmt.n(uv, decimals: 1)),
        ),
      );
    }

    return alerts.take(4).toList(growable: false);
  }
}

class _Alert {
  const _Alert({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final _Alert alert;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: alert.color.withAlpha(28),
            shape: BoxShape.circle,
            border: Border.all(color: alert.color.withAlpha(80)),
          ),
          child: Icon(alert.icon, size: 19, color: alert.color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alert.title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                alert.body,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: p.ink2, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
