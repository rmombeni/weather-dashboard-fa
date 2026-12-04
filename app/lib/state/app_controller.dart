import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/models.dart';
import '../models/weather_source.dart';
import '../services/occasions_repository.dart';
import '../services/storage_service.dart';
import '../services/weather_api.dart';
import 'settings.dart';

class AppFailure {
  const AppFailure(this.key, {this.detail});

  final String key;
  final String? detail;
}

class AppController extends ChangeNotifier {
  AppController({
    required this.storage,
    WeatherApi? api,
    OccasionsRepository? occasionsRepository,
  }) : api = api ?? WeatherApi(storage: storage),
       occasions = occasionsRepository ?? OccasionsRepository(storage: storage);

  final StorageService storage;
  final WeatherApi api;
  final OccasionsRepository occasions;

  Settings settings = const Settings();
  GeoLocation? location;
  WeatherBundle? data;
  List<GeoLocation> saved = [];
  List<GeoLocation> searchResults = [];
  List<GeoLocation> recentSearches = [];
  String? defaultCityId;
  final Map<String, CitySummary> summaries = {};
  final Set<String> summaryLoading = {};

  bool loading = false;
  bool refreshing = false;
  bool searching = false;
  bool locating = false;
  AppFailure? failure;
  AppFailure? searchFailure;

  int _requestId = 0;
  int _searchId = 0;
  int _sourceVersion = 0;

  bool get fa => settings.fa;

  bool get metric => settings.metric;

  WeatherSourceInfo get source => settings.source;

  Future<void> init() async {
    settings = storage.loadSettings();
    if (!storage.hasExplicitLanguage()) {
      final code = ui.PlatformDispatcher.instance.locale.languageCode;
      settings = settings.copyWith(language: code == 'en' ? 'en' : 'fa');
      await storage.saveSettings(settings);
    }
    saved = storage.loadSaved();
    recentSearches = storage.loadSearchHistory();
    defaultCityId = storage.loadDefaultCityId();

    GeoLocation? initial;
    final preferred = defaultCityId;
    if (preferred != null) {
      for (final item in saved) {
        if (item.id == preferred) {
          initial = item;
          break;
        }
      }
    }
    initial ??= storage.loadLastLocation();
    location = initial ?? GeoLocation.tehran;

    unawaited(storage.pruneOccasions());

    final loc = location;
    if (loc != null) {
      data = api.cachedWeather(loc, settings.source);
    }
  }

  Future<void> refresh({bool force = false}) async {
    final loc = location;
    if (loc == null) return;
    final requestId = ++_requestId;
    if (data == null) {
      loading = true;
    } else {
      refreshing = true;
    }
    failure = null;
    notifyListeners();

    try {
      final bundle = await api.fetchWeather(
        loc,
        source: settings.source,
        force: force,
      );
      if (requestId != _requestId) return;
      data = bundle;
      loading = false;
      refreshing = false;
      failure = null;
      notifyListeners();
      _updateSummaryFromBundle(bundle);
    } on ApiException catch (error) {
      if (requestId != _requestId) return;
      loading = false;
      refreshing = false;
      failure = AppFailure(_mapApiKey(error.key), detail: error.detail);
      notifyListeners();
    } catch (_) {
      if (requestId != _requestId) return;
      loading = false;
      refreshing = false;
      failure = const AppFailure('errorUnknown');
      notifyListeners();
    }
  }

  Future<void> setLocation(
    GeoLocation newLocation, {
    bool save = true,
    bool remember = false,
  }) async {
    location = newLocation;
    data = api.cachedWeather(newLocation, settings.source);
    failure = null;
    loading = data == null;
    notifyListeners();

    await storage.saveLastLocation(newLocation);
    if (save && !saved.any((item) => item.id == newLocation.id)) {
      saved = [...saved, newLocation];
      await storage.saveSaved(saved);
    }
    if (remember) {
      await _rememberSearch(newLocation);
    }
    notifyListeners();
    await refresh();
    if (save) unawaited(loadSummary(newLocation));
  }

  Future<void> _rememberSearch(GeoLocation loc) async {
    recentSearches = [
      loc,
      ...recentSearches.where((item) => item.id != loc.id),
    ].take(8).toList();
    await storage.saveSearchHistory(recentSearches);
  }

  Future<void> clearRecentSearches() async {
    recentSearches = [];
    await storage.saveSearchHistory(recentSearches);
    notifyListeners();
  }

  Future<void> setDefaultCity(GeoLocation loc) async {
    defaultCityId = loc.id;
    await storage.saveDefaultCityId(loc.id);
    final index = saved.indexWhere((item) => item.id == loc.id);
    if (index > 0) {
      final list = [...saved];
      final item = list.removeAt(index);
      list.insert(0, item);
      saved = list;
      await storage.saveSaved(saved);
    }
    notifyListeners();
  }

  Future<void> reorderSaved(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= saved.length) return;
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    if (target < 0) target = 0;
    if (target >= saved.length) target = saved.length - 1;
    if (target == oldIndex) return;
    final list = [...saved];
    final item = list.removeAt(oldIndex);
    list.insert(target, item);
    saved = list;
    await storage.saveSaved(saved);
    notifyListeners();
  }

  Future<void> addSaved(GeoLocation loc) async {
    if (saved.any((item) => item.id == loc.id)) return;
    saved = [...saved, loc];
    await storage.saveSaved(saved);
    notifyListeners();
    unawaited(loadSummary(loc));
  }

  Future<void> removeSaved(GeoLocation loc) async {
    saved = saved.where((item) => item.id != loc.id).toList();
    summaries.remove(loc.id);
    if (defaultCityId == loc.id) {
      defaultCityId = null;
      await storage.saveDefaultCityId(null);
    }
    await storage.saveSaved(saved);
    notifyListeners();
  }

  bool isSummaryLoading(GeoLocation loc) =>
      summaryLoading.contains('${settings.sourceId}:${loc.id}');

  Future<void> loadSummary(GeoLocation loc, {bool force = false}) async {
    final sourceId = settings.sourceId;
    final version = _sourceVersion;
    final loadingKey = '$sourceId:${loc.id}';
    if (summaryLoading.contains(loadingKey)) return;
    if (!force && summaries.containsKey(loc.id)) return;
    summaryLoading.add(loadingKey);
    notifyListeners();
    try {
      final summary = await api.fetchSummary(
        loc,
        source: settings.source,
        force: force,
      );
      if (version != _sourceVersion) return;
      summaries[loc.id] = summary;
    } catch (_) {
      // Keep any previous summary; the card can show placeholders.
    } finally {
      summaryLoading.remove(loadingKey);
      notifyListeners();
    }
  }

  Future<void> ensureSummaries({bool force = false}) async {
    final pending = saved
        .where((loc) => force || !summaries.containsKey(loc.id))
        .toList();
    await Future.wait(pending.map((loc) => loadSummary(loc, force: force)));
  }

  Future<LocationPermission> checkLocationPermission() =>
      Geolocator.checkPermission();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> useCurrentLocation() async {
    locating = true;
    failure = null;
    notifyListeners();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        failure = const AppFailure('errorLocationDisabled');
        return false;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        failure = const AppFailure('errorLocationDenied');
        return false;
      }
      if (permission == LocationPermission.deniedForever) {
        failure = const AppFailure('errorLocationDeniedForever');
        return false;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final loc = await api.reverse(position.latitude, position.longitude);
      location = loc;
      data = api.cachedWeather(loc, settings.source);
      failure = null;
      loading = data == null;
      notifyListeners();
      await storage.saveLastLocation(loc);
      if (!saved.any((item) => item.id == loc.id)) {
        saved = [...saved, loc];
        await storage.saveSaved(saved);
      }
      await refresh();
      unawaited(loadSummary(loc));
      return true;
    } on ApiException catch (error) {
      failure = AppFailure(_mapApiKey(error.key), detail: error.detail);
      return false;
    } catch (_) {
      failure = const AppFailure('errorLocationUnknown');
      return false;
    } finally {
      locating = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    final searchId = ++_searchId;
    if (trimmed.length < 2) {
      searchResults = [];
      searchFailure = null;
      searching = false;
      notifyListeners();
      return;
    }
    searching = true;
    searchFailure = null;
    notifyListeners();
    try {
      final results = await api.search(trimmed);
      if (searchId != _searchId) return;
      searchResults = results;
      searching = false;
      if (results.isEmpty) {
        searchFailure = const AppFailure('errorNoResults');
      }
    } on ApiException catch (error) {
      if (searchId != _searchId) return;
      searching = false;
      searchFailure = AppFailure(_mapApiKey(error.key), detail: error.detail);
    } catch (_) {
      if (searchId != _searchId) return;
      searching = false;
      searchFailure = const AppFailure('errorSearch');
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchId++;
    searchResults = [];
    searchFailure = null;
    searching = false;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (settings.language == code) return;
    settings = settings.copyWith(language: code);
    await storage.saveSettings(settings);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (settings.themeMode == mode) return;
    settings = settings.copyWith(themeMode: mode);
    await storage.saveSettings(settings);
    notifyListeners();
  }

  Future<void> setUnits(UnitSystem units) async {
    if (settings.units == units) return;
    settings = settings.copyWith(units: units);
    await storage.saveSettings(settings);
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) =>
      setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);

  Future<void> setSource(String id) async {
    final next = weatherSourceById(id);
    if (settings.sourceId == next.id) return;
    settings = settings.copyWith(sourceId: next.id);
    await storage.saveSettings(settings);
    _sourceVersion++;
    final loc = location;
    data = loc == null ? null : api.cachedWeather(loc, settings.source);
    failure = null;
    loading = data == null;
    refreshing = false;
    summaries.clear();
    summaryLoading.clear();
    notifyListeners();
    await refresh();
    unawaited(ensureSummaries(force: true));
  }

  Future<void> clearCache() async {
    api.clearCache();
    await storage.clearWeatherSnapshots();
    _sourceVersion++;
    summaries.clear();
    summaryLoading.clear();
    notifyListeners();
    await refresh(force: true);
    unawaited(ensureSummaries(force: true));
  }

  void _updateSummaryFromBundle(WeatherBundle bundle) {
    if (!saved.any((item) => item.id == bundle.location.id)) return;
    summaries[bundle.location.id] = CitySummary(
      location: bundle.location,
      fetchedAt: bundle.fetchedAt,
      isDay: bundle.current.isDay,
      tempC: bundle.current.tempC,
      weatherCode: bundle.current.weatherCode,
      maxC: bundle.today?.tempMaxC,
      minC: bundle.today?.tempMinC,
      precipProbability: bundle.today?.precipProbabilityMax,
    );
    notifyListeners();
  }

  String _mapApiKey(String key) => switch (key) {
    'timeout' => 'errorTimeout',
    'network' => 'errorNetwork',
    'server' => 'errorServer',
    'invalidData' => 'errorInvalidData',
    'notFound' => 'errorNotFound',
    _ => 'errorUnknown',
  };

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
