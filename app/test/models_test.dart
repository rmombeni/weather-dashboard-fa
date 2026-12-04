import 'package:flutter_test/flutter_test.dart';
import 'package:weather_dashboard_fa/models/models.dart';

void main() {
  group('WeatherBundle.fromOpenMeteo', () {
    test('parses current, daily and minutely values', () {
      final bundle = WeatherBundle.fromOpenMeteo(
        {
          'timezone': 'Asia/Tehran',
          'timezone_abbreviation': '+0330',
          'utc_offset_seconds': 12600,
          'current': {
            'time': '2026-12-04T10:00',
            'temperature_2m': 12.4,
            'relative_humidity_2m': 48,
            'is_day': 1,
            'weather_code': 2,
            'wind_speed_10m': 14.5,
          },
          'hourly': {
            'time': [
              '2026-12-04T09:00',
              '2026-12-04T10:00',
              '2026-12-04T11:00',
            ],
            'temperature_2m': [11.0, 12.4, 13.0],
            'precipitation_probability': [10, 20, 15],
            'weather_code': [1, 2, 2],
            'is_day': [1, 1, 1],
          },
          'daily': {
            'time': ['2026-12-04'],
            'temperature_2m_max': [15.0],
            'temperature_2m_min': [4.0],
            'sunrise': ['2026-12-04T06:55'],
            'sunset': ['2026-12-04T16:52'],
            'precipitation_sum': [0.4],
            'precipitation_probability_max': [20],
            'weather_code': [2],
            'uv_index_max': [3.2],
          },
          'minutely_15': {
            'time': ['2026-12-04T10:00', '2026-12-04T10:15'],
            'precipitation': [0.0, 0.1],
          },
        },
        null,
        GeoLocation.tehran,
      );

      expect(bundle.timezone, 'Asia/Tehran');
      expect(bundle.utcOffsetSeconds, 12600);
      expect(bundle.current.tempC, 12.4);
      expect(bundle.current.weatherCode, 2);
      expect(bundle.today?.tempMaxC, 15.0);
      expect(bundle.today?.sunrise, DateTime(2026, 12, 4, 6, 55));
      expect(bundle.next24Hours, hasLength(2));
      expect(bundle.next2Hours, hasLength(2));
    });

    test('keeps missing values nullable instead of crashing', () {
      final bundle = WeatherBundle.fromOpenMeteo(
        {
          'current': {'time': '2026-12-04T10:00'},
          'daily': {
            'time': ['2026-12-04'],
          },
        },
        null,
        GeoLocation.tehran,
      );

      expect(bundle.current.tempC, isNull);
      expect(bundle.today?.tempMaxC, isNull);
      expect(bundle.daily, hasLength(1));
    });
  });

  test('GeoLocation JSON round-trips', () {
    final json = GeoLocation.tehran.toJson();
    final restored = GeoLocation.fromJson(json);

    expect(restored.id, GeoLocation.tehran.id);
    expect(restored.latitude, GeoLocation.tehran.latitude);
    expect(restored.name(false), 'Tehran');
  });

  test('ClimateComparison reports whether it has data', () {
    const empty = ClimateComparison(years: 5, days: 7);
    const full = ClimateComparison(
      years: 5,
      days: 7,
      normalMaxC: 14,
      normalMinC: 5,
    );

    expect(empty.hasData, isFalse);
    expect(full.hasData, isTrue);
  });
}
