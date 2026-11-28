import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'forecast_widgets.dart';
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
                    icon: Icons.storage_rounded,
                    title: s.t('settingsData'),
                  ),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.refresh_rounded,
                    title: s.t('settingsRefresh'),
                    subtitle: s.t('dataBy'),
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
                          value: '2.0.0 (2)',
                          icon: Icons.tag_rounded,
                        ),
                        InfoRow(
                          label: s.t('settingsSource'),
                          value: 'Open-Meteo',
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
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.code_rounded,
                    title: s.t('settingsGithub'),
                    subtitle: 'rmombeni/weather-dashboard-fa',
                    trailing: Icons.open_in_new_rounded,
                    onTap: () async {
                      try {
                        await launchUrl(
                          Uri.parse(
                            'https://github.com/rmombeni/weather-dashboard-fa',
                          ),
                          mode: LaunchMode.externalApplication,
                        );
                      } catch (_) {}
                    },
                  ),
                  const SizedBox(height: 18),
                  const AttributionText(),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      '${s.t('madeWith')} · ${s.t('openSource')}',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: p.ink3),
                    ),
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
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final IconData? trailing;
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
          Icon(
            trailing ?? Icons.chevron_right_rounded,
            size: 20,
            color: p.ink3,
          ),
        ],
      ),
    );
  }
}
