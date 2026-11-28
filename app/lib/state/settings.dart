import 'package:flutter/material.dart';

import '../models/weather_source.dart';

enum UnitSystem { metric, imperial }

class Settings {
  const Settings({
    this.language = 'fa',
    this.themeMode = ThemeMode.system,
    this.units = UnitSystem.metric,
    this.sourceId = 'open_meteo_best',
  });

  final String language;
  final ThemeMode themeMode;
  final UnitSystem units;
  final String sourceId;

  bool get fa => language == 'fa';

  bool get metric => units == UnitSystem.metric;

  WeatherSourceInfo get source => weatherSourceById(sourceId);

  Settings copyWith({
    String? language,
    ThemeMode? themeMode,
    UnitSystem? units,
    String? sourceId,
  }) => Settings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    units: units ?? this.units,
    sourceId: sourceId ?? this.sourceId,
  );

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.units == units &&
      other.sourceId == sourceId;

  @override
  int get hashCode => Object.hash(language, themeMode, units, sourceId);
}
