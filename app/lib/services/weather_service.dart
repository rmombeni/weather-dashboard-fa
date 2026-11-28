import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_data.dart';

class WeatherException implements Exception {
  WeatherException(this.message, [this.hint]);

  final String message;
  final String? hint;

  @override
  String toString() => message;
}

class _CacheEntry {
  _CacheEntry(this.data, this.createdAt);

  final WeatherData data;
  final DateTime createdAt;
}

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration _cacheTtl = Duration(minutes: 10);
  static const Duration _requestTimeout = Duration(seconds: 15);

  final http.Client _client;
  final Map<String, _CacheEntry> _cache = {};

  Future<WeatherData> fetch(String location) async {
    final trimmed = location.trim();
    final cacheKey = trimmed.toLowerCase();
    final cached = _cache[cacheKey];
    if (cached != null &&
        DateTime.now().difference(cached.createdAt) < _cacheTtl) {
      return cached.data;
    }

    final encoded = Uri.encodeComponent(trimmed).replaceAll('%2C', ',');
    final uri = Uri.parse('https://wttr.in/$encoded?format=j1&lang=fa');

    http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': 'curl/8.0',
              'Accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);
    } on TimeoutException {
      throw WeatherException(
        'ارتباط با سرویس آب و هوا برقرار نشد.',
        'اتصال اینترنت خود را بررسی کنید و دوباره تلاش کنید.',
      );
    } catch (_) {
      throw WeatherException(
        'ارتباط با سرویس آب و هوا برقرار نشد.',
        'اتصال اینترنت خود را بررسی کنید و دوباره تلاش کنید.',
      );
    }

    if (response.statusCode != 200) {
      throw WeatherException(
        'دریافت اطلاعات آب و هوا با خطا مواجه شد.',
        'لطفاً نام شهر را بررسی کنید یا بعداً دوباره تلاش کنید.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw WeatherException(
        'پاسخ سرویس آب و هوا نامعتبر بود.',
        'لطفاً دوباره تلاش کنید.',
      );
    }

    if (decoded is! Map || decoded['current_condition'] == null) {
      throw WeatherException(
        'شهر یافت نشد یا پاسخ سرویس آب و هوا نامعتبر بود.',
        'لطفاً نام شهر را بررسی کنید.',
      );
    }

    final data = WeatherData.fromJson(Map<String, dynamic>.from(decoded));

    if (data.hasCoords) {
      data.fullAddress = await _reverseGeocode(data.latitude!, data.longitude!);
    }

    _cache[cacheKey] = _CacheEntry(data, DateTime.now());
    return data;
  }

  Future<String?> _reverseGeocode(double latitude, double longitude) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
      '?format=jsonv2&lat=$latitude&lon=$longitude&accept-language=fa',
    );
    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': 'WeatherDashboardFa/1.0 (https://github.com/rmombeni/weather-dashboard-fa)',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['display_name'] is String) {
        return decoded['display_name'] as String;
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
