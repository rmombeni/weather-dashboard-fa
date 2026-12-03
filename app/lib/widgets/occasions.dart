import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/occasion.dart';
import '../services/occasions_repository.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'glass.dart';
import 'occasion_art.dart';
import 'occasion_details.dart';

class OccasionsHomeSection extends StatefulWidget {
  const OccasionsHomeSection({super.key, required this.onOpenCalendar});

  final VoidCallback onOpenCalendar;

  @override
  State<OccasionsHomeSection> createState() => _OccasionsHomeSectionState();
}

class _OccasionsHomeSectionState extends State<OccasionsHomeSection> {
  Future<OccasionsView>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= AppScope.of(context).occasions.view(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return FutureBuilder<OccasionsView>(
      future: _future,
      builder: (context, snapshot) {
        final view = snapshot.data;
        if (view == null) return const SizedBox.shrink();

        OccasionOccurrence? occurrence;
        if (view.today.isNotEmpty) {
          occurrence = view.today.first;
        } else {
          final notable = view.upcoming
              .where(
                (item) => item.occasion.notable && item.daysUntil(now) <= 180,
              )
              .toList();
          if (notable.isNotEmpty) {
            occurrence = notable.first;
          } else {
            final next = view.upcoming
                .where((item) => item.daysUntil(now) <= 120)
                .toList();
            if (next.isNotEmpty) occurrence = next.first;
          }
        }

        if (occurrence == null) return const SizedBox.shrink();

        return OccasionBanner(
          occurrence: occurrence,
          now: now,
          onTap: widget.onOpenCalendar,
        );
      },
    );
  }
}

class OccasionBanner extends StatelessWidget {
  const OccasionBanner({
    super.key,
    required this.occurrence,
    required this.now,
    this.onTap,
  });

  final OccasionOccurrence occurrence;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final fa = s.fa;
    final palette = occasionPalette(occurrence.occasion.theme);
    final days = occurrence.daysUntil(now);
    final isToday = days <= 0;
    final description = occurrence.occasion.description(fa);
    final label = isToday ? s.t('occasionsToday') : s.t('occasionsUpcoming');
    final dayText = isToday
        ? s.t('today')
        : fa
        ? '${toFaDigits('$days')} روز دیگر'
        : '$days days to go';
    final subtitle = description == null || description.isEmpty
        ? dayText
        : isToday
        ? description
        : '$dayText ${s.t('until')} $description';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.from, palette.to],
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: palette.to.withAlpha(70),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (final star in _stars)
                Positioned(
                  left: star.$1,
                  top: star.$2,
                  child: Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE7A8).withAlpha(star.$3),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    OccasionArt(
                      theme: occurrence.occasion.theme,
                      size: 52,
                      plain: true,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              color: palette.ink.withAlpha(220),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            occurrence.occasion.title(fa),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.ink.withAlpha(220),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_left_rounded,
                      color: palette.ink.withAlpha(200),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const List<(double, double, int)> _stars = [
  (22.0, 18.0, 200),
  (96.0, 64.0, 160),
  (180.0, 16.0, 220),
  (250.0, 58.0, 150),
  (310.0, 22.0, 190),
];

class OccasionCountdownCard extends StatelessWidget {
  const OccasionCountdownCard({
    super.key,
    required this.occurrence,
    required this.now,
    this.onTap,
  });

  final OccasionOccurrence occurrence;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final fa = s.fa;
    final p = context.colors;
    final palette = occasionPalette(occurrence.occasion.theme);
    final days = occurrence.daysUntil(now);
    final description = occurrence.occasion.description(fa);

    return GlassCard(
      onTap:
          onTap ??
          () => showOccasionDetails(context, occurrence: occurrence, now: now),
      radius: 26,
      padding: const EdgeInsets.all(16),
      color: palette.to.withAlpha(context.isDark ? 36 : 20),
      borderColor: palette.to.withAlpha(80),
      child: Row(
        children: [
          OccasionArt(theme: occurrence.occasion.theme, size: 58),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  days <= 0 ? s.t('occasionsToday') : s.t('occasionsUpcoming'),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.to,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  occurrence.occasion.title(fa),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (description != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: p.ink2),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          _CountdownPill(days: days, fa: fa, color: palette.to),
        ],
      ),
    );
  }
}

class OccasionListTile extends StatelessWidget {
  const OccasionListTile({
    super.key,
    required this.occurrence,
    required this.now,
    this.onTap,
  });

  final OccasionOccurrence occurrence;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final fa = s.fa;
    final p = context.colors;
    final palette = occasionPalette(occurrence.occasion.theme);
    final days = occurrence.daysUntil(now);
    final description = occurrence.occasion.description(fa);

    return GlassCard(
      onTap:
          onTap ??
          () => showOccasionDetails(context, occurrence: occurrence, now: now),
      radius: 22,
      padding: const EdgeInsets.all(14),
      color: palette.to.withAlpha(context.isDark ? 30 : 16),
      borderColor: palette.to.withAlpha(70),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OccasionArt(theme: occurrence.occasion.theme, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  occurrence.occasion.title(fa),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (description != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: p.ink2),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    AppPill(
                      label: formatDateShort(occurrence.date, fa: fa),
                      icon: Icons.event_rounded,
                    ),
                    if (occurrence.occasion.isOfficialHoliday)
                      AppPill(
                        label: s.t('occasionOfficial'),
                        icon: Icons.flag_rounded,
                        color: palette.to,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CountdownPill(days: days, fa: fa, color: palette.to, compact: true),
        ],
      ),
    );
  }
}

class _CountdownPill extends StatelessWidget {
  const _CountdownPill({
    required this.days,
    required this.fa,
    required this.color,
    this.compact = false,
  });

  final int days;
  final bool fa;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final showNumber = days != 0;
    final unit = days < 0
        ? (fa ? 'پیش' : 'ago')
        : (fa ? 'روز' : (days == 1 ? 'day' : 'days'));

    return Container(
      constraints: BoxConstraints(minWidth: compact ? 48 : 56),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(compact ? 14 : 16),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showNumber) ...[
            Text(
              formatNumber(days.abs(), fa: fa),
              style:
                  (compact
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.titleLarge)
                      ?.copyWith(color: color, fontWeight: FontWeight.w800),
            ),
            Text(
              unit,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color, fontSize: compact ? 9 : 10),
            ),
          ] else
            Text(
              days == 0 ? s.t('today') : s.t('occasionsPassed'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 10 : 11,
              ),
            ),
        ],
      ),
    );
  }
}
