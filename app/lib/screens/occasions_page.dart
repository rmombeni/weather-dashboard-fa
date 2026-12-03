import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/occasion.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import '../widgets/occasions.dart';

class OccasionsPage extends StatefulWidget {
  const OccasionsPage({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<OccasionsPage> createState() => _OccasionsPageState();
}

class _OccasionsPageState extends State<OccasionsPage> {
  int _year = 0;
  int _month = 0;
  Future<List<Occasion>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future != null) return;
    final now = DateTime.now();
    final jalali = gregorianToJalali(now);
    _year = jalali.year;
    _month = jalali.month;
    _future = AppScope.of(context).occasions.forMonth(_year, _month);
  }

  void _shiftMonth(int delta) {
    var month = _month + delta;
    var year = _year;
    if (month < 1) {
      month = 12;
      year -= 1;
    } else if (month > 12) {
      month = 1;
      year += 1;
    }
    final repository = AppScope.of(context).occasions;
    setState(() {
      _month = month;
      _year = year;
      _future = repository.forMonth(year, month);
    });
  }

  Future<void> _refresh() async {
    final repository = AppScope.of(context).occasions;
    final future = repository.forMonth(_year, _month, force: true);
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final now = DateTime.now();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Occasion>>(
        future: _future,
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <Occasion>[];
          final occurrences = AppScope.of(context).occasions
              .resolveYear(all, _year);

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              _OccasionsHeader(
                year: _year,
                month: _month,
                onPrevious: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
                onOpenSettings: widget.onOpenSettings,
              ),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData)
                const _OccasionsSkeleton()
              else if (occurrences.isEmpty)
                EmptyView(
                  icon: Icons.event_busy_rounded,
                  title: s.t('occasionsEmpty'),
                  message: s.t('occasionsEmptyHint'),
                )
              else ...[
                _MonthHighlight(
                  occurrences: occurrences,
                  year: _year,
                  month: _month,
                  now: now,
                ),
                const SizedBox(height: 16),
                for (final occurrence in occurrences)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OccasionListTile(occurrence: occurrence, now: now),
                  ),
              ],
              const SizedBox(height: 12),
              Text(
                s.t('occasionsSourceNote'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.colors.ink3),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthHighlight extends StatelessWidget {
  const _MonthHighlight({
    required this.occurrences,
    required this.year,
    required this.month,
    required this.now,
  });

  final List<OccasionOccurrence> occurrences;
  final int year;
  final int month;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final jalaliNow = gregorianToJalali(now);
    final isPastMonth =
        year < jalaliNow.year ||
        (year == jalaliNow.year && month < jalaliNow.month);
    if (isPastMonth) return const SizedBox.shrink();

    final notable = occurrences
        .where(
          (occurrence) =>
              occurrence.occasion.notable && occurrence.daysUntil(now) >= 0,
        )
        .toList();
    if (notable.isEmpty) return const SizedBox.shrink();

    return OccasionCountdownCard(occurrence: notable.first, now: now);
  }
}

class _OccasionsHeader extends StatelessWidget {
  const _OccasionsHeader({
    required this.year,
    required this.month,
    required this.onPrevious,
    required this.onNext,
    required this.onOpenSettings,
  });

  final int year;
  final int month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final fa = s.fa;
    final previousIcon = fa
        ? Icons.chevron_right_rounded
        : Icons.chevron_left_rounded;
    final nextIcon = fa
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('occasionsTitle'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${jalaliMonth(month)} ${formatNumber(year, fa: fa, grouping: false)}',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.ink3),
              ),
            ],
          ),
        ),
        IconCircle(
          icon: previousIcon,
          tooltip: s.t('previousMonth'),
          onTap: onPrevious,
          size: 42,
          iconSize: 20,
        ),
        const SizedBox(width: 8),
        IconCircle(
          icon: nextIcon,
          tooltip: s.t('nextMonth'),
          onTap: onNext,
          size: 42,
          iconSize: 20,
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

class _OccasionsSkeleton extends StatelessWidget {
  const _OccasionsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(height: 96, radius: 26),
        SizedBox(height: 14),
        SkeletonBox(height: 84, radius: 22),
        SizedBox(height: 10),
        SkeletonBox(height: 84, radius: 22),
        SizedBox(height: 10),
        SkeletonBox(height: 84, radius: 22),
      ],
    );
  }
}
