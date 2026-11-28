num? _asNum(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  return num.tryParse(text);
}

int? _asInt(dynamic value) => _asNum(value)?.round();

double? _asDouble(dynamic value) => _asNum(value)?.toDouble();

String? _asString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String _firstValue(dynamic value) {
  if (value is List && value.isNotEmpty) {
    final first = value.first;
    if (first is Map && first['value'] != null) {
      return first['value'].toString();
    }
  }
  return '';
}

Map<String, dynamic>? _firstMap(dynamic value) {
  if (value is List && value.isNotEmpty && value.first is Map) {
    return Map<String, dynamic>.from(value.first as Map);
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return null;
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    this.tempC,
    this.tempF,
    this.feelsLikeC,
    this.feelsLikeF,
    this.weatherCode,
    this.description = '',
    this.chanceOfRain,
    this.chanceOfSnow,
    this.chanceOfThunder,
    this.chanceOfFog,
    this.chanceOfFrost,
    this.chanceOfOvercast,
    this.chanceOfSunshine,
    this.chanceOfWindy,
    this.chanceOfRemdry,
    this.humidity,
    this.windKmph,
    this.windMiles,
    this.windDir,
    this.windDirDeg,
    this.windGustKmph,
    this.windGustMiles,
    this.dewPointC,
    this.windChillC,
    this.heatIndexC,
    this.pressure,
    this.visibility,
    this.visibilityMiles,
    this.cloudCover,
    this.uvIndex,
    this.precipMm,
    this.solarRadiation,
  });

  final String time;
  final num? tempC;
  final num? tempF;
  final num? feelsLikeC;
  final num? feelsLikeF;
  final String? weatherCode;
  final String description;
  final int? chanceOfRain;
  final int? chanceOfSnow;
  final int? chanceOfThunder;
  final int? chanceOfFog;
  final int? chanceOfFrost;
  final int? chanceOfOvercast;
  final int? chanceOfSunshine;
  final int? chanceOfWindy;
  final int? chanceOfRemdry;
  final int? humidity;
  final int? windKmph;
  final int? windMiles;
  final String? windDir;
  final int? windDirDeg;
  final int? windGustKmph;
  final int? windGustMiles;
  final num? dewPointC;
  final num? windChillC;
  final num? heatIndexC;
  final int? pressure;
  final int? visibility;
  final int? visibilityMiles;
  final int? cloudCover;
  final int? uvIndex;
  final num? precipMm;
  final num? solarRadiation;

  int get hour => (int.tryParse(time) ?? 0) ~/ 100;

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    final faDesc = _firstValue(json['lang_fa']);
    final enDesc = _firstValue(json['weatherDesc']);
    return HourlyForecast(
      time: _asString(json['time']) ?? '0',
      tempC: _asNum(json['tempC']),
      tempF: _asNum(json['tempF']),
      feelsLikeC: _asNum(json['FeelsLikeC']),
      feelsLikeF: _asNum(json['FeelsLikeF']),
      weatherCode: _asString(json['weatherCode']),
      description: faDesc.isNotEmpty ? faDesc : enDesc,
      chanceOfRain: _asInt(json['chanceofrain']),
      chanceOfSnow: _asInt(json['chanceofsnow']),
      chanceOfThunder: _asInt(json['chanceofthunder']),
      chanceOfFog: _asInt(json['chanceoffog']),
      chanceOfFrost: _asInt(json['chanceoffrost']),
      chanceOfOvercast: _asInt(json['chanceofovercast']),
      chanceOfSunshine: _asInt(json['chanceofsunshine']),
      chanceOfWindy: _asInt(json['chanceofwindy']),
      chanceOfRemdry: _asInt(json['chanceofremdry']),
      humidity: _asInt(json['humidity']),
      windKmph: _asInt(json['windspeedKmph']),
      windMiles: _asInt(json['windspeedMiles']),
      windDir: _asString(json['winddir16Point']),
      windDirDeg: _asInt(json['winddirDegree']),
      windGustKmph: _asInt(json['WindGustKmph']),
      windGustMiles: _asInt(json['WindGustMiles']),
      dewPointC: _asNum(json['DewPointC']),
      windChillC: _asNum(json['WindChillC']),
      heatIndexC: _asNum(json['HeatIndexC']),
      pressure: _asInt(json['pressure']),
      visibility: _asInt(json['visibility']),
      visibilityMiles: _asInt(json['visibilityMiles']),
      cloudCover: _asInt(json['cloudcover']),
      uvIndex: _asInt(json['uvIndex']),
      precipMm: _asNum(json['precipMM']),
      solarRadiation: _asNum(json['solarRad']),
    );
  }
}

class DayForecast {
  const DayForecast({
    required this.date,
    this.maxTempC,
    this.minTempC,
    this.avgTempC,
    this.sunHour,
    this.uvIndex,
    this.totalSnowCm,
    this.sunrise,
    this.sunset,
    this.moonrise,
    this.moonset,
    this.moonPhase,
    this.moonIllumination,
    this.hourly = const [],
  });

  final DateTime date;
  final num? maxTempC;
  final num? minTempC;
  final num? avgTempC;
  final num? sunHour;
  final int? uvIndex;
  final num? totalSnowCm;
  final String? sunrise;
  final String? sunset;
  final String? moonrise;
  final String? moonset;
  final String? moonPhase;
  final int? moonIllumination;
  final List<HourlyForecast> hourly;

  factory DayForecast.fromJson(Map<String, dynamic> json) {
    final astro = _firstMap(json['astronomy']) ?? const <String, dynamic>{};
    final hourly = <HourlyForecast>[];
    final rawHourly = json['hourly'];
    if (rawHourly is List) {
      for (final item in rawHourly) {
        if (item is Map) {
          hourly.add(HourlyForecast.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return DayForecast(
      date: DateTime.tryParse(_asString(json['date']) ?? '') ?? DateTime.now(),
      maxTempC: _asNum(json['maxtempC']),
      minTempC: _asNum(json['mintempC']),
      avgTempC: _asNum(json['avgtempC']),
      sunHour: _asNum(json['sunHour']),
      uvIndex: _asInt(json['uvIndex']),
      totalSnowCm: _asNum(json['totalSnow_cm']),
      sunrise: _asString(astro['sunrise']),
      sunset: _asString(astro['sunset']),
      moonrise: _asString(astro['moonrise']),
      moonset: _asString(astro['moonset']),
      moonPhase: _asString(astro['moon_phase']),
      moonIllumination: _asInt(astro['moon_illumination']),
      hourly: hourly,
    );
  }
}

class WeatherData {
  WeatherData({
    required this.city,
    required this.query,
    required this.weatherUrl,
    this.region,
    this.country,
    this.latitude,
    this.longitude,
    this.population,
    this.fullAddress,
    this.tempC,
    this.tempF,
    this.feelsLikeC,
    this.feelsLikeF,
    this.humidity,
    this.windKmph,
    this.windMiles,
    this.windDir,
    this.windDirDeg,
    this.pressure,
    this.pressureInches,
    this.visibility,
    this.visibilityMiles,
    this.uvIndex,
    this.cloudCover,
    this.precipMm,
    this.precipInches,
    this.weatherCode,
    this.description = '',
    this.observationTime,
    this.forecast = const [],
  });

  final String city;
  final String query;
  final String weatherUrl;
  final String? region;
  final String? country;
  final double? latitude;
  final double? longitude;
  final int? population;
  String? fullAddress;
  final num? tempC;
  final num? tempF;
  final num? feelsLikeC;
  final num? feelsLikeF;
  final int? humidity;
  final int? windKmph;
  final int? windMiles;
  final String? windDir;
  final int? windDirDeg;
  final int? pressure;
  final int? pressureInches;
  final int? visibility;
  final int? visibilityMiles;
  final int? uvIndex;
  final int? cloudCover;
  final num? precipMm;
  final num? precipInches;
  final String? weatherCode;
  final String description;
  final String? observationTime;
  final List<DayForecast> forecast;

  bool get hasCoords => latitude != null && longitude != null;

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current =
        _firstMap(json['current_condition']) ?? const <String, dynamic>{};
    final nearest = _firstMap(json['nearest_area']);
    final request = _firstMap(json['request']);

    final forecast = <DayForecast>[];
    final rawWeather = json['weather'];
    if (rawWeather is List) {
      for (final item in rawWeather) {
        if (item is Map) {
          forecast.add(DayForecast.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final city =
        _asString(_firstValue(nearest?['areaName'])) ??
        _asString(request?['query']) ??
        '—';
    final faDesc = _firstValue(current['lang_fa']);
    final enDesc = _firstValue(current['weatherDesc']);

    return WeatherData(
      city: city,
      query: _asString(request?['query']) ?? city,
      weatherUrl: 'https://wttr.in/${Uri.encodeComponent(city)}',
      region: _asString(_firstValue(nearest?['region'])),
      country: _asString(_firstValue(nearest?['country'])),
      latitude: _asDouble(nearest?['latitude']),
      longitude: _asDouble(nearest?['longitude']),
      population: _asInt(nearest?['population']),
      fullAddress: _asString(json['full_address']),
      tempC: _asNum(current['temp_C']),
      tempF: _asNum(current['temp_F']),
      feelsLikeC: _asNum(current['FeelsLikeC']),
      feelsLikeF: _asNum(current['FeelsLikeF']),
      humidity: _asInt(current['humidity']),
      windKmph: _asInt(current['windspeedKmph']),
      windMiles: _asInt(current['windspeedMiles']),
      windDir: _asString(current['winddir16Point']),
      windDirDeg: _asInt(current['winddirDegree']),
      pressure: _asInt(current['pressure']),
      pressureInches: _asInt(current['pressureInches']),
      visibility: _asInt(current['visibility']),
      visibilityMiles: _asInt(current['visibilityMiles']),
      uvIndex: _asInt(current['uvIndex']),
      cloudCover: _asInt(current['cloudcover']),
      precipMm: _asNum(current['precipMM']),
      precipInches: _asNum(current['precipInches']),
      weatherCode: _asString(current['weatherCode']),
      description: faDesc.isNotEmpty ? faDesc : enDesc,
      observationTime: _asString(current['localObsDateTime']),
      forecast: forecast,
    );
  }
}
