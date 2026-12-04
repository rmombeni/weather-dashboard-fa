import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../utils/format_utils.dart';
import '../utils/jalali.dart';

String buildWeatherSummary({
  required S s,
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
}) {
  final current = bundle.current;
  final today = bundle.today;
  final lines = <String>[
    '${s.t('appName')} · ${bundle.location.name(fa)}',
    formatDate(
      today?.date ?? current.time,
      fa: fa,
      withWeekday: true,
      withYear: true,
    ),
    '${fmt.temp(current.tempC)} · ${current.info.description(fa)}',
  ];

  if (current.feelsLikeC != null) {
    lines.add('${s.t('feelsLike')}: ${fmt.temp(current.feelsLikeC)}');
  }

  final maxC = today?.tempMaxC;
  final minC = today?.tempMinC;
  final chance = today?.precipProbabilityMax;
  final dayParts = <String>[
    if (maxC != null) '${s.t('high')} ${fmt.temp(maxC)}',
    if (minC != null) '${s.t('low')} ${fmt.temp(minC)}',
    if (chance != null) '${s.t('chance')} ${fmt.percent(chance)}',
  ];
  if (dayParts.isNotEmpty) lines.add(dayParts.join(' · '));

  final extraParts = <String>[
    if (current.windSpeedKmh != null)
      '${s.t('wind')} ${fmt.wind(current.windSpeedKmh)}',
    if (current.humidity != null)
      '${s.t('humidity')} ${fmt.percent(current.humidity)}',
    if (current.uvIndex != null)
      '${s.t('uvIndex')} ${fmt.n(current.uvIndex, decimals: 1)}',
  ];
  if (extraParts.isNotEmpty) lines.add(extraParts.join(' · '));

  lines
    ..add('')
    ..add('${s.t('appName')} — HavaShenasi');
  return lines.join('\n');
}

String buildWeeklyWeatherSummary({
  required S s,
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
  required List<DailyWeather> days,
}) {
  final lines = <String>[
    '${s.t('appName')} · ${bundle.location.name(fa)}',
    s.t('weeklyForecast'),
  ];
  for (final day in days) {
    final parts = <String>[
      '${weekday(day.date, fa)} ${formatDateShort(day.date, fa: fa)}',
      day.info.description(fa),
      _tempRange(fmt, day),
      if (day.precipProbabilityMax != null)
        '${s.t('chance')} ${fmt.percent(day.precipProbabilityMax)}',
    ];
    lines.add(parts.join(' · '));
  }
  lines
    ..add('')
    ..add('${s.t('appName')} — HavaShenasi');
  return lines.join('\n');
}

String _tempRange(Fmt fmt, DailyWeather day) {
  final max = day.tempMaxC == null
      ? '—'
      : '${fmt.temp(day.tempMaxC, withUnit: false)}°';
  final min = day.tempMinC == null
      ? '—'
      : '${fmt.temp(day.tempMinC, withUnit: false)}°';
  return '$max / $min';
}

Future<void> shareWeatherSummary(
  BuildContext context, {
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
}) async {
  final text = buildWeatherSummary(
    s: context.s,
    bundle: bundle,
    fmt: fmt,
    fa: fa,
  );
  try {
    await Share.share(text, subject: bundle.location.name(fa));
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.s.t('shareError'))));
  }
}

Future<void> copyWeatherSummary(
  BuildContext context, {
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
}) async {
  final text = buildWeatherSummary(
    s: context.s,
    bundle: bundle,
    fmt: fmt,
    fa: fa,
  );
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.s.t('copied'))));
}
