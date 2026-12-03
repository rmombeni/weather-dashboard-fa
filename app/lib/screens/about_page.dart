import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_info.dart';
import '../l10n/strings.dart';
import '../services/links.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import 'privacy_page.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final isDark = context.isDark;
    final features = [
      s.t('aboutFeature1'),
      s.t('aboutFeature2'),
      s.t('aboutFeature3'),
      s.t('aboutFeature4'),
      s.t('aboutFeature5'),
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
                _TopBar(title: s.t('aboutTitle')),
                const SizedBox(height: 14),
                GlassCard(
                  radius: 30,
                  child: Column(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: p.accent.withAlpha(70),
                              blurRadius: 26,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/branding/logo.png',
                          filterQuality: FilterQuality.high,
                          semanticLabel: s.t('appName'),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        s.t('appName'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.t('appTagline'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: p.ink3),
                      ),
                      const SizedBox(height: 12),
                      AppPill(
                        icon: Icons.tag_rounded,
                        label: '${s.t('version')} ${AppInfo.versionLabel}',
                        color: p.accent,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        s.t('aboutBody'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: p.ink2, height: 1.8),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _LinkTile(
                  icon: Icons.privacy_tip_outlined,
                  title: s.t('privacy'),
                  subtitle: s.t('privacyNoAds'),
                  color: p.good,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyPage(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _LinkTile(
                  icon: Icons.description_outlined,
                  title: s.t('openSource'),
                  subtitle: 'Flutter · Dart · Open-Meteo',
                  color: p.accent,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: s.t('appName'),
                    applicationVersion: AppInfo.versionLabel,
                    applicationLegalese: '© 2026 Timit — timit.ir',
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: s.t('aboutFeaturesTitle'),
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                ),
                GlassCard(
                  blur: 0,
                  shadow: false,
                  radius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (var i = 0; i < features.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: p.good,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                features[i],
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: p.ink2, height: 1.6),
                              ),
                            ),
                          ],
                        ),
                        if (i != features.length - 1)
                          const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: s.t('dataSourcesTitle'),
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                ),
                GlassCard(
                  blur: 0,
                  shadow: false,
                  radius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('dataSourcesBody'),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: p.ink2, height: 1.7),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SourceLink(
                            label: 'Open-Meteo',
                            url: 'https://open-meteo.com',
                          ),
                          _SourceLink(label: 'wttr.in', url: 'https://wttr.in'),
                          _SourceLink(
                            label: 'Nominatim',
                            url: 'https://nominatim.org',
                          ),
                          _SourceLink(
                            label: 'holidayapi.ir',
                            url: 'https://holidayapi.ir',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: s.t('iranianSourcesTitle'),
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                ),
                GlassCard(
                  blur: 0,
                  shadow: false,
                  radius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('iranianSourcesBody'),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: p.ink2, height: 1.7),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SourceLink(
                            label: 'IRIMO — سازمان هواشناسی',
                            url: 'https://www.irimo.ir',
                          ),
                          _SourceLink(
                            label: 'holidayapi.ir — تقویم ایران',
                            url: 'https://holidayapi.ir',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: s.t('supportTitle'),
                  subtitle: s.t('supportBody'),
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                ),
                _LinkTile(
                  icon: Icons.mail_outline_rounded,
                  title: s.t('emailUs'),
                  subtitle: AppInfo.supportEmail,
                  color: p.rain,
                  onTap: () => openEmail(context, AppInfo.supportEmail),
                ),
                const SizedBox(height: 10),
                _LinkTile(
                  icon: Icons.bug_report_outlined,
                  title: s.t('openIssues'),
                  subtitle: AppInfo.repo.replaceFirst('https://', ''),
                  color: p.warn,
                  onTap: () => openExternal(context, AppInfo.issues),
                ),
                const SizedBox(height: 10),
                _LinkTile(
                  icon: Icons.language_rounded,
                  title: s.t('website'),
                  subtitle: 'timit.ir',
                  color: p.accent2,
                  onTap: () => openExternal(context, AppInfo.website),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Text(
                        s.t('madeBy'),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: p.ink3),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '© 2026 Timit',
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: p.ink3, fontSize: 10),
                      ),
                    ],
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

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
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

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return GlassCard(
      blur: 0,
      shadow: false,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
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
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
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

class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => openExternal(context, url),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: p.accentSoft,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.open_in_new_rounded, size: 12, color: p.accent),
              const SizedBox(width: 5),
              Text(
                label,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.accent, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
