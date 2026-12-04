import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../utils/format_utils.dart';

String buildWeatherSummary({
  required S s,
  required WeatherBundle bundle,
  required Fmt fmt,
  required bool fa,
}) {
  final city = bundle.location.name(fa);
  final temp = fmt.temp(bundle.current.tempC);
  final desc = bundle.current.info.description(fa);
  return s
      .t('weatherSummary')
      .replaceAll('{city}', city)
      .replaceAll('{temp}', temp)
      .replaceAll('{desc}', desc);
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
