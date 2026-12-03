import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/occasion.dart';
import '../services/occasions_repository.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import '../widgets/occasions.dart';

enum _OccasionsTab { upcoming, past }

class OccasionsPage extends StatefulWidget {
  const OccasionsPage({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<OccasionsPage> createState() => _OccasionsPageState();
}

class _OccasionsPageState extends State<OccasionsPage> {
  Future<OccasionsTimeline>? _future;
  _OccasionsTab _tab = _OccasionsTab.upcoming;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= AppScope.of(context).occasions.timeline(DateTime.now());
  }

  Future<void> _refresh() async {
    final repository = AppScope.of(context).occasions;
    final future = repository.timeline(DateTime.now(), force: true);
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final now = DateTime.now();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<OccasionsTimeline>(
        future: _future,
        builder: (context, snapshot) {
          final timeline = snapshot.data;
          final loading =
              snapshot.connectionState == ConnectionState.waiting &&
              timeline == null;
          final items = timeline == null
              ? const <OccasionOccurrence>[]
              : _tab == _OccasionsTab.upcoming
              ? timeline.upcoming
              : timeline.past;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              _OccasionsHeader(onOpenSettings: widget.onOpenSettings),
              const SizedBox(height: 14),
              AppSegmented<_OccasionsTab>(
                selected: _tab,
                onChanged: (value) {
                  if (value == _tab) return;
                  setState(() => _tab = value);
                },
                options: [
                  SegmentedOption(
                    value: _OccasionsTab.upcoming,
                    label: s.t('occasionsTabUpcoming'),
                    icon: Icons.event_available_rounded,
                  ),
                  SegmentedOption(
                    value: _OccasionsTab.past,
                    label: s.t('occasionsTabPast'),
                    icon: Icons.history_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (loading)
                const _OccasionsSkeleton()
              else if (items.isEmpty)
                EmptyView(
                  icon: _tab == _OccasionsTab.upcoming
                      ? Icons.event_available_rounded
                      : Icons.history_toggle_off_rounded,
                  title: _tab == _OccasionsTab.upcoming
                      ? s.t('occasionsUpcomingEmpty')
                      : s.t('occasionsPastEmpty'),
                  message: s.t('occasionsEmptyHint'),
                )
              else
                for (final occurrence in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OccasionListTile(occurrence: occurrence, now: now),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _OccasionsHeader extends StatelessWidget {
  const _OccasionsHeader({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;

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
                s.t('occasionsSubtitle'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.ink3),
              ),
            ],
          ),
        ),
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
        SkeletonBox(height: 84, radius: 22),
        SizedBox(height: 10),
        SkeletonBox(height: 84, radius: 22),
        SizedBox(height: 10),
        SkeletonBox(height: 84, radius: 22),
      ],
    );
  }
}
