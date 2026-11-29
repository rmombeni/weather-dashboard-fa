import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_info.dart';
import '../l10n/strings.dart';
import '../services/links.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final isDark = context.isDark;
    final sections = <(IconData, String, String)>[
      (
        Icons.my_location_rounded,
        s.t('privacyLocationTitle'),
        s.t('privacyLocationBody'),
      ),
      (Icons.storage_rounded, s.t('privacyDataTitle'), s.t('privacyDataBody')),
      (
        Icons.public_rounded,
        s.t('privacyThirdPartyTitle'),
        s.t('privacyThirdPartyBody'),
      ),
      (
        Icons.verified_user_rounded,
        s.t('privacyPermissionsTitle'),
        s.t('privacyPermissionsBody'),
      ),
      (
        Icons.lock_rounded,
        s.t('privacySecurityTitle'),
        s.t('privacySecurityBody'),
      ),
      (
        Icons.child_care_rounded,
        s.t('privacyChildrenTitle'),
        s.t('privacyChildrenBody'),
      ),
      (
        Icons.update_rounded,
        s.t('privacyChangesTitle'),
        s.t('privacyChangesBody'),
      ),
      (
        Icons.mail_outline_rounded,
        s.t('privacyContactTitle'),
        s.t('privacyContactBody'),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                _PageTopBar(title: s.t('privacyTitle')),
                const SizedBox(height: 14),
                GlassCard(
                  blur: 0,
                  radius: 26,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: p.good.withAlpha(26),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.shield_outlined,
                              color: p.good,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.t('privacyNoAds'),
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.t('privacyUpdated'),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: p.ink3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        s.t('privacyIntro'),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: p.ink2, height: 1.7),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final section in sections) ...[
                  _PrivacySection(
                    icon: section.$1,
                    title: section.$2,
                    body: section.$3,
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                GradientButton(
                  label: s.t('privacyOnline'),
                  icon: Icons.open_in_new_rounded,
                  onPressed: () => openExternal(context, AppInfo.privacyUrl),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => openEmail(context, AppInfo.supportEmail),
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: Text(AppInfo.supportEmail),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    '${AppInfo.nameFa} · ${s.t('version')} ${AppInfo.versionLabel}',
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.ink3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return GlassCard(
      blur: 0,
      shadow: false,
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: p.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: p.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: p.ink2, height: 1.75),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageTopBar extends StatelessWidget {
  const _PageTopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      children: [
        IconCircle(
          icon: Icons.arrow_back_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onTap: () => Navigator.of(context).maybePop(),
          size: 42,
          iconSize: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
          ),
        ),
      ],
    );
  }
}
