import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';
import '../models/weather_source.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  ApiException(this.key, {this.detail, this.statusCode});

  final String key;
  final String? detail;
  final int? statusCode;

  @override
  String toString() => 'ApiException($key${detail == null ? '' : ': $detail'})';
}

class _CacheEntry {
  _CacheEntry(this.value, this.createdAt);

  final dynamic value;
  final DateTime createdAt;
}

class _FetchedWeather {
  _FetchedWeather(this.bundle, this.snapshot);

  final WeatherBundle bundle;
  final Map<String, dynamic> snapshot;
}

class WeatherApi {
  WeatherApi({http.Client? client, StorageService? storage})
    : _client = client ?? http.Client(),
      _storage = storage;

  static const Duration _cacheTtl = Duration(minutes: 10);
  static const Duration _searchTtl = Duration(minutes: 5);

  final http.Client _client;
  final StorageService? _storage;
  final Map<String, _CacheEntry> _cache = {};
  final Map<String, _CacheEntry> _climateCache = {};

  static const Map<String, String> _headers = {
    'User-Agent': 'HavaShenasi/2.4 (+https://github.com/rmombeni/weather-dashboard-fa; info@timit.ir)',
    'Accept': 'application/json',
  };

  Future<WeatherBundle> fetchWeather(
    GeoLocation location, {
    required WeatherSourceInfo source,
    bool force = false,
  }) async {
    final key = 'weather:${source.id}:${location.id}';
    final cached = _cache[key];
    if (!force &&
        cached != null &&
        DateTime.now().difference(cached.createdAt) < _cacheTtl) {
      return cached.value as WeatherBundle;
    }

    final persisted = _loadPersisted(key, location);
    if (!force &&
        persisted != null &&
        DateTime.now().difference(persisted.fetchedAt) < _cacheTtl) {
      _put(key, persisted);
      return persisted;
    }

    final fetched = await _fetchWithFallback(location, source);
    _put(key, fetched.bundle);
    unawaited(_persist(key, fetched));
    return fetched.bundle;
  }

  Future<ClimateComparison?> fetchClimate(
    GeoLocation location,
    List<DateTime> forecastDays, {
    bool force = false,
  }) async {
    if (forecastDays.isEmpty) return null;
    final first = forecastDays.first;
    final last = forecastDays.last;
    final key =
        'climate:${location.id}:${first.year}-${first.month}-${first.day}:${last.month}-${last.day}';
    final cached = _climateCache[key];
    if (!force &&
        cached != null &&
        DateTime.now().difference(cached.createdAt) <
            const Duration(hours: 6)) {
      return cached.value as ClimateComparison?;
    }

    const years = 5;
    final requests = <Future<Map<String, dynamic>>>[];
    for (var offset = 1; offset <= years; offset++) {
      final year = first.year - offset;
      final startDate = _dateForYear(first, year);
      final endDate = _dateForYear(last, year);
      if (startDate == null || endDate == null) continue;
      final end = endDate.isBefore(startDate) ? startDate : endDate;
      requests.add(
        _getJson(
          _archiveUri(location, startDate, end),
          timeout: const Duration(seconds: 18),
        ).catchError((_) => <String, dynamic>{}),
      );
    }
    if (requests.isEmpty) return null;
    final results = await Future.wait(requests);

    var maxSum = 0.0;
    var minSum = 0.0;
    var precipSum = 0.0;
    var maxCount = 0;
    var minCount = 0;
    var precipCount = 0;

    for (final json in results) {
      final daily = json['daily'];
      if (daily is! Map) continue;
      final map = Map<String, dynamic>.from(daily);
      for (final value in (map['temperature_2m_max'] as List?) ?? const []) {
        final number = _asDouble(value);
        if (number != null) {
          maxSum += number;
          maxCount++;
        }
      }
      for (final value in (map['temperature_2m_min'] as List?) ?? const []) {
        final number = _asDouble(value);
        if (number != null) {
          minSum += number;
          minCount++;
        }
      }
      for (final value in (map['precipitation_sum'] as List?) ?? const []) {
        final number = _asDouble(value);
        if (number != null) {
          precipSum += number;
          precipCount++;
        }
      }
    }

    if (maxCount == 0 && minCount == 0 && precipCount == 0) {
      return null;
    }
    final comparison = ClimateComparison(
      years: years,
      days: forecastDays.length,
      normalMaxC: maxCount == 0 ? null : maxSum / maxCount,
      normalMinC: minCount == 0 ? null : minSum / minCount,
      normalPrecipMm: precipCount == 0 ? null : precipSum / precipCount,
    );
    _climateCache[key] = _CacheEntry(comparison, DateTime.now());
    if (_climateCache.length > 24) {
      final entries = _climateCache.entries.toList()
        ..sort((a, b) => a.value.createdAt.compareTo(b.value.createdAt));
      for (final entry in entries.take(_climateCache.length - 24)) {
        _climateCache.remove(entry.key);
      }
    }
    return comparison;
  }

  Future<_FetchedWeather> _fetchWithFallback(
    GeoLocation location,
    WeatherSourceInfo source,
  ) async {
    try {
      return switch (source.kind) {
        WeatherSourceKind.openMeteo => await _fetchOpenMeteo(location, source),
        WeatherSourceKind.wttr => await _fetchWttr(location),
      };
    } catch (error) {
      try {
        if (source.kind == WeatherSourceKind.wttr) {
          return await _fetchOpenMeteo(
            location,
            weatherSourceById('open_meteo_best'),
          );
        }
        return await _fetchWttr(location);
      } catch (_) {
        throw error;
      }
    }
  }

  void _put(String key, dynamic value) {
    _cache[key] = _CacheEntry(value, DateTime.now());
    const limit = 80;
    if (_cache.length <= limit) return;
    final entries = _cache.entries.toList()
      ..sort((a, b) => a.value.createdAt.compareTo(b.value.createdAt));
    for (final entry in entries.take(_cache.length - limit)) {
      _cache.remove(entry.key);
    }
  }

  WeatherBundle? cachedWeather(GeoLocation location, WeatherSourceInfo source) {
    final key = 'weather:${source.id}:${location.id}';
    final cached = _cache[key];
    if (cached != null) return cached.value as WeatherBundle;
    final persisted = _loadPersisted(key, location);
    if (persisted != null) {
      _put(key, persisted);
    }
    return persisted;
  }

  Future<_FetchedWeather> _fetchOpenMeteo(
    GeoLocation location,
    WeatherSourceInfo source,
  ) async {
    try {
      return await _fetchOpenMeteoInternal(
        location,
        source,
        includeMinutely: true,
      );
    } on ApiException catch (error) {
      if (error.statusCode != 400) rethrow;
      return _fetchOpenMeteoInternal(location, source, includeMinutely: false);
    }
  }

  Future<_FetchedWeather> _fetchOpenMeteoInternal(
    GeoLocation location,
    WeatherSourceInfo source, {
    required bool includeMinutely,
  }) async {
    final forecastFuture = _getJson(
      _forecastUri(location, source, includeMinutely: includeMinutely),
      timeout: const Duration(seconds: 15),
    );
    final airFuture = _getJson(
      _airUri(location),
      timeout: const Duration(seconds: 8),
    ).catchError((_) => <String, dynamic>{});

    final results = await Future.wait<Map<String, dynamic>>([
      forecastFuture,
      airFuture,
    ]);
    final bundle = WeatherBundle.fromOpenMeteo(
      results[0],
      results[1].isEmpty ? null : results[1],
      location,
    );
    return _FetchedWeather(bundle, {
      'kind': 'openMeteo',
      'forecast': results[0],
      'air': results[1],
    });
  }

  Future<_FetchedWeather> _fetchWttr(GeoLocation location) async {
    final weatherFuture = _getJson(
      _wttrUri(location),
      timeout: const Duration(seconds: 15),
    );
    final airFuture = _getJson(
      _airUri(location),
      timeout: const Duration(seconds: 8),
    ).catchError((_) => <String, dynamic>{});

    final results = await Future.wait<Map<String, dynamic>>([
      weatherFuture,
      airFuture,
    ]);
    if (results[0]['current_condition'] is! List ||
        results[0]['weather'] is! List) {
      throw ApiException('invalidData');
    }
    final bundle = WeatherBundle.fromWttr(
      results[0],
      results[1].isEmpty ? null : results[1],
      location,
    );
    return _FetchedWeather(bundle, {
      'kind': 'wttr',
      'forecast': results[0],
      'air': results[1],
    });
  }

  WeatherBundle? _loadPersisted(String key, GeoLocation location) {
    final storage = _storage;
    if (storage == null) return null;
    final snapshot = storage.loadWeatherSnapshot(key);
    if (snapshot == null) return null;
    try {
      final forecast = snapshot['forecast'];
      if (forecast is! Map) return null;
      final forecastMap = Map<String, dynamic>.from(forecast);
      final rawAir = snapshot['air'];
      final airMap = rawAir is Map ? Map<String, dynamic>.from(rawAir) : null;
      final savedAt = _millis(snapshot['savedAt']) ?? DateTime.now();
      if (snapshot['kind'] == 'wttr') {
        return WeatherBundle.fromWttr(
          forecastMap,
          airMap,
          location,
          fetchedAt: savedAt,
        );
      }
      return WeatherBundle.fromOpenMeteo(
        forecastMap,
        airMap,
        location,
        fetchedAt: savedAt,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _persist(String key, _FetchedWeather fetched) async {
    final storage = _storage;
    if (storage == null) return;
    try {
      await storage.saveWeatherSnapshot(key, {
        ...fetched.snapshot,
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (_) {
      // Caching is best-effort; never fail a successful fetch because of it.
    }
  }

  Future<CitySummary> fetchSummary(
    GeoLocation location, {
    required WeatherSourceInfo source,
    bool force = false,
  }) async {
    final key = 'summary:${source.id}:${location.id}';
    final cached = _cache[key];
    if (!force &&
        cached != null &&
        DateTime.now().difference(cached.createdAt) < _cacheTtl) {
      return cached.value as CitySummary;
    }

    final CitySummary summary;
    if (source.kind == WeatherSourceKind.openMeteo) {
      final json = await _getJson(
        _summaryUri(location, source),
        timeout: const Duration(seconds: 15),
      );
      summary = CitySummary.fromForecast(json, location);
    } else {
      final bundle = await fetchWeather(location, source: source, force: force);
      summary = CitySummary.fromBundle(bundle);
    }
    _put(key, summary);
    return summary;
  }

  Future<List<GeoLocation>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];
    final key = 'search:${trimmed.toLowerCase()}';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.createdAt) < _searchTtl) {
      return cached.value as List<GeoLocation>;
    }

    List<Map<String, dynamic>> faResults = const [];
    List<Map<String, dynamic>> enResults = const [];
    Object? firstError;
    try {
      faResults = await _searchLang(trimmed, 'fa');
    } catch (error) {
      firstError ??= error;
    }
    try {
      enResults = await _searchLang(trimmed, 'en');
    } catch (error) {
      firstError ??= error;
    }
    if (faResults.isEmpty && enResults.isEmpty) {
      if (firstError is ApiException) throw firstError;
      throw ApiException('notFound');
    }

    final merged = _mergeSearch(faResults, enResults);
    _put(key, merged);
    return merged;
  }

  Future<GeoLocation> reverse(double latitude, double longitude) async {
    final key =
        'reverse:${latitude.toStringAsFixed(3)},${longitude.toStringAsFixed(3)}';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.createdAt) < _cacheTtl) {
      return cached.value as GeoLocation;
    }

    Map<String, dynamic>? fa;
    Map<String, dynamic>? en;
    Object? firstError;
    try {
      fa = await _reverseLang(latitude, longitude, 'fa');
    } catch (error) {
      firstError ??= error;
    }
    try {
      en = await _reverseLang(latitude, longitude, 'en');
    } catch (error) {
      firstError ??= error;
    }
    if (fa == null && en == null) {
      if (firstError is ApiException) throw firstError;
      throw ApiException('network');
    }

    final faAddress = _asMap(fa?['address']);
    final enAddress = _asMap(en?['address']);
    const nameKeys = [
      'city',
      'town',
      'village',
      'municipality',
      'hamlet',
      'suburb',
      'county',
      'state',
      'name',
    ];
    final faName = _firstNonEmpty([
      _pick(faAddress, nameKeys),
      _string(fa?['name']),
      _pick(enAddress, nameKeys),
      _string(en?['name']),
      _firstPart(fa?['display_name']),
      _firstPart(en?['display_name']),
      '—',
    ]);
    final enName = _firstNonEmpty([
      _pick(enAddress, nameKeys),
      _string(en?['name']),
      _pick(faAddress, nameKeys),
      _string(fa?['name']),
      _firstPart(en?['display_name']),
      _firstPart(fa?['display_name']),
      faName,
    ]);
    final faCountry = _firstNonEmpty([
      _pick(faAddress, const ['country']),
      _pick(enAddress, const ['country']),
      '',
    ]);
    final enCountry = _firstNonEmpty([
      _pick(enAddress, const ['country']),
      _pick(faAddress, const ['country']),
      faCountry,
    ]);
    final faAdmin = _firstNonEmpty([
      _pick(faAddress, const ['state', 'county', 'region', 'municipality']),
      _pick(enAddress, const ['state', 'county', 'region', 'municipality']),
      '',
    ]);
    final enAdmin = _firstNonEmpty([
      _pick(enAddress, const ['state', 'county', 'region', 'municipality']),
      _pick(faAddress, const ['state', 'county', 'region', 'municipality']),
      faAdmin,
    ]);

    final location = GeoLocation(
      id: 'gps:${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}',
      nameFa: faName,
      nameEn: enName,
      countryFa: faCountry,
      countryEn: enCountry,
      adminFa: faAdmin,
      adminEn: enAdmin,
      latitude: latitude,
      longitude: longitude,
    );
    _put(key, location);
    return location;
  }

  void clearCache() {
    _cache.clear();
    _climateCache.clear();
  }

  void dispose() => _client.close();

  Uri _forecastUri(
    GeoLocation location,
    WeatherSourceInfo source, {
    bool includeMinutely = true,
  }) => Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': location.latitude.toString(),
    'longitude': location.longitude.toString(),
    'current': [
      'temperature_2m',
      'relative_humidity_2m',
      'apparent_temperature',
      'is_day',
      'precipitation',
      'rain',
      'showers',
      'snowfall',
      'weather_code',
      'cloud_cover',
      'pressure_msl',
      'surface_pressure',
      'wind_speed_10m',
      'wind_direction_10m',
      'wind_gusts_10m',
    ].join(','),
    'hourly': [
      'temperature_2m',
      'relative_humidity_2m',
      'dew_point_2m',
      'apparent_temperature',
      'precipitation_probability',
      'precipitation',
      'rain',
      'showers',
      'snowfall',
      'snow_depth',
      'weather_code',
      'pressure_msl',
      'surface_pressure',
      'cloud_cover',
      'visibility',
      'wind_speed_10m',
      'wind_direction_10m',
      'wind_gusts_10m',
      'uv_index',
      'is_day',
      'shortwave_radiation',
    ].join(','),
    'daily': [
      'weather_code',
      'temperature_2m_max',
      'temperature_2m_min',
      'apparent_temperature_max',
      'apparent_temperature_min',
      'sunrise',
      'sunset',
      'daylight_duration',
      'sunshine_duration',
      'uv_index_max',
      'uv_index_clear_sky_max',
      'precipitation_sum',
      'rain_sum',
      'showers_sum',
      'snowfall_sum',
      'precipitation_hours',
      'precipitation_probability_max',
      'wind_speed_10m_max',
      'wind_gusts_10m_max',
      'wind_direction_10m_dominant',
      'shortwave_radiation_sum',
      'et0_fao_evapotranspiration',
    ].join(','),
    if (includeMinutely) ...{
      'minutely_15': ['precipitation', 'rain', 'showers', 'snowfall'].join(','),
      'forecast_minutely_15': '8',
    },
    'timezone': 'auto',
    'forecast_days': '7',
    if (source.model != null && source.model != 'best_match')
      'models': source.model!,
    'temperature_unit': 'celsius',
    'wind_speed_unit': 'kmh',
    'precipitation_unit': 'mm',
  });

  Uri _summaryUri(GeoLocation location, WeatherSourceInfo source) =>
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
        'current': [
          'temperature_2m',
          'relative_humidity_2m',
          'apparent_temperature',
          'is_day',
          'weather_code',
        ].join(','),
        'daily': [
          'weather_code',
          'temperature_2m_max',
          'temperature_2m_min',
          'precipitation_probability_max',
        ].join(','),
        'timezone': 'auto',
        'forecast_days': '1',
        if (source.model != null && source.model != 'best_match')
          'models': source.model!,
      });

  Uri _archiveUri(GeoLocation location, DateTime start, DateTime end) =>
      Uri.https('archive-api.open-meteo.com', '/v1/archive', {
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
        'start_date': _dateParam(start),
        'end_date': _dateParam(end),
        'daily': [
          'temperature_2m_max',
          'temperature_2m_min',
          'precipitation_sum',
        ].join(','),
        'timezone': 'auto',
      });

  Uri _wttrUri(GeoLocation location) => Uri.https(
    'wttr.in',
    '/${location.latitude.toStringAsFixed(4)},${location.longitude.toStringAsFixed(4)}',
    {'format': 'j1'},
  );

  Uri _airUri(GeoLocation location) =>
      Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
        'current': [
          'european_aqi',
          'us_aqi',
          'pm10',
          'pm2_5',
          'carbon_monoxide',
          'nitrogen_dioxide',
          'sulphur_dioxide',
          'ozone',
        ].join(','),
        'hourly': ['pm10', 'pm2_5', 'european_aqi'].join(','),
        'timezone': 'auto',
        'forecast_days': '2',
      });

  Future<List<Map<String, dynamic>>> _searchLang(
    String query,
    String language,
  ) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '10',
      'language': language,
      'format': 'json',
    });
    final json = await _getJson(uri, timeout: const Duration(seconds: 15));
    final results = json['results'];
    if (results is! List) return const [];
    return results
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> _reverseLang(
    double latitude,
    double longitude,
    String language,
  ) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'accept-language': language,
      'zoom': '10',
      'addressdetails': '1',
    });
    final json = await _getJson(uri, timeout: const Duration(seconds: 12));
    if (json['error'] != null) throw ApiException('notFound');
    return json;
  }

  DateTime? _dateForYear(DateTime source, int year) {
    if (source.month == 2 && source.day == 29) {
      final leap = DateTime(year, 2, 29);
      if (leap.month != 2) return null;
      return leap;
    }
    return DateTime(year, source.month, source.day);
  }

  String _dateParam(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    http.Response response;
    try {
      response = await _client.get(uri, headers: _headers).timeout(timeout);
    } on TimeoutException {
      throw ApiException('timeout');
    } catch (_) {
      throw ApiException('network');
    }
    if (response.statusCode == 404) {
      throw ApiException('notFound', statusCode: 404);
    }
    if (response.statusCode != 200) {
      throw ApiException(
        'server',
        statusCode: response.statusCode,
        detail: 'HTTP ${response.statusCode}',
      );
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw ApiException('invalidData');
    }
    if (decoded is! Map) throw ApiException('invalidData');
    return Map<String, dynamic>.from(decoded);
  }

  List<GeoLocation> _mergeSearch(
    List<Map<String, dynamic>> faResults,
    List<Map<String, dynamic>> enResults,
  ) {
    final merged = <String, Map<String, Map<String, dynamic>>>{};
    String keyOf(Map<String, dynamic> item) {
      final lat = _number(item['latitude']);
      final lon = _number(item['longitude']);
      if (lat != null && lon != null) {
        return '${lat.toStringAsFixed(3)},${lon.toStringAsFixed(3)}';
      }
      return 'id:${_string(item['id']) ?? item.hashCode}';
    }

    for (final item in faResults) {
      merged.putIfAbsent(keyOf(item), () => {})['fa'] = item;
    }
    for (final item in enResults) {
      merged.putIfAbsent(keyOf(item), () => {})['en'] = item;
    }

    final out = <GeoLocation>[];
    for (final entry in merged.entries) {
      final fa = entry.value['fa'];
      final en = entry.value['en'];
      final base = en ?? fa;
      if (base == null) continue;
      final latitude = _number(base['latitude'])?.toDouble();
      final longitude = _number(base['longitude'])?.toDouble();
      if (latitude == null || longitude == null) continue;
      final nameFa = _firstNonEmpty([
        _string(fa?['name']),
        _string(en?['name']),
        '—',
      ]);
      final nameEn = _firstNonEmpty([
        _string(en?['name']),
        _string(fa?['name']),
        nameFa,
      ]);
      final countryFa = _firstNonEmpty([
        _string(fa?['country']),
        _string(en?['country']),
        '',
      ]);
      final countryEn = _firstNonEmpty([
        _string(en?['country']),
        _string(fa?['country']),
        countryFa,
      ]);
      final adminFa = _firstNonEmpty([
        _string(fa?['admin1']),
        _string(en?['admin1']),
        '',
      ]);
      final adminEn = _firstNonEmpty([
        _string(en?['admin1']),
        _string(fa?['admin1']),
        adminFa,
      ]);
      out.add(
        GeoLocation(
          id: 'om:${_string(base['id']) ?? entry.key}',
          nameFa: nameFa,
          nameEn: nameEn,
          countryFa: countryFa,
          countryEn: countryEn,
          adminFa: adminFa,
          adminEn: adminEn,
          latitude: latitude,
          longitude: longitude,
          timezone: _string(base['timezone']),
          population: _integer(base['population']),
          elevation: _number(base['elevation'])?.toDouble(),
        ),
      );
    }
    out.sort((a, b) {
      final byPopulation = (b.population ?? 0).compareTo(a.population ?? 0);
      if (byPopulation != 0) return byPopulation;
      return a.nameEn.toLowerCase().compareTo(b.nameEn.toLowerCase());
    });
    return out;
  }
}

num? _number(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return num.tryParse(text);
}

int? _integer(dynamic value) => _number(value)?.round();

DateTime? _millis(dynamic value) {
  final number = _number(value);
  if (number == null) return null;
  return DateTime.fromMillisecondsSinceEpoch(number.toInt());
}

String? _string(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty || text == 'null' ? null : text;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

String _pick(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = _string(map[key]);
    if (value != null && value.isNotEmpty) return value;
  }
  return '';
}

String _firstNonEmpty(List<String?> values) {
  for (final value in values) {
    if (value != null && value.isNotEmpty) return value;
  }
  return '';
}

String _firstPart(dynamic value) {
  final text = _string(value);
  if (text == null) return '';
  for (final part in text.split(',')) {
    final trimmed = part.trim();
    if (trimmed.isNotEmpty) return trimmed;
  }
  return '';
}
