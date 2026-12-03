import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/strings.dart';
import '../models/occasion.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'common.dart';
import 'glass.dart';
import 'occasion_art.dart';

Future<void> showOccasionDetails(
  BuildContext context, {
  required OccasionOccurrence occurrence,
  DateTime? now,
}) async {
  await showAppSheet<void>(
    context,
    heightFactor: 0.92,
    child: OccasionDetailsSheet(
      occurrence: occurrence,
      now: now ?? DateTime.now(),
    ),
  );
}

class OccasionDetailsSheet extends StatefulWidget {
  const OccasionDetailsSheet({
    super.key,
    required this.occurrence,
    required this.now,
  });

  final OccasionOccurrence occurrence;
  final DateTime now;

  @override
  State<OccasionDetailsSheet> createState() => _OccasionDetailsSheetState();
}

class _OccasionDetailsSheetState extends State<OccasionDetailsSheet> {
  final GlobalKey _captureKey = GlobalKey();
  bool _sharing = false;

  OccasionOccurrence get occurrence => widget.occurrence;

  DateTime get now => widget.now;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final fa = s.fa;
    final title = occurrence.occasion.title(fa);
    final text = _shareText(s, fa);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.t('occasionDetails'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            IconCircle(
              icon: Icons.close_rounded,
              tooltip: s.t('close'),
              onTap: () => Navigator.of(context).maybePop(),
              size: 40,
              iconSize: 20,
            ),
          ],
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          key: _captureKey,
          child: _OccasionShareCard(occurrence: occurrence, now: now, fa: fa),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ShareAction(
                icon: Icons.share_rounded,
                label: s.t('shareText'),
                onTap: _sharing ? null : () => _shareTextOnly(title, text),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ShareAction(
                icon: Icons.image_rounded,
                label: s.t('shareImage'),
                color: context.colors.accent2,
                onTap: _sharing ? null : () => _shareImage(title, text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _ShareAction(
          icon: Icons.copy_rounded,
          label: s.t('copyText'),
          color: context.colors.good,
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (!context.mounted) return;
            _toast(context, s.t('copied'));
          },
        ),
        if (_sharing) ...[
          const SizedBox(height: 14),
          const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _shareTextOnly(String title, String text) async {
    try {
      await Share.share(text, subject: title);
    } catch (_) {
      if (mounted) _toast(context, context.s.t('shareError'));
    }
  }

  Future<void> _shareImage(String title, String text) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      final fileName =
          'havashenasi-occasion-'
          '${DateTime.now().millisecondsSinceEpoch}.png';
      final data = bytes.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
      await Share.shareXFiles(
        [XFile.fromData(data, name: fileName, mimeType: 'image/png')],
        fileNameOverrides: [fileName],
        text: text,
        subject: title,
      );
    } catch (_) {
      if (mounted) _toast(context, context.s.t('shareError'));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  String _shareText(S s, bool fa) {
    final occasion = occurrence.occasion;
    final buffer = StringBuffer()
      ..writeln(occasion.title(fa))
      ..writeln(
        '${s.t('occasionDate')}: '
        '${formatDate(occurrence.date, fa: fa, withWeekday: true, withYear: true)}',
      )
      ..writeln(
        '${s.t('occasionGregorian')}: '
        '${_gregorianDate(occurrence.date, fa: fa)}',
      );
    final description = _occasionDescription(occurrence, s, fa);
    buffer
      ..writeln(description)
      ..writeln()
      ..write(fa ? 'هواشناسی — HavaShenasi' : 'HavaShenasi');
    return buffer.toString();
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _OccasionShareCard extends StatelessWidget {
  const _OccasionShareCard({
    required this.occurrence,
    required this.now,
    required this.fa,
  });

  final OccasionOccurrence occurrence;
  final DateTime now;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final palette = occasionPalette(occurrence.occasion.theme);
    final ink = palette.ink;
    final days = occurrence.daysUntil(now);
    final status = _statusLabel(s, fa, days);
    final description = _occasionDescription(occurrence, s, fa);
    final themeLabel = _themeLabel(occurrence.occasion.theme, fa);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.from, palette.to],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: palette.to.withAlpha(80),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OccasionArt(
                theme: occurrence.occasion.theme,
                size: 64,
                plain: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status,
                      style: TextStyle(
                        color: ink.withAlpha(210),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      occurrence.occasion.title(fa),
                      style: TextStyle(
                        color: ink,
                        fontSize: 23,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDate(
                        occurrence.date,
                        fa: fa,
                        withWeekday: true,
                        withYear: true,
                      ),
                      style: TextStyle(
                        color: ink.withAlpha(220),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withAlpha(46)),
            ),
            child: Column(
              children: [
                _InfoLine(
                  icon: Icons.event_rounded,
                  label: s.t('occasionDate'),
                  value: formatDate(
                    occurrence.date,
                    fa: fa,
                    withWeekday: true,
                    withYear: true,
                  ),
                  color: ink,
                ),
                _InfoLine(
                  icon: Icons.public_rounded,
                  label: s.t('occasionGregorian'),
                  value: _gregorianDate(occurrence.date, fa: fa),
                  color: ink,
                ),
                _InfoLine(
                  icon: Icons.category_rounded,
                  label: s.t('occasionCategory'),
                  value: themeLabel,
                  color: ink,
                ),
                _InfoLine(
                  icon: occurrence.occasion.isOfficialHoliday
                      ? Icons.flag_rounded
                      : Icons.info_outline_rounded,
                  label: s.t('occasionStatus'),
                  value: occurrence.occasion.isOfficialHoliday
                      ? s.t('occasionOfficial')
                      : s.t('occasionNotOfficial'),
                  color: ink,
                  divider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            description,
            style: TextStyle(color: ink, fontSize: 14, height: 1.85),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.cloud_outlined, size: 14, color: ink.withAlpha(170)),
              const SizedBox(width: 6),
              Text(
                'HavaShenasi · هواشناسی',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: ink.withAlpha(170),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(S s, bool fa, int days) {
    if (days == 0) return s.t('today');
    if (days > 0) {
      return s.t('daysLeft').replaceAll('{n}', formatNumber(days, fa: fa));
    }
    return s
        .t('occasionDaysAgo')
        .replaceAll('{n}', formatNumber(-days, fa: fa));
  }

  String _themeLabel(OccasionTheme theme, bool fa) {
    return switch (theme) {
      OccasionTheme.yalda => fa ? 'شب یلدا' : 'Yalda night',
      OccasionTheme.nowruz => fa ? 'نوروز' : 'Nowruz',
      OccasionTheme.spring => fa ? 'بهار و طبیعت' : 'Spring & nature',
      OccasionTheme.fire => fa ? 'آتش و چهارشنبه‌سوری' : 'Fire festival',
      OccasionTheme.mehregan => fa ? 'مهرگان' : 'Mehregan',
      OccasionTheme.national => fa ? 'ملی' : 'National',
      OccasionTheme.mourning => fa ? 'سوگواری' : 'Mourning',
      OccasionTheme.celebration => fa ? 'جشن و شادی' : 'Celebration',
      OccasionTheme.general => fa ? 'عمومی' : 'General',
    };
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.divider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              Icon(icon, size: 16, color: color.withAlpha(190)),
              const SizedBox(width: 9),
              Text(
                label,
                style: TextStyle(color: color.withAlpha(190), fontSize: 12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (divider) Divider(color: color.withAlpha(40), height: 1),
      ],
    );
  }
}

class _ShareAction extends StatelessWidget {
  const _ShareAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final tint = color ?? p.accent;
    final enabled = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: tint.withAlpha(enabled ? 18 : 8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tint.withAlpha(enabled ? 60 : 24)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: tint.withAlpha(enabled ? 255 : 110)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tint.withAlpha(enabled ? 255 : 110),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _gregorianDate(DateTime date, {required bool fa}) {
  final text =
      '${date.year}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.day.toString().padLeft(2, '0')}';
  return fa ? toFaDigits(text) : text;
}

String _occasionDescription(OccasionOccurrence occurrence, S s, bool fa) {
  final given = occurrence.occasion.description(fa)?.trim();
  if (given != null && given.isNotEmpty) return given;
  return s.t('occasionNoDetails');
}
