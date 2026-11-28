import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'glass.dart';
import 'weather_art.dart';

class WeatherHero extends StatelessWidget {
  const WeatherHero({
    super.key,
    required this.bundle,
    required this.fmt,
    required this.fa,
    this.onTap,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final current = bundle.current;
    final today = bundle.today;
    final info = current.info;
    final unit = fmt.metric ? (fa ? 'س' : 'C') : (fa ? 'ف' : 'F');

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 370;
        final tempSize = compact ? 76.0 : 94.0;
        final artSize = compact ? 104.0 : 126.0;

        return GlassCard(
          radius: 34,
          padding: EdgeInsets.zero,
          blur: 0,
          onTap: onTap,
          borderColor: p.heroMuted.withAlpha(46),
          gradient: AppGradients.hero(p),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                top: -70,
                right: -50,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.heroInk.withAlpha(16),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -60,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.heroInk.withAlpha(10),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 20 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      bundle.location.name(fa),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                            color: p.heroInk,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.4,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.location_on_rounded,
                                    size: 16,
                                    color: p.heroMuted,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                [
                                  bundle.location.country(fa),
                                  bundle.location.admin(fa),
                                ].where((item) => item.isNotEmpty).join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: p.heroMuted),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                formatDate(
                                  bundle.today?.date ?? current.time,
                                  fa: fa,
                                  withWeekday: true,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: p.heroMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Transform.translate(
                          offset: const Offset(0, -6),
                          child: WeatherArt(
                            code: current.weatherCode,
                            isDay: current.isDay,
                            size: artSize,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 2 : 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fmt.temp(current.tempC, withUnit: false),
                          style: TextStyle(
                            color: p.heroInk,
                            fontSize: tempSize,
                            height: 0.92,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -5,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: tempSize * 0.12),
                          child: Text(
                            '°',
                            style: TextStyle(
                              color: p.heroInk,
                              fontSize: tempSize * 0.42,
                              height: 0.9,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: tempSize * 0.36),
                          child: Text(
                            unit,
                            style: TextStyle(
                              color: p.heroMuted,
                              fontSize: tempSize * 0.19,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Transform.translate(
                      offset: const Offset(2, -2),
                      child: Text(
                        info.description(fa),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: p.heroInk,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.t('feelsLike')} ${fmt.temp(current.feelsLikeC)}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: p.heroMuted),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (today?.tempMaxC != null)
                          AppPill(
                            icon: Icons.arrow_upward_rounded,
                            label:
                                '${s.t('high')} ${fmt.temp(today!.tempMaxC)}',
                            color: p.heroInk,
                            background: p.heroInk.withAlpha(24),
                          ),
                        if (today?.tempMinC != null)
                          AppPill(
                            icon: Icons.arrow_downward_rounded,
                            label: '${s.t('low')} ${fmt.temp(today!.tempMinC)}',
                            color: p.heroInk,
                            background: p.heroInk.withAlpha(24),
                          ),
                        if (today?.precipProbabilityMax != null)
                          AppPill(
                            icon: Icons.water_drop_rounded,
                            label:
                                '${fmt.percent(today!.precipProbabilityMax)} ${s.t('chance')}',
                            color: p.heroInk,
                            background: p.heroInk.withAlpha(24),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.update_rounded,
                          size: 14,
                          color: p.heroMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${s.t('updated')} ${relativeTime(bundle.fetchedAt, fa: fa)}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: p.heroMuted),
                          ),
                        ),
                        Icon(
                          Icons.swipe_up_rounded,
                          size: 16,
                          color: p.heroMuted,
                        ),
                      ],
                    ),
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
