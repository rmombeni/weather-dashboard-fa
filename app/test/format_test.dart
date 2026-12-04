import 'package:flutter_test/flutter_test.dart';
import 'package:weather_dashboard_fa/utils/format_utils.dart';

void main() {
  group('Fmt', () {
    test('formats metric temperatures', () {
      const fmt = Fmt(fa: false, metric: true);
      expect(fmt.temp(20), '20°C');
      expect(fmt.wind(10), '10 km/h');
    });

    test('converts to imperial units', () {
      const fmt = Fmt(fa: false, metric: false);
      expect(fmt.temp(20), '68°F');
      expect(fmt.wind(10), '6 mph');
    });

    test('uses Persian digits when requested', () {
      const fmt = Fmt(fa: true, metric: true);
      expect(fmt.temp(20), '۲۰°C');
      expect(fmt.percent(40), '۴۰٪');
    });
  });
}
