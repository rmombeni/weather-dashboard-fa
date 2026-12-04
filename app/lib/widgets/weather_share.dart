import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/weather_summary.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';
import 'common.dart';
import 'glass.dart';
import 'weather_art.dart';

enum WeatherShareKind { today, weekly }

Future<void> showWeatherShareSheet(
  BuildContext context, {
  required WeatherShareKind kind,
  required WeatherBundle bundle,
  required List<DailyWeather> days,
  required Fmt fmt,
  required bool fa,
}) {
  return showAppSheet<void>(
    context,
    heightFactor: 0.92,
    child: _WeatherShareSheet(
      kind: kind,
      bundle: bundle,
      days: days,
      fmt: fmt,
      fa: fa,
    ),
  );
}

class WeatherShareBar extends StatelessWidget {
  const WeatherShareBar({
    super.key,
    required this.kind,
    required this.bundle,
    required this.fmt,
    required this.fa,
    this.days = const [],
  });

  final WeatherShareKind kind;
  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;
  final List<DailyWeather> days;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    final isToday = kind == WeatherShareKind.today;
    final title = isToday ? s.t('shareTodayTitle') : s.t('shareWeeklyTitle');
    final hint = isToday ? s.t('shareTodayHint') : s.t('shareWeeklyHint');
    final icon = isToday
        ? Icons.wb_sunny_rounded
        : Icons.calendar_month_rounded;
    final subject = isToday
        ? bundle.location.name(fa)
        : '${bundle.location.name(fa)} · ${s.t('weeklyForecast')}';
    final text = isToday
        ? buildWeatherSummary(s: s, bundle: bundle, fmt: fmt, fa: fa)
        : buildWeeklyWeatherSummary(
            s: s,
            bundle: bundle,
            fmt: fmt,
            fa: fa,
            days: days,
          );

    return GlassCard(
      blur: 0,
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.accent.withAlpha(28),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: p.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: p.ink3,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ShareButton(
                  icon: Icons.notes_rounded,
                  label: s.t('shareTextShort'),
                  color: p.accent2,
                  onTap: () => _shareText(context, subject, text),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ShareButton(
                  icon: Icons.image_rounded,
                  label: s.t('shareImageShort'),
                  color: p.accent,
                  onTap: () => showWeatherShareSheet(
                    context,
                    kind: kind,
                    bundle: bundle,
                    days: days,
                    fmt: fmt,
                    fa: fa,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _shareText(
    BuildContext context,
    String subject,
    String text,
  ) async {
    try {
      await Share.share(text, subject: subject);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.s.t('shareError'))),
        );
      }
    }
  }
}

class _WeatherShareSheet extends StatefulWidget {
  const _WeatherShareSheet({
    required this.kind,
    required this.bundle,
    required this.days,
    required this.fmt,
    required this.fa,
  });

  final WeatherShareKind kind;
  final WeatherBundle bundle;
  final List<DailyWeather> days;
  final Fmt fmt;
  final bool fa;

  @override
  State<_WeatherShareSheet> createState() => _WeatherShareSheetState();
}

class _WeatherShareSheetState extends State<_WeatherShareSheet> {
  final GlobalKey _captureKey = GlobalKey();
  bool _sharing = false;

  WeatherShareKind get kind => widget.kind;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.colors;
    final isToday = kind == WeatherShareKind.today;
    final title = isToday ? s.t('shareTodayTitle') : s.t('shareWeeklyTitle');
    final text = isToday
        ? buildWeatherSummary(
            s: s,
            bundle: widget.bundle,
            fmt: widget.fmt,
            fa: widget.fa,
          )
        : buildWeeklyWeatherSummary(
            s: s,
            bundle: widget.bundle,
            fmt: widget.fmt,
            fa: widget.fa,
            days: widget.days,
          );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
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
          child: isToday
              ? _TodayShareCard(
                  bundle: widget.bundle,
                  fmt: widget.fmt,
                  fa: widget.fa,
                )
              : _WeeklyShareCard(
                  bundle: widget.bundle,
                  days: widget.days,
                  fmt: widget.fmt,
                  fa: widget.fa,
                ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ShareButton(
                icon: Icons.notes_rounded,
                label: s.t('shareText'),
                color: p.accent2,
                onTap: _sharing
                    ? null
                    : () => _shareText(context, title, text),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ShareButton(
                icon: Icons.image_rounded,
                label: s.t('shareImage'),
                color: p.accent,
                onTap: _sharing ? null : () => _shareImage(title, text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _ShareButton(
          icon: Icons.copy_rounded,
          label: s.t('copyText'),
          color: p.good,
          onTap: _sharing
              ? null
              : () async {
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

  Future<void> _shareText(
    BuildContext context,
    String subject,
    String text,
  ) async {
    try {
      await Share.share(text, subject: subject);
    } catch (_) {
      if (context.mounted) _toast(context, context.s.t('shareError'));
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
          'havashenasi-${kind.name}-'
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

class _ShareButton extends StatelessWidget {
  const _ShareButton({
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: tint.withAlpha(enabled ? 18 : 8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tint.withAlpha(enabled ? 60 : 24)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: tint.withAlpha(enabled ? 255 : 110)),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tint.withAlpha(enabled ? 255 : 110),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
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

class _SharePill extends StatelessWidget {
  const _SharePill({required this.icon, required this.label, this.tint});

  final IconData icon;
  final String label;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? Colors.white;
    final highlighted = tint != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted ? color.withAlpha(30) : Colors.white.withAlpha(41),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: highlighted
              ? color.withAlpha(110)
              : Colors.white.withAlpha(56),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayShareCard extends StatelessWidget {
  const _TodayShareCard({
    required this.bundle,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final current = bundle.current;
    final today = bundle.today;
    final city = bundle.location.name(fa);
    final date = formatDate(
      today?.date ?? current.time,
      fa: fa,
      withWeekday: true,
      withYear: true,
    );
    final temp = current.tempC == null
        ? '—'
        : '${fmt.temp(current.tempC, withUnit: false)}°';
    final maxC = today?.tempMaxC;
    final minC = today?.tempMinC;
    final chance = today?.precipProbabilityMax;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.hero(p),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded, size: 15, color: p.heroMuted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.heroInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                date,
                style: TextStyle(color: p.heroMuted, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                temp,
                style: TextStyle(
                  color: p.heroInk,
                  fontSize: 62,
                  height: 0.98,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2.5,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        current.info.description(fa),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.heroInk,
                          fontSize: 17,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.t('feelsLike')} ${fmt.temp(current.feelsLikeC)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.heroMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              if (maxC != null)
                _SharePill(
                  icon: Icons.arrow_upward_rounded,
                  label: '${s.t('high')} ${fmt.temp(maxC)}',
                ),
              if (minC != null)
                _SharePill(
                  icon: Icons.arrow_downward_rounded,
                  label: '${s.t('low')} ${fmt.temp(minC)}',
                ),
              if (chance != null)
                _SharePill(
                  icon: Icons.water_drop_rounded,
                  tint: const Color(0xFF9BE7FF),
                  label: '${s.t('chance')} ${fmt.percent(chance)}',
                ),
              if (current.windSpeedKmh != null)
                _SharePill(
                  icon: Icons.air_rounded,
                  label: '${s.t('wind')} ${fmt.wind(current.windSpeedKmh)}',
                ),
              if (current.humidity != null)
                _SharePill(
                  icon: Icons.opacity_rounded,
                  label:
                      '${s.t('humidity')} ${fmt.percent(current.humidity)}',
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withAlpha(46)),
            ),
            child: Text(
              '${s.t('appName')} — HavaShenasi',
              style: TextStyle(
                color: p.heroMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyShareCard extends StatelessWidget {
  const _WeeklyShareCard({
    required this.bundle,
    required this.days,
    required this.fmt,
    required this.fa,
  });

  final WeatherBundle bundle;
  final List<DailyWeather> days;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final s = context.s;
    final range = days.isEmpty
        ? ''
        : '${formatDateShort(days.first.date, fa: fa)} – '
              '${formatDateShort(days.last.date, fa: fa)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.surface, p.surface2],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.accent.withAlpha(28),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  size: 18,
                  color: p.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bundle.location.name(fa),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      range.isEmpty
                          ? s.t('weeklyForecast')
                          : '${s.t('weeklyForecast')} · $range',
                      style: TextStyle(color: p.ink3, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Text(
                s.t('appName'),
                style: TextStyle(
                  color: p.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: p.line),
          for (var i = 0; i < days.length; i++) ...[
            _WeeklyShareRow(
              day: days[i],
              label: _dayLabel(s, days[i]),
              fmt: fmt,
              fa: fa,
            ),
            if (i != days.length - 1) Divider(height: 1, color: p.line),
          ],
          const SizedBox(height: 12),
          Text(
            '${s.t('appName')} — HavaShenasi',
            style: TextStyle(
              color: p.ink3,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(S s, DailyWeather day) {
    final today = bundle.today?.date;
    if (today != null) {
      if (_sameDay(day.date, today)) return s.t('today');
      final tomorrow = DateTime(today.year, today.month, today.day + 1);
      if (_sameDay(day.date, tomorrow)) return s.t('tomorrow');
    }
    return weekdayShort(day.date, fa);
  }
}

class _WeeklyShareRow extends StatelessWidget {
  const _WeeklyShareRow({
    required this.day,
    required this.label,
    required this.fmt,
    required this.fa,
  });

  final DailyWeather day;
  final String label;
  final Fmt fmt;
  final bool fa;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final probability = day.precipProbabilityMax;
    final max = day.tempMaxC == null
        ? '—'
        : '${fmt.temp(day.tempMaxC, withUnit: false)}°';
    final min = day.tempMinC == null
        ? '—'
        : '${fmt.temp(day.tempMinC, withUnit: false)}°';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  formatDateShort(day.date, fa: fa),
                  style: TextStyle(color: p.ink3, fontSize: 10),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 30,
            child: Center(
              child: WeatherGlyph(
                code: day.weatherCode,
                isDay: true,
                size: 20,
              ),
            ),
          ),
          SizedBox(
            width: 46,
            child: probability == null
                ? const SizedBox.shrink()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.water_drop_rounded, size: 10, color: p.rain),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          fmt.percent(probability),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.rain,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              '$max / $min',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: p.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
