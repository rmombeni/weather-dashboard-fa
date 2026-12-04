import '../utils/moon.dart';
import '../utils/weather_codes.dart';

num? _num(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return num.tryParse(text);
}

int? _int(dynamic value) => _num(value)?.round();

double? _double(dynamic value) => _num(value)?.toDouble();

String? _str(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty || text == 'null' ? null : text;
}

DateTime? _date(dynamic value) {
  final text = _str(value);
  if (text == null) return null;
  return DateTime.tryParse(text);
}

double? _arrDouble(dynamic list, int index) {
  if (list is! List || index < 0 || index >= list.length) return null;
  return _double(list[index]);
}

int? _arrInt(dynamic list, int index) {
  if (list is! List || index < 0 || index >= list.length) return null;
  return _int(list[index]);
}

DateTime? _arrDate(dynamic list, int index) {
  if (list is! List || index < 0 || index >= list.length) return null;
  return _date(list[index]);
}

double? _arrKmFromMeters(dynamic list, int index) {
  final meters = _arrDouble(list, index);
  return meters == null ? null : meters / 1000;
}

int? _closestHourIndex(List<HourlyWeather> hours, DateTime time) {
  if (hours.isEmpty) return null;
  final target = DateTime(time.year, time.month, time.day, time.hour);
  var best = 0;
  var bestDiff = double.infinity;
  for (var i = 0; i < hours.length; i++) {
    final diff = hours[i].time.difference(target).inMinutes.abs().toDouble();
    if (diff < bestDiff) {
      bestDiff = diff;
      best = i;
    }
  }
  return best;
}

List<Map<String, dynamic>> _asMaps(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

Map<String, dynamic> _firstMap(dynamic value) {
  if (value is List) {
    for (final item in value) {
      if (item is Map) return Map<String, dynamic>.from(item);
    }
  }
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

double? _maxDouble(Iterable<double?> values) {
  double? out;
  for (final value in values) {
    if (value == null) continue;
    if (out == null || value > out) out = value;
  }
  return out;
}

double? _minDouble(Iterable<double?> values) {
  double? out;
  for (final value in values) {
    if (value == null) continue;
    if (out == null || value < out) out = value;
  }
  return out;
}

double? _sumDouble(Iterable<double?> values) {
  double? out;
  for (final value in values) {
    if (value == null) continue;
    out = (out ?? 0) + value;
  }
  return out;
}

int? _maxInt(Iterable<int?> values) {
  int? out;
  for (final value in values) {
    if (value == null) continue;
    if (out == null || value > out) out = value;
  }
  return out;
}

DateTime? _wttrDate(dynamic value) {
  final text = _str(value);
  if (text == null) return null;
  final parts = text.split('-');
  if (parts.length == 3) {
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year != null && month != null && day != null) {
      return DateTime(year, month, day);
    }
  }
  return DateTime.tryParse(text);
}

DateTime? _wttrClock(DateTime date, dynamic value) {
  final text = _str(value);
  if (text == null) return null;
  final match = RegExp(r'^(\d{1,2}):(\d{2})\s*([AaPp][Mm])?$')
      .firstMatch(text.trim());
  if (match == null) return null;
  var hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final suffix = match.group(3)?.toUpperCase();
  if (suffix == 'PM' && hour != 12) hour += 12;
  if (suffix == 'AM' && hour == 12) hour = 0;
  return DateTime(date.year, date.month, date.day, hour, minute);
}

DateTime? _wttrHourlyTime(DateTime date, dynamic value) {
  final raw = _int(value);
  if (raw == null) return null;
  final hour = (raw ~/ 100).clamp(0, 23);
  return DateTime(date.year, date.month, date.day, hour);
}

AirQuality? _airQualityFromOpenMeteo(
  Map<String, dynamic>? air,
  DateTime fallbackTime,
) {
  if (air == null || air['current'] is! Map) return null;
  final airCurrent = Map<String, dynamic>.from(air['current'] as Map);
  final airHourly = air['hourly'] is Map
      ? Map<String, dynamic>.from(air['hourly'] as Map)
      : <String, dynamic>{};
  final airHours = <AirQualityHour>[];
  final airTimes = (airHourly['time'] as List?) ?? const [];
  for (var i = 0; i < airTimes.length; i++) {
    final time = _arrDate(airHourly['time'], i);
    if (time == null) continue;
    airHours.add(
      AirQualityHour(
        time: time,
        pm25: _arrDouble(airHourly['pm2_5'], i),
        pm10: _arrDouble(airHourly['pm10'], i),
        aqi: _arrInt(airHourly['european_aqi'], i),
      ),
    );
  }
  return AirQuality(
    time: _date(airCurrent['time']) ?? fallbackTime,
    europeanAqi: _int(airCurrent['european_aqi']),
    usAqi: _int(airCurrent['us_aqi']),
    pm10: _double(airCurrent['pm10']),
    pm25: _double(airCurrent['pm2_5']),
    co: _double(airCurrent['carbon_monoxide']),
    no2: _double(airCurrent['nitrogen_dioxide']),
    so2: _double(airCurrent['sulphur_dioxide']),
    o3: _double(airCurrent['ozone']),
    hours: airHours,
  );
}

class GeoLocation {
  const GeoLocation({
    required this.id,
    required this.nameFa,
    required this.nameEn,
    required this.countryFa,
    required this.countryEn,
    required this.adminFa,
    required this.adminEn,
    required this.latitude,
    required this.longitude,
    this.timezone,
    this.population,
    this.elevation,
  });

  final String id;
  final String nameFa;
  final String nameEn;
  final String countryFa;
  final String countryEn;
  final String adminFa;
  final String adminEn;
  final double latitude;
  final double longitude;
  final String? timezone;
  final int? population;
  final double? elevation;

  String name(bool fa) => fa ? nameFa : nameEn;

  String country(bool fa) => fa ? countryFa : countryEn;

  String admin(bool fa) => fa ? adminFa : adminEn;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nameFa': nameFa,
    'nameEn': nameEn,
    'countryFa': countryFa,
    'countryEn': countryEn,
    'adminFa': adminFa,
    'adminEn': adminEn,
    'latitude': latitude,
    'longitude': longitude,
    'timezone': timezone,
    'population': population,
    'elevation': elevation,
  };

  factory GeoLocation.fromJson(Map<String, dynamic> json) => GeoLocation(
    id: _str(json['id']) ?? 'geo:${json['latitude']},${json['longitude']}',
    nameFa: _str(json['nameFa']) ?? _str(json['nameEn']) ?? '—',
    nameEn: _str(json['nameEn']) ?? _str(json['nameFa']) ?? '—',
    countryFa: _str(json['countryFa']) ?? _str(json['countryEn']) ?? '',
    countryEn: _str(json['countryEn']) ?? _str(json['countryFa']) ?? '',
    adminFa: _str(json['adminFa']) ?? _str(json['adminEn']) ?? '',
    adminEn: _str(json['adminEn']) ?? _str(json['adminFa']) ?? '',
    latitude: _double(json['latitude']) ?? 0,
    longitude: _double(json['longitude']) ?? 0,
    timezone: _str(json['timezone']),
    population: _int(json['population']),
    elevation: _double(json['elevation']),
  );

  static const GeoLocation tehran = GeoLocation(
    id: 'default:tehran',
    nameFa: 'تهران',
    nameEn: 'Tehran',
    countryFa: 'ایران',
    countryEn: 'Iran',
    adminFa: 'تهران',
    adminEn: 'Tehran',
    latitude: 35.6944,
    longitude: 51.4215,
    timezone: 'Asia/Tehran',
    population: 7153309,
    elevation: 1189,
  );

  @override
  bool operator ==(Object other) => other is GeoLocation && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.isDay,
    this.tempC,
    this.feelsLikeC,
    this.humidity,
    this.dewPointC,
    this.visibilityKm,
    this.uvIndex,
    this.precipitationMm,
    this.rainMm,
    this.showersMm,
    this.snowfallCm,
    this.weatherCode,
    this.cloudCover,
    this.pressureHpa,
    this.surfacePressureHpa,
    this.windSpeedKmh,
    this.windDirectionDeg,
    this.windGustKmh,
  });

  final DateTime time;
  final bool isDay;
  final double? tempC;
  final double? feelsLikeC;
  final int? humidity;
  final double? dewPointC;
  final double? visibilityKm;
  final double? uvIndex;
  final double? precipitationMm;
  final double? rainMm;
  final double? showersMm;
  final double? snowfallCm;
  final int? weatherCode;
  final int? cloudCover;
  final double? pressureHpa;
  final double? surfacePressureHpa;
  final double? windSpeedKmh;
  final double? windDirectionDeg;
  final double? windGustKmh;

  WeatherCodeInfo get info => weatherInfo(weatherCode);
}

class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.isDay,
    this.tempC,
    this.feelsLikeC,
    this.humidity,
    this.dewPointC,
    this.precipProbability,
    this.precipMm,
    this.rainMm,
    this.showersMm,
    this.snowfallCm,
    this.snowDepthM,
    this.weatherCode,
    this.pressureHpa,
    this.surfacePressureHpa,
    this.cloudCover,
    this.visibilityKm,
    this.windSpeedKmh,
    this.windDirectionDeg,
    this.windGustKmh,
    this.uvIndex,
    this.shortwaveRadiation,
  });

  final DateTime time;
  final bool isDay;
  final double? tempC;
  final double? feelsLikeC;
  final int? humidity;
  final double? dewPointC;
  final int? precipProbability;
  final double? precipMm;
  final double? rainMm;
  final double? showersMm;
  final double? snowfallCm;
  final double? snowDepthM;
  final int? weatherCode;
  final double? pressureHpa;
  final double? surfacePressureHpa;
  final int? cloudCover;
  final double? visibilityKm;
  final double? windSpeedKmh;
  final double? windDirectionDeg;
  final double? windGustKmh;
  final double? uvIndex;
  final double? shortwaveRadiation;

  WeatherCodeInfo get info => weatherInfo(weatherCode);
}

class DailyWeather {
  const DailyWeather({
    required this.date,
    required this.moon,
    this.weatherCode,
    this.tempMaxC,
    this.tempMinC,
    this.feelsMaxC,
    this.feelsMinC,
    this.sunrise,
    this.sunset,
    this.daylightSeconds,
    this.sunshineSeconds,
    this.uvMax,
    this.uvClearSkyMax,
    this.precipSumMm,
    this.rainSumMm,
    this.showersSumMm,
    this.snowfallSumCm,
    this.precipHours,
    this.precipProbabilityMax,
    this.windMaxKmh,
    this.windGustMaxKmh,
    this.windDirectionDeg,
    this.radiationSum,
    this.et0Mm,
  });

  final DateTime date;
  final MoonInfo moon;
  final int? weatherCode;
  final double? tempMaxC;
  final double? tempMinC;
  final double? feelsMaxC;
  final double? feelsMinC;
  final DateTime? sunrise;
  final DateTime? sunset;
  final double? daylightSeconds;
  final double? sunshineSeconds;
  final double? uvMax;
  final double? uvClearSkyMax;
  final double? precipSumMm;
  final double? rainSumMm;
  final double? showersSumMm;
  final double? snowfallSumCm;
  final double? precipHours;
  final int? precipProbabilityMax;
  final double? windMaxKmh;
  final double? windGustMaxKmh;
  final double? windDirectionDeg;
  final double? radiationSum;
  final double? et0Mm;

  WeatherCodeInfo get info => weatherInfo(weatherCode);
}

class ClimateComparison {
  const ClimateComparison({
    required this.years,
    required this.days,
    this.normalMaxC,
    this.normalMinC,
    this.normalPrecipMm,
  });

  final int years;
  final int days;
  final double? normalMaxC;
  final double? normalMinC;
  final double? normalPrecipMm;

  bool get hasData =>
      normalMaxC != null || normalMinC != null || normalPrecipMm != null;
}

class AirQualityHour {
  const AirQualityHour({required this.time, this.pm25, this.pm10, this.aqi});

  final DateTime time;
  final double? pm25;
  final double? pm10;
  final int? aqi;
}

class AirQuality {
  const AirQuality({
    required this.time,
    this.europeanAqi,
    this.usAqi,
    this.pm10,
    this.pm25,
    this.co,
    this.no2,
    this.so2,
    this.o3,
    this.hours = const [],
  });

  final DateTime time;
  final int? europeanAqi;
  final int? usAqi;
  final double? pm10;
  final double? pm25;
  final double? co;
  final double? no2;
  final double? so2;
  final double? o3;
  final List<AirQualityHour> hours;
}

class CitySummary {
  const CitySummary({
    required this.location,
    required this.fetchedAt,
    required this.isDay,
    this.tempC,
    this.maxC,
    this.minC,
    this.weatherCode,
    this.precipProbability,
  });

  final GeoLocation location;
  final DateTime fetchedAt;
  final bool isDay;
  final double? tempC;
  final double? maxC;
  final double? minC;
  final int? weatherCode;
  final int? precipProbability;

  WeatherCodeInfo get info => weatherInfo(weatherCode);

  factory CitySummary.fromBundle(WeatherBundle bundle) => CitySummary(
    location: bundle.location,
    fetchedAt: bundle.fetchedAt,
    isDay: bundle.current.isDay,
    tempC: bundle.current.tempC,
    maxC: bundle.today?.tempMaxC,
    minC: bundle.today?.tempMinC,
    weatherCode: bundle.current.weatherCode,
    precipProbability: bundle.today?.precipProbabilityMax,
  );

  factory CitySummary.fromForecast(
    Map<String, dynamic> json,
    GeoLocation location,
  ) {
    final current = json['current'] is Map
        ? Map<String, dynamic>.from(json['current'] as Map)
        : <String, dynamic>{};
    final daily = json['daily'] is Map
        ? Map<String, dynamic>.from(json['daily'] as Map)
        : <String, dynamic>{};
    return CitySummary(
      location: location,
      fetchedAt: DateTime.now(),
      isDay: (_int(current['is_day']) ?? 1) == 1,
      tempC: _double(current['temperature_2m']),
      weatherCode: _int(current['weather_code']),
      maxC: _arrDouble(daily['temperature_2m_max'], 0),
      minC: _arrDouble(daily['temperature_2m_min'], 0),
      precipProbability: _arrInt(daily['precipitation_probability_max'], 0),
    );
  }
}

class MinutelyWeather {
  const MinutelyWeather({
    required this.time,
    this.precipMm,
    this.rainMm,
    this.showersMm,
    this.snowfallCm,
  });

  final DateTime time;
  final double? precipMm;
  final double? rainMm;
  final double? showersMm;
  final double? snowfallCm;

  double get totalMm => precipMm ?? 0;
}

class WeatherBundle {
  const WeatherBundle({
    required this.location,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    required this.timezone,
    required this.timezoneAbbreviation,
    required this.utcOffsetSeconds,
    this.airQuality,
    this.elevation,
    this.minutely = const [],
  });

  final GeoLocation location;
  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;
  final DateTime fetchedAt;
  final String timezone;
  final String timezoneAbbreviation;
  final int utcOffsetSeconds;
  final AirQuality? airQuality;
  final double? elevation;
  final List<MinutelyWeather> minutely;

  DailyWeather? get today {
    if (daily.isEmpty) return null;
    final now = current.time;
    for (final day in daily) {
      if (day.date.year == now.year &&
          day.date.month == now.month &&
          day.date.day == now.day) {
        return day;
      }
    }
    return daily.first;
  }

  List<HourlyWeather> get next24Hours {
    if (hourly.isEmpty) return const [];
    final start = DateTime(
      current.time.year,
      current.time.month,
      current.time.day,
      current.time.hour,
    );
    final limit = start.add(const Duration(hours: 24));
    return hourly
        .where((h) => !h.time.isBefore(start) && h.time.isBefore(limit))
        .toList();
  }

  List<MinutelyWeather> get next2Hours {
    if (minutely.isEmpty) return const [];
    final start = current.time;
    final limit = start.add(const Duration(hours: 2));
    return minutely
        .where((m) => !m.time.isBefore(start) && m.time.isBefore(limit))
        .toList();
  }

  List<HourlyWeather> hoursForDate(DateTime date) => hourly
      .where(
        (h) =>
            h.time.year == date.year &&
            h.time.month == date.month &&
            h.time.day == date.day,
      )
      .toList();

  List<HourlyWeather> hoursForDay(DailyWeather day) => hoursForDate(day.date);

  static WeatherBundle fromOpenMeteo(
    Map<String, dynamic> json,
    Map<String, dynamic>? air,
    GeoLocation location, {
    DateTime? fetchedAt,
  }) {
    final hourlyMap = json['hourly'] is Map
        ? Map<String, dynamic>.from(json['hourly'] as Map)
        : <String, dynamic>{};
    final hourlyTimes = (hourlyMap['time'] as List?) ?? const [];
    final hourly = <HourlyWeather>[];
    for (var i = 0; i < hourlyTimes.length; i++) {
      final time = _arrDate(hourlyMap['time'], i);
      if (time == null) continue;
      hourly.add(
        HourlyWeather(
          time: time,
          tempC: _arrDouble(hourlyMap['temperature_2m'], i),
          feelsLikeC: _arrDouble(hourlyMap['apparent_temperature'], i),
          humidity: _arrInt(hourlyMap['relative_humidity_2m'], i),
          dewPointC: _arrDouble(hourlyMap['dew_point_2m'], i),
          precipProbability: _arrInt(hourlyMap['precipitation_probability'], i),
          precipMm: _arrDouble(hourlyMap['precipitation'], i),
          rainMm: _arrDouble(hourlyMap['rain'], i),
          showersMm: _arrDouble(hourlyMap['showers'], i),
          snowfallCm: _arrDouble(hourlyMap['snowfall'], i),
          snowDepthM: _arrDouble(hourlyMap['snow_depth'], i),
          weatherCode: _arrInt(hourlyMap['weather_code'], i),
          pressureHpa: _arrDouble(hourlyMap['pressure_msl'], i),
          surfacePressureHpa: _arrDouble(hourlyMap['surface_pressure'], i),
          cloudCover: _arrInt(hourlyMap['cloud_cover'], i),
          visibilityKm: _arrKmFromMeters(hourlyMap['visibility'], i),
          windSpeedKmh: _arrDouble(hourlyMap['wind_speed_10m'], i),
          windDirectionDeg: _arrDouble(hourlyMap['wind_direction_10m'], i),
          windGustKmh: _arrDouble(hourlyMap['wind_gusts_10m'], i),
          uvIndex: _arrDouble(hourlyMap['uv_index'], i),
          shortwaveRadiation: _arrDouble(hourlyMap['shortwave_radiation'], i),
          isDay: (_arrInt(hourlyMap['is_day'], i) ?? 1) == 1,
        ),
      );
    }

    final minutelyMap = json['minutely_15'] is Map
        ? Map<String, dynamic>.from(json['minutely_15'] as Map)
        : <String, dynamic>{};
    final minutelyTimes = (minutelyMap['time'] as List?) ?? const [];
    final minutely = <MinutelyWeather>[];
    for (var i = 0; i < minutelyTimes.length; i++) {
      final time = _arrDate(minutelyMap['time'], i);
      if (time == null) continue;
      minutely.add(
        MinutelyWeather(
          time: time,
          precipMm: _arrDouble(minutelyMap['precipitation'], i),
          rainMm: _arrDouble(minutelyMap['rain'], i),
          showersMm: _arrDouble(minutelyMap['showers'], i),
          snowfallCm: _arrDouble(minutelyMap['snowfall'], i),
        ),
      );
    }

    final currentMap = json['current'] is Map
        ? Map<String, dynamic>.from(json['current'] as Map)
        : <String, dynamic>{};
    final currentTime = _date(currentMap['time']) ?? DateTime.now();
    final hourIndex = _closestHourIndex(hourly, currentTime);
    final currentHour = hourIndex == null ? null : hourly[hourIndex];
    final current = CurrentWeather(
      time: currentTime,
      isDay: (_int(currentMap['is_day']) ?? 1) == 1,
      tempC: _double(currentMap['temperature_2m']),
      feelsLikeC: _double(currentMap['apparent_temperature']),
      humidity: _int(currentMap['relative_humidity_2m']),
      dewPointC: currentHour?.dewPointC,
      visibilityKm: currentHour?.visibilityKm,
      uvIndex: currentHour?.uvIndex,
      precipitationMm: _double(currentMap['precipitation']),
      rainMm: _double(currentMap['rain']),
      showersMm: _double(currentMap['showers']),
      snowfallCm: _double(currentMap['snowfall']),
      weatherCode: _int(currentMap['weather_code']),
      cloudCover: _int(currentMap['cloud_cover']),
      pressureHpa: _double(currentMap['pressure_msl']),
      surfacePressureHpa: _double(currentMap['surface_pressure']),
      windSpeedKmh: _double(currentMap['wind_speed_10m']),
      windDirectionDeg: _double(currentMap['wind_direction_10m']),
      windGustKmh: _double(currentMap['wind_gusts_10m']),
    );

    final dailyMap = json['daily'] is Map
        ? Map<String, dynamic>.from(json['daily'] as Map)
        : <String, dynamic>{};
    final dailyTimes = (dailyMap['time'] as List?) ?? const [];
    final daily = <DailyWeather>[];
    for (var i = 0; i < dailyTimes.length; i++) {
      final date = _arrDate(dailyMap['time'], i);
      if (date == null) continue;
      daily.add(
        DailyWeather(
          date: date,
          moon: moonInfo(date),
          weatherCode: _arrInt(dailyMap['weather_code'], i),
          tempMaxC: _arrDouble(dailyMap['temperature_2m_max'], i),
          tempMinC: _arrDouble(dailyMap['temperature_2m_min'], i),
          feelsMaxC: _arrDouble(dailyMap['apparent_temperature_max'], i),
          feelsMinC: _arrDouble(dailyMap['apparent_temperature_min'], i),
          sunrise: _arrDate(dailyMap['sunrise'], i),
          sunset: _arrDate(dailyMap['sunset'], i),
          daylightSeconds: _arrDouble(dailyMap['daylight_duration'], i),
          sunshineSeconds: _arrDouble(dailyMap['sunshine_duration'], i),
          uvMax: _arrDouble(dailyMap['uv_index_max'], i),
          uvClearSkyMax: _arrDouble(dailyMap['uv_index_clear_sky_max'], i),
          precipSumMm: _arrDouble(dailyMap['precipitation_sum'], i),
          rainSumMm: _arrDouble(dailyMap['rain_sum'], i),
          showersSumMm: _arrDouble(dailyMap['showers_sum'], i),
          snowfallSumCm: _arrDouble(dailyMap['snowfall_sum'], i),
          precipHours: _arrDouble(dailyMap['precipitation_hours'], i),
          precipProbabilityMax: _arrInt(
            dailyMap['precipitation_probability_max'],
            i,
          ),
          windMaxKmh: _arrDouble(dailyMap['wind_speed_10m_max'], i),
          windGustMaxKmh: _arrDouble(dailyMap['wind_gusts_10m_max'], i),
          windDirectionDeg: _arrDouble(
            dailyMap['wind_direction_10m_dominant'],
            i,
          ),
          radiationSum: _arrDouble(dailyMap['shortwave_radiation_sum'], i),
          et0Mm: _arrDouble(dailyMap['et0_fao_evapotranspiration'], i),
        ),
      );
    }

    final airQuality = _airQualityFromOpenMeteo(air, currentTime);

    return WeatherBundle(
      location: location,
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt ?? DateTime.now(),
      timezone: _str(json['timezone']) ?? location.timezone ?? 'UTC',
      timezoneAbbreviation:
          _str(json['timezone_abbreviation']) ?? location.timezone ?? 'UTC',
      utcOffsetSeconds: _int(json['utc_offset_seconds']) ?? 0,
      elevation: _double(json['elevation']) ?? location.elevation,
      airQuality: airQuality,
      minutely: minutely,
    );
  }

  static WeatherBundle fromWttr(
    Map<String, dynamic> json,
    Map<String, dynamic>? air,
    GeoLocation location, {
    DateTime? fetchedAt,
  }) {
    final currentMap = _firstMap(json['current_condition']);
    final rawDays = _asMaps(json['weather']);
    final hourly = <HourlyWeather>[];
    final daily = <DailyWeather>[];

    for (final dayMap in rawDays) {
      final date = _wttrDate(dayMap['date']);
      if (date == null) continue;
      final astronomy = _firstMap(dayMap['astronomy']);
      final sunrise = _wttrClock(date, astronomy['sunrise']);
      final sunset = _wttrClock(date, astronomy['sunset']);
      final dayHours = <HourlyWeather>[];
      for (final h in _asMaps(dayMap['hourly'])) {
        final time = _wttrHourlyTime(date, h['time']);
        if (time == null) continue;
        final isDay = sunrise != null && sunset != null
            ? !time.isBefore(sunrise) && time.isBefore(sunset)
            : time.hour >= 6 && time.hour < 18;
        final precip = _double(h['precipMM']);
        dayHours.add(
          HourlyWeather(
            time: time,
            isDay: isDay,
            tempC: _double(h['tempC']),
            feelsLikeC: _double(h['FeelsLikeC']),
            humidity: _int(h['humidity']),
            dewPointC: _double(h['DewPointC']),
            precipProbability: _int(h['chanceofrain']),
            precipMm: precip,
            rainMm: precip,
            weatherCode: wmoFromWwo(_int(h['weatherCode'])),
            pressureHpa: _double(h['pressure']),
            cloudCover: _int(h['cloudcover']),
            visibilityKm: _double(h['visibility']),
            windSpeedKmh: _double(h['windspeedKmph']),
            windDirectionDeg: _double(h['winddirDegree']),
            windGustKmh: _double(h['WindGustKmph']),
            uvIndex: _double(h['uvIndex']),
            shortwaveRadiation: _double(h['shortRad']),
          ),
        );
      }
      hourly.addAll(dayHours);

      HourlyWeather? noon;
      for (final h in dayHours) {
        if (h.time.hour == 12) {
          noon = h;
          break;
        }
      }
      noon ??= dayHours.isEmpty ? null : dayHours[dayHours.length ~/ 2];
      final sunHour = _double(dayMap['sunHour']);
      final daylight = sunrise != null && sunset != null
          ? sunset.difference(sunrise).inSeconds.toDouble()
          : null;

      daily.add(
        DailyWeather(
          date: date,
          moon: moonInfo(date),
          weatherCode: noon?.weatherCode,
          tempMaxC:
              _double(dayMap['maxtempC']) ??
              _maxDouble(dayHours.map((h) => h.tempC)),
          tempMinC:
              _double(dayMap['mintempC']) ??
              _minDouble(dayHours.map((h) => h.tempC)),
          feelsMaxC: _maxDouble(dayHours.map((h) => h.feelsLikeC)),
          feelsMinC: _minDouble(dayHours.map((h) => h.feelsLikeC)),
          sunrise: sunrise,
          sunset: sunset,
          daylightSeconds: daylight,
          sunshineSeconds: sunHour == null ? null : sunHour * 3600,
          uvMax: _double(dayMap['uvIndex']),
          precipSumMm: _sumDouble(dayHours.map((h) => h.precipMm)),
          rainSumMm: _sumDouble(dayHours.map((h) => h.rainMm)),
          snowfallSumCm: _double(dayMap['totalSnow_cm']),
          precipHours: dayHours
              .where((h) => (h.precipMm ?? 0) > 0)
              .length
              .toDouble(),
          precipProbabilityMax: _maxInt(
            dayHours.map((h) => h.precipProbability),
          ),
          windMaxKmh: _maxDouble(dayHours.map((h) => h.windSpeedKmh)),
          windGustMaxKmh: _maxDouble(dayHours.map((h) => h.windGustKmh)),
          windDirectionDeg: noon?.windDirectionDeg,
        ),
      );
    }

    final todayDate = daily.isNotEmpty ? daily.first.date : DateTime.now();
    final todayAstronomy = rawDays.isNotEmpty
        ? _firstMap(rawDays.first['astronomy'])
        : <String, dynamic>{};
    final todaySunrise = _wttrClock(todayDate, todayAstronomy['sunrise']);
    final todaySunset = _wttrClock(todayDate, todayAstronomy['sunset']);
    final referenceTime =
        _date(_firstMap(air?['current'])['time']) ?? DateTime.now();
    var currentTime =
        _wttrClock(referenceTime, currentMap['observation_time']) ??
        referenceTime;
    if (currentTime.isAfter(referenceTime.add(const Duration(hours: 3)))) {
      currentTime = currentTime.subtract(const Duration(days: 1));
    }
    final currentIsDay = todaySunrise != null && todaySunset != null
        ? !currentTime.isBefore(todaySunrise) &&
              currentTime.isBefore(todaySunset)
        : currentTime.hour >= 6 && currentTime.hour < 18;
    final currentIndex = _closestHourIndex(hourly, currentTime);
    final currentHour = currentIndex == null ? null : hourly[currentIndex];
    final current = CurrentWeather(
      time: currentTime,
      isDay: currentIsDay,
      tempC: _double(currentMap['temp_C']),
      feelsLikeC: _double(currentMap['FeelsLikeC']),
      humidity: _int(currentMap['humidity']),
      dewPointC: currentHour?.dewPointC,
      visibilityKm:
          _double(currentMap['visibility']) ?? currentHour?.visibilityKm,
      uvIndex: _double(currentMap['uvIndex']) ?? currentHour?.uvIndex,
      precipitationMm: _double(currentMap['precipMM']),
      rainMm: _double(currentMap['precipMM']),
      weatherCode: wmoFromWwo(_int(currentMap['weatherCode'])),
      cloudCover: _int(currentMap['cloudcover']),
      pressureHpa: _double(currentMap['pressure']),
      windSpeedKmh: _double(currentMap['windspeedKmph']),
      windDirectionDeg: _double(currentMap['winddirDegree']),
      windGustKmh: currentHour?.windGustKmh,
    );

    return WeatherBundle(
      location: location,
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt ?? DateTime.now(),
      timezone: _str(air?['timezone']) ?? location.timezone ?? 'UTC',
      timezoneAbbreviation:
          _str(air?['timezone_abbreviation']) ?? location.timezone ?? 'UTC',
      utcOffsetSeconds: _int(air?['utc_offset_seconds']) ?? 0,
      elevation: location.elevation,
      airQuality: _airQualityFromOpenMeteo(air, currentTime),
    );
  }
}
