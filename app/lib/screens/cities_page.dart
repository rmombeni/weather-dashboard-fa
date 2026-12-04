import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import '../widgets/weather_art.dart';

class CitiesPage extends StatefulWidget {
  const CitiesPage({super.key, required this.onCitySelected});

  final VoidCallback onCitySelected;

  @override
  State<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends State<CitiesPage> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  bool _loaded = false;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final controller = AppScope.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.ensureSummaries();
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value.trim());
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      AppScope.of(context).search(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _focusNode.unfocus();
    if (mounted) setState(() => _query = '');
    AppScope.of(context).clearSearch();
  }

  Future<void> _useLocation() async {
    final controller = AppScope.of(context);
    final s = context.s;
    final permission = await controller.checkLocationPermission();
    if (!mounted) return;
    if (permission == LocationPermission.denied) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.my_location_rounded),
          title: Text(s.t('permissionTitle')),
          content: Text(s.t('permissionBody')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.t('notNow')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.t('allowLocation')),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    final ok = await controller.useCurrentLocation();
    if (!mounted) return;
    if (ok) {
      widget.onCitySelected();
      return;
    }
    final failure = controller.failure;
    if (failure == null) return;
    if (failure.key == 'errorLocationDeniedForever') {
      final open = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.location_off_rounded),
          title: Text(s.t('permissionTitle')),
          content: Text(s.t(failure.key)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.t('notNow')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.t('openSettings')),
            ),
          ],
        ),
      );
      if (open == true) await controller.openAppSettings();
    } else if (failure.key == 'errorLocationDisabled') {
      final open = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.location_off_rounded),
          title: Text(s.t('permissionTitle')),
          content: Text(s.t(failure.key)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.t('notNow')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.t('openSettings')),
            ),
          ],
        ),
      );
      if (open == true) await controller.openLocationSettings();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.t(failure.key))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final s = context.s;
    final fa = controller.fa;
    final fmt = Fmt(fa: fa, metric: controller.metric);
    final searching = _query.length >= 2;

    return RefreshIndicator(
      onRefresh: () => controller.ensureSummaries(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          _CitiesHeader(
            onAdd: () {
              _focusNode.requestFocus();
            },
            onRefresh: () => controller.ensureSummaries(force: true),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            focusNode: _focusNode,
            textInputAction: TextInputAction.search,
            onChanged: _onQueryChanged,
            onSubmitted: (value) {
              _debounce?.cancel();
              controller.search(value);
            },
            decoration: InputDecoration(
              hintText: s.t('searchHint'),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: s.t('close'),
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          if (searching)
            _SearchResults(
              controller: controller,
              fmt: fmt,
              fa: fa,
              query: _query,
              onSelected: () {
                _clearSearch();
                widget.onCitySelected();
              },
            )
          else ...[
            if (controller.recentSearches.isNotEmpty) ...[
              SectionHeader(
                title: s.t('recentSearches'),
                actionLabel: s.t('clear'),
                onAction: () => controller.clearRecentSearches(),
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.recentSearches
                    .map(
                      (loc) => ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 16),
                        label: Text(loc.name(fa)),
                        onPressed: () {
                          unawaited(
                            controller.setLocation(loc, remember: true),
                          );
                          widget.onCitySelected();
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],
            _CurrentLocationCard(
              controller: controller,
              fa: fa,
              fmt: fmt,
              onUse: _useLocation,
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: s.t('savedCities'),
              subtitle: controller.saved.isEmpty
                  ? null
                  : formatNumber(controller.saved.length, fa: fa),
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            ),
            if (controller.saved.isEmpty)
              EmptyView(
                icon: Icons.location_city_rounded,
                title: s.t('noSavedCities'),
                message: s.t('noSavedHint'),
                action: GradientButton(
                  label: s.t('addCity'),
                  icon: Icons.search_rounded,
                  expand: false,
                  onPressed: () => _focusNode.requestFocus(),
                ),
              )
            else
              _SavedCitiesList(
                controller: controller,
                fmt: fmt,
                fa: fa,
                onSelected: widget.onCitySelected,
              ),
          ],
        ],
      ),
    );
  }
}

class _CitiesHeader extends StatelessWidget {
  const _CitiesHeader({required this.onAdd, required this.onRefresh});

  final VoidCallback onAdd;
  final VoidCallback onRefresh;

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
                s.t('cities'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                s.t('noSavedHint'),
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
          onTap: onRefresh,
          size: 42,
          iconSize: 20,
        ),
        const SizedBox(width: 8),
        IconCircle(
          icon: Icons.add_rounded,
          tooltip: s.t('addCity'),
          onTap: onAdd,
          size: 42,
          iconSize: 20,
          color: p.accent,
        ),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.controller,
    required this.fmt,
    required this.fa,
    required this.query,
    required this.onSelected,
  });

  final AppController controller;
  final Fmt fmt;
  final bool fa;
  final String query;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    if (controller.searching) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator(color: p.accent)),
      );
    }
    final failure = controller.searchFailure;
    if (failure != null) {
      return ErrorView(
        title: s.t('errorTitle'),
        message: s.t(failure.key),
        detail: failure.detail,
        retryLabel: s.t('retry'),
        onRetry: () => controller.search(query),
      );
    }
    if (controller.searchResults.isEmpty) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: s.t('errorNoResults'),
        message: s.t('searchNoResultsHint'),
      );
    }
    return Column(
      children: controller.searchResults
          .map<Widget>(
            (loc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SearchTile(
                location: loc,
                fmt: fmt,
                fa: fa,
                saved: controller.saved.any((item) => item.id == loc.id),
                onTap: () {
                  unawaited(controller.setLocation(loc, remember: true));
                  onSelected();
                },
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SearchTile extends StatelessWidget {
  const _SearchTile({
    required this.location,
    required this.fmt,
    required this.fa,
    required this.saved,
    required this.onTap,
  });

  final GeoLocation location;
  final Fmt fmt;
  final bool fa;
  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    return GlassCard(
      blur: 0,
      shadow: false,
      radius: 22,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: p.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.location_city_rounded, size: 20, color: p.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location.name(fa),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  [
                    location.admin(fa),
                    location.country(fa),
                  ].where((item) => item.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3),
                ),
                const SizedBox(height: 4),
                Text(
                  '${fmt.coordinates(location.latitude, location.longitude)}'
                  '${location.population != null ? ' · ${fmt.population(location.population)}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (saved)
            AppPill(
              label: s.t('citySaved'),
              icon: Icons.check_rounded,
              color: p.good,
            )
          else
            Icon(Icons.add_circle_rounded, color: p.accent, size: 26),
        ],
      ),
    );
  }
}

class _CurrentLocationCard extends StatelessWidget {
  const _CurrentLocationCard({
    required this.controller,
    required this.fa,
    required this.fmt,
    required this.onUse,
  });

  final AppController controller;
  final bool fa;
  final Fmt fmt;
  final Future<void> Function() onUse;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final loc = controller.location;
    return GlassCard(
      blur: 0,
      radius: 26,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppGradients.accent(p),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.my_location_rounded,
                  size: 20,
                  color: p.buttonInk,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('currentLocation'),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: p.ink3),
                    ),
                    Text(
                      loc == null ? '—' : loc.name(fa),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (loc != null)
                      Text(
                        [
                          loc.admin(fa),
                          loc.country(fa),
                        ].where((item) => item.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: p.ink3),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GradientButton(
            label: controller.locating ? s.t('locating') : s.t('useMyLocation'),
            icon: Icons.gps_fixed_rounded,
            onPressed: controller.locating ? null : onUse,
          ),
        ],
      ),
    );
  }
}

class _SavedCityCard extends StatelessWidget {
  const _SavedCityCard({
    required this.location,
    required this.summary,
    required this.loading,
    required this.fmt,
    required this.fa,
    required this.selected,
    required this.onTap,
  });

  final GeoLocation location;
  final CitySummary? summary;
  final bool loading;
  final Fmt fmt;
  final bool fa;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final info = summary?.info;
    return GlassCard(
      blur: 0,
      radius: 24,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      borderColor: selected ? p.accent.withAlpha(120) : p.line,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        location.name(fa),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: p.accent,
                      ),
                    ],
                  ],
                ),
                Text(
                  [
                    location.admin(fa),
                    location.country(fa),
                  ].where((item) => item.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3),
                ),
                const SizedBox(height: 8),
                if (loading)
                  const SkeletonBox(width: 120, height: 14, radius: 6)
                else
                  Row(
                    children: [
                      WeatherGlyph(
                        code: summary?.weatherCode,
                        isDay: summary?.isDay ?? true,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          info?.description(fa) ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: p.ink2),
                        ),
                      ),
                      if ((summary?.precipProbability ?? 0) > 0) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.water_drop_rounded, size: 11, color: p.rain),
                        Text(
                          fmt.percent(summary?.precipProbability),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: p.rain, fontSize: 9),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fmt.temp(summary?.tempC),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w300,
                  letterSpacing: -1.2,
                ),
              ),
              Text(
                '${fmt.temp(summary?.maxC, withUnit: false)}° / ${fmt.temp(summary?.minC, withUnit: false)}°',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.ink3, fontSize: 10),
              ),
              const SizedBox(height: 4),
              Text(
                s.t('details'),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavedCitiesList extends StatelessWidget {
  const _SavedCitiesList({
    required this.controller,
    required this.fmt,
    required this.fa,
    required this.onSelected,
  });

  final AppController controller;
  final Fmt fmt;
  final bool fa;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: controller.saved.length,
      onReorder: (oldIndex, newIndex) {
        unawaited(controller.reorderSaved(oldIndex, newIndex));
      },
      itemBuilder: (context, index) {
        final loc = controller.saved[index];
        final isDefault = controller.defaultCityId == loc.id;
        return Padding(
          key: ValueKey('saved-${loc.id}'),
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: Dismissible(
                  key: ValueKey('dismiss-${loc.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      color: p.bad.withAlpha(35),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: p.bad.withAlpha(90)),
                    ),
                    child: Icon(Icons.delete_outline_rounded, color: p.bad),
                  ),
                  confirmDismiss: (_) => showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(s.t('removeCityTitle')),
                      content: Text(s.t('removeCityBody')),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          child: Text(s.t('cancel')),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          child: Text(s.t('remove')),
                        ),
                      ],
                    ),
                  ),
                  onDismissed: (_) async {
                    await controller.removeSaved(loc);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(s.t('removedFromSaved')),
                        action: SnackBarAction(
                          label: s.t('undo'),
                          onPressed: () => controller.addSaved(loc),
                        ),
                      ),
                    );
                  },
                  child: _SavedCityCard(
                    location: loc,
                    summary: controller.summaries[loc.id],
                    loading: controller.isSummaryLoading(loc),
                    fmt: fmt,
                    fa: fa,
                    selected: controller.location?.id == loc.id,
                    onTap: () {
                      unawaited(controller.setLocation(loc));
                      onSelected();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: IconCircle(
                      icon: Icons.drag_handle_rounded,
                      size: 34,
                      iconSize: 18,
                      tooltip: s.t('reorderCity'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  IconCircle(
                    icon: isDefault
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 34,
                    iconSize: 18,
                    color: isDefault ? p.sun : null,
                    tooltip: s.t('setAsDefault'),
                    onTap: () {
                      unawaited(controller.setDefaultCity(loc));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('defaultCitySet'))),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
