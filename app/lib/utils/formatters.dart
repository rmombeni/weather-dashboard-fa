import 'jalali.dart';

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

String toPersianDigits(Object? input) {
  if (input == null) return '';
  return input.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => _persianDigits[int.parse(match.group(0)!)],
  );
}

String fa(Object? value) {
  if (value == null) return '—';
  if (value is num) {
    if (value is double && value == value.roundToDouble()) {
      return toPersianDigits(value.toInt().toString());
    }
    return toPersianDigits(value.toString());
  }
  return toPersianDigits(value.toString());
}

String jalaliTodayLabel(DateTime date) {
  final jalali = gregorianToJalali(date);
  return '${weekdayFa(date)} ${fa(jalali.day)} ${jalaliMonthNames[jalali.month - 1]} ${fa(jalali.year)}';
}

String shortJalali(DateTime date) {
  final jalali = gregorianToJalali(date);
  return '${fa(jalali.day)} ${jalaliMonthNames[jalali.month - 1]}';
}

const Map<String, String> _weatherIcons = {
  '113': '☀️',
  '116': '⛅',
  '119': '☁️',
  '122': '☁️',
  '143': '🌫️',
  '248': '🌫️',
  '260': '🌫️',
  '176': '🌦️',
  '263': '🌦️',
  '266': '🌦️',
  '293': '🌦️',
  '353': '🌦️',
  '179': '🌨️',
  '182': '🌨️',
  '317': '🌨️',
  '320': '🌨️',
  '323': '🌨️',
  '362': '🌨️',
  '365': '🌨️',
  '368': '🌨️',
  '185': '🌧️',
  '281': '🌧️',
  '284': '🌧️',
  '296': '🌧️',
  '299': '🌧️',
  '302': '🌧️',
  '305': '🌧️',
  '308': '🌧️',
  '311': '🌧️',
  '314': '🌧️',
  '356': '🌧️',
  '200': '⛈️',
  '359': '⛈️',
  '386': '⛈️',
  '389': '⛈️',
  '392': '⛈️',
  '395': '⛈️',
  '227': '🌨️',
  '230': '❄️',
  '326': '❄️',
  '329': '❄️',
  '332': '❄️',
  '335': '❄️',
  '338': '❄️',
  '371': '❄️',
  '350': '🧊',
  '374': '🧊',
  '377': '🧊',
};

String iconFor(String? code) => _weatherIcons[code] ?? '⛅';

const Map<String, String> _windDirections = {
  'N': 'شمال',
  'NNE': 'شمال شمال‌شرقی',
  'NE': 'شمال‌شرقی',
  'ENE': 'شرق شمال‌شرقی',
  'E': 'شرق',
  'ESE': 'شرق جنوب‌شرقی',
  'SE': 'جنوب‌شرقی',
  'SSE': 'جنوب جنوب‌شرقی',
  'S': 'جنوب',
  'SSW': 'جنوب جنوب‌غربی',
  'SW': 'جنوب‌غربی',
  'WSW': 'غرب جنوب‌غربی',
  'W': 'غرب',
  'WNW': 'غرب شمال‌غربی',
  'NW': 'شمال‌غربی',
  'NNW': 'شمال شمال‌غربی',
};

String windFa(String? dir) => _windDirections[dir] ?? (dir ?? '—');

const Map<String, String> _moonPhases = {
  'New Moon': 'ماه نو',
  'Waxing Crescent': 'هلال رو به رشد',
  'First Quarter': 'تربیع اول',
  'Waxing Gibbous': 'بدر ناقص (رو به رشد)',
  'Full Moon': 'ماه کامل (بدر)',
  'Waning Gibbous': 'بدر ناقص (رو به کاهش)',
  'Last Quarter': 'تربیع آخر',
  'Waning Crescent': 'هلال رو به کاهش',
};

String moonFa(String? phase) => _moonPhases[phase] ?? (phase ?? '—');

String uvLevelFa(num? uv) {
  if (uv == null) return '—';
  final value = uv.round();
  if (value <= 2) return 'کم';
  if (value <= 5) return 'متوسط';
  if (value <= 7) return 'زیاد';
  if (value <= 10) return 'خیلی‌زیاد';
  return 'شدید';
}

String timeAmPmToFa(String? value) {
  if (value == null || value.isEmpty) return '—';
  final match = RegExp(
    r'(\d+):(\d+)\s*(AM|PM)',
    caseSensitive: false,
  ).firstMatch(value);
  if (match == null) return value;
  final hour = int.parse(match.group(1)!);
  final minute = match.group(2)!;
  final suffix = match.group(3)!.toUpperCase() == 'AM' ? 'ق.ظ' : 'ب.ظ';
  return '${toPersianDigits(hour.toString().padLeft(2, '0'))}:${toPersianDigits(minute)} $suffix';
}

String hourLabelFa(String time) {
  final value = int.tryParse(time) ?? 0;
  final hour = value ~/ 100;
  return '${toPersianDigits(hour.toString().padLeft(2, '0'))}:۰۰';
}
