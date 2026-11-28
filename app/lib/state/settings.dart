import 'package:flutter/material.dart';

enum UnitSystem { metric, imperial }

class Settings {
  const Settings({
    this.language = 'fa',
    this.themeMode = ThemeMode.system,
    this.units = UnitSystem.metric,
  });

  final String language;
  final ThemeMode themeMode;
  final UnitSystem units;

  bool get fa => language == 'fa';

  bool get metric => units == UnitSystem.metric;

  Settings copyWith({
    String? language,
    ThemeMode? themeMode,
    UnitSystem? units,
  }) => Settings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    units: units ?? this.units,
  );

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.units == units;

  @override
  int get hashCode => Object.hash(language, themeMode, units);
}
