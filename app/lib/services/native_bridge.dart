import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/settings.dart';
import '../utils/format_utils.dart';

class NativeBridge {
  const NativeBridge._();

  static const MethodChannel _channel = MethodChannel('hava/native');

  static Future<void> sync({
    required WeatherBundle? bundle,
    required Settings settings,
  }) async {
    final today = bundle?.today;
    final fmt = Fmt(fa: settings.fa, metric: settings.metric);
    final current = bundle?.current;
    final meta = today == null
        ? ''
        : [
            if (today.tempMaxC != null) '↑ ${fmt.temp(today.tempMaxC)}',
            if (today.tempMinC != null) '↓ ${fmt.temp(today.tempMinC)}',
            if (today.precipProbabilityMax != null)
              '☔ ${fmt.percent(today.precipProbabilityMax)}',
          ].join(' · ');
    try {
      await _channel.invokeMethod<void>('sync', {
        'city': bundle?.location.name(settings.fa) ?? '',
        'temp': current == null ? '—' : fmt.temp(current.tempC),
        'condition':
            current?.info.description(settings.fa) ??
            (settings.fa ? 'هواشناسی' : 'Weather'),
        'meta': meta,
        'lang': settings.language,
        'units': settings.units.name,
        'notifications': settings.notifications,
        'latitude': bundle?.location.latitude,
        'longitude': bundle?.location.longitude,
      });
    } on MissingPluginException {
      // Desktop/test builds do not include the Android bridge.
    } on PlatformException {
      // Widget or notification setup must never break weather loading.
    }
  }

  static Future<bool> requestNotificationPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>(
        'requestNotificationPermission',
      );
      return granted ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> updateWidget() async {
    try {
      await _channel.invokeMethod<void>('refreshWidget');
    } on MissingPluginException {
      // Ignore on platforms without the widget.
    } on PlatformException {
      // Ignore widget update failures.
    }
  }
}
