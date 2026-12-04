import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../models/weather_source.dart';
import '../state/settings.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kLanguage = 'settings.language';
  static const _kTheme = 'settings.theme';
  static const _kUnits = 'settings.units';
  static const _kSource = 'settings.source';
  static const _kSaved = 'saved.locations';
  static const _kLast = 'last.location';
  static const _kDefaultCity = 'default.location';
  static const _kSearchHistory = 'search.history';
  static const _kMaterialYou = 'settings.materialYou';
  static const _kFollowSun = 'settings.followSun';
  static const _kNotifications = 'settings.notifications';
  static const _kOccasionsPrefix = 'occasions.';
  static const _kWeatherPrefix = 'cache.weather.';

  bool hasExplicitLanguage() => _prefs.containsKey(_kLanguage);

  Settings loadSettings() {
    final language = _prefs.getString(_kLanguage) == 'en' ? 'en' : 'fa';
    final theme = switch (_prefs.getString(_kTheme)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final units = _prefs.getString(_kUnits) == 'imperial'
        ? UnitSystem.imperial
        : UnitSystem.metric;
    final sourceId = weatherSourceById(_prefs.getString(_kSource)).id;
    return Settings(
      language: language,
      themeMode: theme,
      units: units,
      sourceId: sourceId,
      materialYou: _prefs.getBool(_kMaterialYou) ?? true,
      followSun: _prefs.getBool(_kFollowSun) ?? false,
      notifications: _prefs.getBool(_kNotifications) ?? false,
    );
  }

  Future<void> saveSettings(Settings settings) async {
    await _prefs.setString(_kLanguage, settings.language);
    await _prefs.setString(_kTheme, switch (settings.themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    await _prefs.setString(
      _kUnits,
      settings.units == UnitSystem.imperial ? 'imperial' : 'metric',
    );
    await _prefs.setString(_kSource, settings.sourceId);
    await _prefs.setBool(_kMaterialYou, settings.materialYou);
    await _prefs.setBool(_kFollowSun, settings.followSun);
    await _prefs.setBool(_kNotifications, settings.notifications);
  }

  List<GeoLocation> loadSaved() {
    final raw = _prefs.getString(_kSaved);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final out = <GeoLocation>[];
      for (final item in decoded) {
        if (item is Map) {
          out.add(GeoLocation.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSaved(List<GeoLocation> locations) async {
    final raw = jsonEncode(locations.map((e) => e.toJson()).toList());
    await _prefs.setString(_kSaved, raw);
  }

  GeoLocation? loadLastLocation() {
    final raw = _prefs.getString(_kLast);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return GeoLocation.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveLastLocation(GeoLocation? location) async {
    if (location == null) {
      await _prefs.remove(_kLast);
    } else {
      await _prefs.setString(_kLast, jsonEncode(location.toJson()));
    }
  }

  String? loadDefaultCityId() {
    final value = _prefs.getString(_kDefaultCity);
    return value == null || value.isEmpty ? null : value;
  }

  Future<void> saveDefaultCityId(String? id) async {
    if (id == null || id.isEmpty) {
      await _prefs.remove(_kDefaultCity);
    } else {
      await _prefs.setString(_kDefaultCity, id);
    }
  }

  List<GeoLocation> loadSearchHistory() {
    final raw = _prefs.getString(_kSearchHistory);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final out = <GeoLocation>[];
      for (final item in decoded) {
        if (item is Map) {
          out.add(GeoLocation.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSearchHistory(List<GeoLocation> locations) async {
    final raw = jsonEncode(locations.map((e) => e.toJson()).toList());
    await _prefs.setString(_kSearchHistory, raw);
  }

  Future<void> pruneOccasions({int keep = 18}) async {
    final keys = _prefs
        .getKeys()
        .where(
          (key) => key.startsWith(_kOccasionsPrefix) && key.endsWith('.data'),
        )
        .toList();
    if (keys.length <= keep) return;
    int savedAt(String key) {
      final base = key.substring(0, key.length - '.data'.length);
      return _prefs.getInt('$base.savedAt') ?? 0;
    }

    keys.sort((a, b) => savedAt(a).compareTo(savedAt(b)));
    for (final key in keys.take(keys.length - keep)) {
      final base = key.substring(0, key.length - '.data'.length);
      await _prefs.remove(key);
      await _prefs.remove('$base.savedAt');
    }
  }

  String? loadOccasionsMonth(int year, int month) =>
      _prefs.getString('$_kOccasionsPrefix$year-$month.data');

  DateTime? loadOccasionsMonthSavedAt(int year, int month) {
    final millis = _prefs.getInt('$_kOccasionsPrefix$year-$month.savedAt');
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> saveOccasionsMonth(int year, int month, String raw) async {
    await _prefs.setString('$_kOccasionsPrefix$year-$month.data', raw);
    await _prefs.setInt(
      '$_kOccasionsPrefix$year-$month.savedAt',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic>? loadWeatherSnapshot(String key) {
    final raw = _prefs.getString('$_kWeatherPrefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveWeatherSnapshot(
    String key,
    Map<String, dynamic> snapshot,
  ) async {
    try {
      await _prefs.setString('$_kWeatherPrefix$key', jsonEncode(snapshot));
    } catch (_) {
      // If the snapshot is too large, keep the app working without it.
    }
  }

  Future<void> clearWeatherSnapshots() async {
    final keys = _prefs
        .getKeys()
        .where((key) => key.startsWith(_kWeatherPrefix))
        .toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}
