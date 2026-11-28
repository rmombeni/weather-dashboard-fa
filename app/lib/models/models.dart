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
    var index = hourly.indexWhere((h) => !h.time.isBefore(start));
    if (index < 0) index = hourly.length - 24;
    if (index < 0) index = 0;
    final end = (index + 24).clamp(0, hourly.length);
    return hourly.sublist(index, end);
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
    GeoLocation location,
  ) {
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

    AirQuality? airQuality;
    if (air != null && air['current'] is Map) {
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
      airQuality = AirQuality(
        time: _date(airCurrent['time']) ?? currentTime,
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

    return WeatherBundle(
      location: location,
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: DateTime.now(),
      timezone: _str(json['timezone']) ?? location.timezone ?? 'UTC',
      timezoneAbbreviation:
          _str(json['timezone_abbreviation']) ?? location.timezone ?? 'UTC',
      utcOffsetSeconds: _int(json['utc_offset_seconds']) ?? 0,
      elevation: _double(json['elevation']) ?? location.elevation,
      airQuality: airQuality,
    );
  }
}
