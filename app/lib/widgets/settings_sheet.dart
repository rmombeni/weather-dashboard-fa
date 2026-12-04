import 'package:flutter/material.dart';

import '../app_info.dart';
import '../l10n/strings.dart';
import '../screens/about_page.dart';
import '../screens/privacy_page.dart';
import '../services/links.dart';
import '../models/weather_source.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import 'common.dart';
import 'glass.dart';

Future<void> showSettingsSheet(BuildContext context) {
  final controller = AppScope.of(context);
  return showAppSheet<void>(
    context,
    heightFactor: 0.92,
    child: _SettingsSheet(controller: controller),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = context.s;
        final p = context.colors;
        final settings = controller.settings;
        return ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            SheetHeader(
              title: s.t('settings'),
              subtitle: s.t('settingsSubtitle'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SettingsSection(
                    icon: Icons.translate_rounded,
                    title: s.t('language'),
                    subtitle: s.t('settingsLanguageHint'),
                  ),
                  const SizedBox(height: 8),
                  AppSegmented<String>(
                    selected: settings.language,
                    onChanged: (value) => controller.setLanguage(value),
                    options: [
                      SegmentedOption(value: 'fa', label: s.t('languageFa')),
                      SegmentedOption(value: 'en', label: s.t('languageEn')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SettingsSection(
                    icon: Icons.brightness_6_rounded,
                    title: s.t('theme'),
                    subtitle: s.t('settingsThemeHint'),
                  ),
                  const SizedBox(height: 8),
                  AppSegmented<ThemeMode>(
                    selected: settings.themeMode,
                    onChanged: (value) => controller.setThemeMode(value),
                    options: [
                      SegmentedOption(
                        value: ThemeMode.system,
                        label: s.t('themeSystem'),
                        icon: Icons.brightness_auto_rounded,
                      ),
                      SegmentedOption(
                        value: ThemeMode.light,
                        label: s.t('themeLight'),
                        icon: Icons.light_mode_rounded,
                      ),
                      SegmentedOption(
                        value: ThemeMode.dark,
                        label: s.t('themeDark'),
                        icon: Icons.dark_mode_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SettingsSection(
                    icon: Icons.straighten_rounded,
                    title: s.t('units'),
                    subtitle: s.t('settingsUnitsHint'),
                  ),
                  const SizedBox(height: 8),
                  AppSegmented<UnitSystem>(
                    selected: settings.units,
                    onChanged: (value) => controller.setUnits(value),
                    options: [
                      SegmentedOption(
                        value: UnitSystem.metric,
                        label: s.t('unitsMetric'),
                      ),
                      SegmentedOption(
                        value: UnitSystem.imperial,
                        label: s.t('unitsImperial'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _SettingsSection(
                    icon: Icons.palette_outlined,
                    title: s.t('settingsAppearance'),
                  ),
                  const SizedBox(height: 8),
                  GlassCard(
                    blur: 0,
                    shadow: false,
                    radius: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        _ToggleTile(
                          icon: Icons.auto_awesome_rounded,
                          title: s.t('materialYou'),
                          subtitle: s.t('materialYouHint'),
                          value: settings.materialYou,
                          onChanged: controller.setMaterialYou,
                        ),
                        Divider(height: 1, color: p.line, indent: 52),
                        _ToggleTile(
                          icon: Icons.wb_twilight_rounded,
                          title: s.t('followSun'),
                          subtitle: s.t('followSunHint'),
                          value: settings.followSun,
                          onChanged: controller.setFollowSun,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SettingsSection(
                    icon: Icons.notifications_active_outlined,
                    title: s.t('notifications'),
                    subtitle: s.t('notificationsHint'),
                  ),
                  const SizedBox(height: 8),
                  GlassCard(
                    blur: 0,
                    shadow: false,
                    radius: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: _ToggleTile(
                      icon: Icons.notifications_rounded,
                      title: s.t('notifications'),
                      subtitle: s.t('notificationsHint'),
                      value: settings.notifications,
                      onChanged: controller.setNotifications,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SettingsSection(
                    icon: Icons.cloud_queue_rounded,
                    title: s.t('weatherSource'),
                    subtitle: s.t('weatherSourceHint'),
                  ),
                  const SizedBox(height: 8),
                  _SourceSelector(controller: controller),
                  const SizedBox(height: 6),
                  Text(
                    s.t('sourceChangeHint'),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3),
                  ),
                  const SizedBox(height: 24),
                  _SettingsSection(
                    icon: Icons.storage_rounded,
                    title: s.t('settingsData'),
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.refresh_rounded,
                    title: s.t('settingsRefresh'),
                    onTap: () => controller.refresh(force: true),
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.delete_sweep_rounded,
                    title: s.t('settingsClearCache'),
                    subtitle: s.t('settingsCacheHint'),
                    onTap: () async {
                      await controller.clearCache();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.t('cacheCleared'))),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  _SettingsSection(
                    icon: Icons.info_outline_rounded,
                    title: s.t('settingsAbout'),
                  ),
                  const SizedBox(height: 8),
                  GlassCard(
                    blur: 0,
                    shadow: false,
                    radius: 20,
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: Column(
                      children: [
                        InfoRow(
                          label: s.t('settingsVersion'),
                          value: AppInfo.versionLabel,
                          icon: Icons.tag_rounded,
                        ),
                        InfoRow(
                          label: s.t('settingsSource'),
                          value: controller.source.name(controller.fa),
                          icon: Icons.cloud_rounded,
                        ),
                        InfoRow(
                          label: s.t('language'),
                          value: settings.fa ? 'فارسی' : 'English',
                          icon: Icons.translate_rounded,
                          divider: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    icon: Icons.info_outline_rounded,
                    title: s.t('aboutTitle'),
                    subtitle: s.t('aboutSubtitle'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AboutPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.privacy_tip_outlined,
                    title: s.t('privacy'),
                    subtitle: s.t('privacyNoAds'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PrivacyPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.bug_report_outlined,
                    title: s.t('supportTitle'),
                    subtitle: s.t('supportBody'),
                    onTap: () => openExternal(context, AppInfo.issues),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SourceSelector extends StatelessWidget {
  const _SourceSelector({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final fa = controller.fa;
    final selected = controller.settings.sourceId;
    return GlassCard(
      blur: 0,
      shadow: false,
      radius: 22,
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          for (var i = 0; i < weatherSources.length; i++) ...[
            _SourceTile(
              source: weatherSources[i],
              selected: weatherSources[i].id == selected,
              fa: fa,
              enabled: !controller.loading,
              onTap: () => controller.setSource(weatherSources[i].id),
            ),
            if (i != weatherSources.length - 1) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.source,
    required this.selected,
    required this.fa,
    required this.enabled,
    required this.onTap,
  });

  final WeatherSourceInfo source;
  final bool selected;
  final bool fa;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
        decoration: BoxDecoration(
          color: selected ? p.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? p.accent.withAlpha(130) : p.line,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? p.accent.withAlpha(30) : p.line,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_rounded,
                size: 16,
                color: selected ? p.accent : p.ink3,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          source.name(fa),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: selected ? p.accent : p.ink,
                              ),
                        ),
                      ),
                      if (source.recommended) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.accent.withAlpha(28),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.t('sourceRecommended'),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: p.accent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    source.description(fa),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3, height: 1.45),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _SourceChip(
                        text:
                            '${formatNumber(source.maxDays, fa: fa)} ${s.t('day')}',
                      ),
                      if (source.hasAirQuality)
                        _SourceChip(text: s.t('airQuality')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: selected ? p.accent : p.ink3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: p.line,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: p.ink2, fontSize: 9),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: p.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: p.accentSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: p.accent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.ink3),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return GlassCard(
      blur: 0,
      shadow: false,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: p.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3),
                  ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: p.ink3),
        ],
      ),
    );
  }
}
