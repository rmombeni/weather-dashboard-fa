import 'dart:math' as math;

class SunTimes {
  const SunTimes({
    this.sunrise,
    this.sunset,
    this.civilDawn,
    this.civilDusk,
    this.nauticalDawn,
    this.nauticalDusk,
    this.astronomicalDawn,
    this.astronomicalDusk,
  });

  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime? civilDawn;
  final DateTime? civilDusk;
  final DateTime? nauticalDawn;
  final DateTime? nauticalDusk;
  final DateTime? astronomicalDawn;
  final DateTime? astronomicalDusk;
}

double _rad(double degrees) => degrees * math.pi / 180;

double _deg(double radians) => radians * 180 / math.pi;

({double declination, double equationOfTime}) _solarPosition(int dayOfYear) {
  final gamma = 2 * math.pi / 365 * (dayOfYear - 1 + (12 - 12) / 24);
  final equationOfTime =
      229.18 *
      (0.000075 +
          0.001868 * math.cos(gamma) -
          0.032077 * math.sin(gamma) -
          0.014615 * math.cos(2 * gamma) -
          0.040849 * math.sin(2 * gamma));
  final declination =
      0.006918 -
      0.399912 * math.cos(gamma) +
      0.070257 * math.sin(gamma) -
      0.006758 * math.cos(2 * gamma) +
      0.000907 * math.sin(2 * gamma) -
      0.002697 * math.cos(3 * gamma) +
      0.00148 * math.sin(3 * gamma);
  return (declination: declination, equationOfTime: equationOfTime);
}

double? _eventMinutes({
  required int dayOfYear,
  required double latitude,
  required double longitude,
  required int utcOffsetSeconds,
  required double zenith,
  required bool rising,
}) {
  final latitudeRad = _rad(latitude);
  final position = _solarPosition(dayOfYear);
  final cosHour =
      math.cos(_rad(zenith)) /
          (math.cos(latitudeRad) * math.cos(position.declination)) -
      math.tan(latitudeRad) * math.tan(position.declination);
  if (cosHour > 1 || cosHour < -1) return null;
  final hourAngle = _deg(math.acos(cosHour));
  final solarNoon =
      720 - 4 * longitude - position.equationOfTime + utcOffsetSeconds / 60;
  return rising ? solarNoon - 4 * hourAngle : solarNoon + 4 * hourAngle;
}

SunTimes computeSunTimes({
  required DateTime date,
  required double latitude,
  required double longitude,
  required int utcOffsetSeconds,
}) {
  final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
  final midnight = DateTime(date.year, date.month, date.day);

  DateTime? at(double zenith, bool rising) {
    final minutes = _eventMinutes(
      dayOfYear: dayOfYear,
      latitude: latitude,
      longitude: longitude,
      utcOffsetSeconds: utcOffsetSeconds,
      zenith: zenith,
      rising: rising,
    );
    if (minutes == null) return null;
    return midnight.add(Duration(minutes: minutes.round()));
  }

  return SunTimes(
    sunrise: at(90.833, true),
    sunset: at(90.833, false),
    civilDawn: at(96, true),
    civilDusk: at(96, false),
    nauticalDawn: at(102, true),
    nauticalDusk: at(102, false),
    astronomicalDawn: at(108, true),
    astronomicalDusk: at(108, false),
  );
}
