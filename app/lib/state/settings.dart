import 'package:flutter/material.dart';

import '../models/weather_source.dart';

enum UnitSystem { metric, imperial }

class Settings {
  const Settings({
    this.language = 'fa',
    this.themeMode = ThemeMode.system,
    this.units = UnitSystem.metric,
    this.sourceId = 'open_meteo_best',
    this.materialYou = true,
    this.followSun = false,
    this.notifications = false,
  });

  final String language;
  final ThemeMode themeMode;
  final UnitSystem units;
  final String sourceId;
  final bool materialYou;
  final bool followSun;
  final bool notifications;

  bool get fa => language == 'fa';

  bool get metric => units == UnitSystem.metric;

  WeatherSourceInfo get source => weatherSourceById(sourceId);

  Settings copyWith({
    String? language,
    ThemeMode? themeMode,
    UnitSystem? units,
    String? sourceId,
    bool? materialYou,
    bool? followSun,
    bool? notifications,
  }) => Settings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    units: units ?? this.units,
    sourceId: sourceId ?? this.sourceId,
    materialYou: materialYou ?? this.materialYou,
    followSun: followSun ?? this.followSun,
    notifications: notifications ?? this.notifications,
  );

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.units == units &&
      other.sourceId == sourceId &&
      other.materialYou == materialYou &&
      other.followSun == followSun &&
      other.notifications == notifications;

  @override
  int get hashCode => Object.hash(
    language,
    themeMode,
    units,
    sourceId,
    materialYou,
    followSun,
    notifications,
  );
}
