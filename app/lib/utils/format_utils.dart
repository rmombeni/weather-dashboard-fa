import 'dart:math' as math;

const List<String> _persianDigits = [
  '۰',
  '۱',
  '۲',
  '۳',
  '۴',
  '۵',
  '۶',
  '۷',
  '۸',
  '۹',
];

String toFaDigits(String input) => input.replaceAllMapped(
  RegExp(r'[0-9]'),
  (match) => _persianDigits[int.parse(match.group(0)!)],
);

String _group(String digits, String separator) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(separator);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatNumber(
  num? value, {
  required bool fa,
  int decimals = 0,
  bool grouping = true,
}) {
  if (value == null || value.isNaN || value.isInfinite) return '—';
  final negative = value < 0;
  final abs = value.abs();
  String intPart;
  String fraction = '';
  if (decimals > 0) {
    final fixed = abs.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    intPart = parts.first;
    fraction = parts.length > 1 ? parts[1] : '';
  } else {
    intPart = abs.round().toString();
  }
  var out = grouping ? _group(intPart, fa ? '٬' : ',') : intPart;
  if (decimals > 0) out += '${fa ? '٫' : '.'}$fraction';
  if (negative) out = '${fa ? '−' : '-'}$out';
  return fa ? toFaDigits(out) : out;
}

class Fmt {
  const Fmt({required this.fa, required this.metric});

  final bool fa;
  final bool metric;

  String n(num? value, {int decimals = 0}) =>
      formatNumber(value, fa: fa, decimals: decimals);

  String temp(num? celsius, {bool withUnit = true, int decimals = 0}) {
    if (celsius == null) return '—';
    final value = metric ? celsius : celsius * 9 / 5 + 32;
    final text = n(value, decimals: decimals);
    if (!withUnit) return text;
    return '$text°${metric ? 'C' : 'F'}';
  }

  String wind(num? kmh) {
    if (kmh == null) return '—';
    final value = metric ? kmh : kmh * 0.621371;
    return '${n(value)} ${metric ? 'km/h' : 'mph'}';
  }

  String pressure(num? hpa) {
    if (hpa == null) return '—';
    final value = metric ? hpa : hpa * 0.02953;
    return metric ? '${n(value)} hPa' : '${n(value, decimals: 1)} inHg';
  }

  String visibility(num? km) {
    if (km == null) return '—';
    final value = metric ? km : km * 0.621371;
    return '${n(value, decimals: value < 10 ? 1 : 0)} ${metric ? 'km' : 'mi'}';
  }

  String precip(num? mm) {
    if (mm == null) return '—';
    final value = metric ? mm : mm / 25.4;
    return '${n(value, decimals: 1)} ${metric ? 'mm' : 'in'}';
  }

  String snow(num? cm) {
    if (cm == null) return '—';
    final value = metric ? cm : cm / 2.54;
    return '${n(value, decimals: 1)} ${metric ? 'cm' : 'in'}';
  }

  String snowDepth(num? meters) {
    if (meters == null) return '—';
    final cm = meters * 100;
    final value = metric ? cm : cm / 2.54;
    return '${n(value, decimals: 1)} ${metric ? 'cm' : 'in'}';
  }

  String radiation(num? wm2) =>
      wm2 == null ? '—' : '${n(wm2, decimals: 0)} W/m²';

  String et0(num? mm) => precip(mm);

  String elevation(num? meters) {
    if (meters == null) return '—';
    final value = metric ? meters : meters * 3.28084;
    return '${n(value)} ${metric ? 'm' : 'ft'}';
  }

  String percent(num? value) =>
      value == null ? '—' : '${n(value)}${fa ? '٪' : '%'}';

  String population(int? value) => value == null || value <= 0 ? '—' : n(value);

  String coordinates(double? lat, double? lon) {
    if (lat == null || lon == null) return '—';
    final latDir = lat >= 0 ? 'N' : 'S';
    final lonDir = lon >= 0 ? 'E' : 'W';
    return '${n(lat.abs(), decimals: 2)}° $latDir · '
        '${n(lon.abs(), decimals: 2)}° $lonDir';
  }

  String aqi(num? value) => value == null ? '—' : n(value);
}

const List<String> _dirsEn = [
  'N',
  'NNE',
  'NE',
  'ENE',
  'E',
  'ESE',
  'SE',
  'SSE',
  'S',
  'SSW',
  'SW',
  'WSW',
  'W',
  'WNW',
  'NW',
  'NNW',
];

const List<String> _dirsFa = [
  'شمال',
  'شمال شمال‌شرقی',
  'شمال‌شرقی',
  'شرق شمال‌شرقی',
  'شرق',
  'شرق جنوب‌شرقی',
  'جنوب‌شرقی',
  'جنوب جنوب‌شرقی',
  'جنوب',
  'جنوب جنوب‌غربی',
  'جنوب‌غربی',
  'غرب جنوب‌غربی',
  'غرب',
  'غرب شمال‌غربی',
  'شمال‌غربی',
  'شمال شمال‌غربی',
];

String windDirection(num? degrees, bool fa) {
  if (degrees == null) return '—';
  final normalized = ((degrees % 360) + 360) % 360;
  final index = ((normalized + 11.25) / 22.5).floor() % 16;
  return fa ? _dirsFa[index] : _dirsEn[index];
}

class UvInfo {
  const UvInfo(this.label, this.level);

  final String label;
  final int level;
}

UvInfo uvInfo(num? uv, bool fa) {
  if (uv == null) return UvInfo(fa ? '—' : '—', 0);
  final value = uv.toDouble();
  if (value <= 2) return UvInfo(fa ? 'کم' : 'Low', 0);
  if (value <= 5) return UvInfo(fa ? 'متوسط' : 'Moderate', 1);
  if (value <= 7) return UvInfo(fa ? 'زیاد' : 'High', 2);
  if (value <= 10) return UvInfo(fa ? 'خیلی زیاد' : 'Very high', 3);
  return UvInfo(fa ? 'شدید' : 'Extreme', 4);
}

class AqiInfo {
  const AqiInfo(this.label, this.level);

  final String label;
  final int level;
}

AqiInfo aqiInfo(num? aqi, bool fa, {bool us = false}) {
  if (aqi == null) return AqiInfo(fa ? 'نامشخص' : 'Unknown', -1);
  final value = aqi.toDouble();
  if (us) {
    if (value <= 50) return AqiInfo(fa ? 'خوب' : 'Good', 0);
    if (value <= 100) return AqiInfo(fa ? 'متوسط' : 'Moderate', 1);
    if (value <= 150) {
      return AqiInfo(
        fa ? 'ناسالم برای گروه‌های حساس' : 'Unhealthy for sensitive groups',
        2,
      );
    }
    if (value <= 200) return AqiInfo(fa ? 'ناسالم' : 'Unhealthy', 3);
    if (value <= 300) return AqiInfo(fa ? 'خیلی ناسالم' : 'Very unhealthy', 4);
    return AqiInfo(fa ? 'خطرناک' : 'Hazardous', 5);
  }
  if (value <= 20) return AqiInfo(fa ? 'خوب' : 'Good', 0);
  if (value <= 40) return AqiInfo(fa ? 'قابل قبول' : 'Fair', 1);
  if (value <= 60) return AqiInfo(fa ? 'متوسط' : 'Moderate', 2);
  if (value <= 80) return AqiInfo(fa ? 'ضعیف' : 'Poor', 3);
  if (value <= 100) return AqiInfo(fa ? 'خیلی ضعیف' : 'Very poor', 4);
  return AqiInfo(fa ? 'بسیار ضعیف' : 'Extremely poor', 5);
}

double clampDouble(num value, double min, double max) =>
    math.min(max, math.max(min, value.toDouble()));
