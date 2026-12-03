import 'format_utils.dart';

class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;
}

const List<String> jalaliMonthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

const List<String> _gregorianMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _gregorianMonthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const Map<int, String> _weekdayNamesFa = {
  1: 'دوشنبه',
  2: 'سه‌شنبه',
  3: 'چهارشنبه',
  4: 'پنجشنبه',
  5: 'جمعه',
  6: 'شنبه',
  7: 'یکشنبه',
};

const Map<int, String> _weekdayNamesEn = {
  1: 'Monday',
  2: 'Tuesday',
  3: 'Wednesday',
  4: 'Thursday',
  5: 'Friday',
  6: 'Saturday',
  7: 'Sunday',
};

const Map<int, String> _weekdayShortEn = {
  1: 'Mon',
  2: 'Tue',
  3: 'Wed',
  4: 'Thu',
  5: 'Fri',
  6: 'Sat',
  7: 'Sun',
};

JalaliDate gregorianToJalali(DateTime date) =>
    gregorianToJalaliParts(date.year, date.month, date.day);

JalaliDate gregorianToJalaliParts(int gy, int gm, int gd) {
  const gDaysInMonth = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  final gy2 = gm > 2 ? gy + 1 : gy;

  var days =
      355666 +
      (365 * gy) +
      ((gy2 + 3) ~/ 4) -
      ((gy2 + 99) ~/ 100) +
      ((gy2 + 399) ~/ 400) +
      gd +
      gDaysInMonth[gm - 1];

  var jy = -1595 + (33 * (days ~/ 12053));
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;

  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }

  int jm;
  int jd;
  if (days < 186) {
    jm = 1 + (days ~/ 31);
    jd = 1 + (days % 31);
  } else {
    jm = 7 + ((days - 186) ~/ 30);
    jd = 1 + ((days - 186) % 30);
  }

  return JalaliDate(jy, jm, jd);
}

DateTime jalaliToGregorian(JalaliDate date) =>
    jalaliToGregorianParts(date.year, date.month, date.day);

DateTime jalaliToGregorianParts(int jy, int jm, int jd) {
  final start = _jalaliNewYear(jy);
  final dayOfYear = (jm <= 7 ? (jm - 1) * 31 : 186 + (jm - 7) * 30) + jd;
  final result = DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).add(Duration(days: dayOfYear - 1));
  return DateTime(result.year, result.month, result.day);
}

DateTime _jalaliNewYear(int jy) {
  var day = DateTime.utc(jy + 621, 3, 1);
  final limit = DateTime.utc(jy + 621, 4, 15);
  while (day.isBefore(limit)) {
    final j = gregorianToJalaliParts(day.year, day.month, day.day);
    if (j.year == jy && j.month == 1 && j.day == 1) {
      return DateTime(day.year, day.month, day.day);
    }
    day = day.add(const Duration(days: 1));
  }
  return DateTime(jy + 621, 3, 21);
}

String weekdayFa(DateTime date) => _weekdayNamesFa[date.weekday] ?? '';

String weekdayEn(DateTime date) => _weekdayNamesEn[date.weekday] ?? '';

String weekdayShortEn(DateTime date) => _weekdayShortEn[date.weekday] ?? '';

String weekday(DateTime date, bool fa) =>
    fa ? weekdayFa(date) : weekdayEn(date);

String weekdayShort(DateTime date, bool fa) =>
    fa ? weekdayFa(date) : weekdayShortEn(date);

String monthEn(int month) =>
    (month >= 1 && month <= 12) ? _gregorianMonthNames[month - 1] : '';

String monthShortEn(int month) =>
    (month >= 1 && month <= 12) ? _gregorianMonthShort[month - 1] : '';

String jalaliMonth(int month) =>
    (month >= 1 && month <= 12) ? jalaliMonthNames[month - 1] : '';

int jalaliMonthLength(int year, int month) {
  if (month < 1 || month > 12) return 0;
  final start = jalaliToGregorianParts(year, month, 1);
  final next = month == 12
      ? jalaliToGregorianParts(year + 1, 1, 1)
      : jalaliToGregorianParts(year, month + 1, 1);
  return next.difference(start).inDays;
}

String formatDate(
  DateTime date, {
  required bool fa,
  bool withWeekday = true,
  bool withYear = false,
}) {
  if (fa) {
    final j = gregorianToJalali(date);
    final base = '${formatNumber(j.day, fa: true)} ${jalaliMonth(j.month)}';
    final year = withYear
        ? ' ${formatNumber(j.year, fa: true, grouping: false)}'
        : '';
    return withWeekday ? '${weekdayFa(date)} $base$year' : '$base$year';
  }
  final base =
      '${monthShortEn(date.month)} ${formatNumber(date.day, fa: false)}';
  final year = withYear ? ', ${date.year}' : '';
  return withWeekday ? '${weekdayEn(date)}, $base$year' : '$base$year';
}

String formatDateShort(DateTime date, {required bool fa}) {
  if (fa) {
    final j = gregorianToJalali(date);
    return '${formatNumber(j.day, fa: true)} ${jalaliMonth(j.month)}';
  }
  return '${monthShortEn(date.month)} ${formatNumber(date.day, fa: false)}';
}

String formatTime(DateTime date, {required bool fa}) {
  if (fa) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return toFaDigits('$hour:$minute');
  }
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $suffix';
}

String formatTimeFromIso(String? iso, {required bool fa}) {
  if (iso == null || iso.isEmpty) return '—';
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  return formatTime(parsed, fa: fa);
}

String formatHour(DateTime date, {required bool fa}) =>
    formatTime(DateTime(date.year, date.month, date.day, date.hour), fa: fa);

String formatDuration(num? seconds, {required bool fa}) {
  if (seconds == null || seconds <= 0) return '—';
  final total = seconds.round();
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  if (hours > 0 && minutes > 0) {
    return fa
        ? '${formatNumber(hours, fa: true)} ساعت و ${formatNumber(minutes, fa: true)} دقیقه'
        : '${hours}h ${minutes}m';
  }
  if (hours > 0) {
    return fa ? '${formatNumber(hours, fa: true)} ساعت' : '${hours}h';
  }
  return fa ? '${formatNumber(minutes, fa: true)} دقیقه' : '${minutes}m';
}

String formatUtcOffset(int seconds, {required bool fa}) {
  final sign = seconds < 0 ? '-' : '+';
  final abs = seconds.abs();
  final hours = abs ~/ 3600;
  final minutes = (abs % 3600) ~/ 60;
  final text = 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  return fa ? toFaDigits(text) : text;
}

String relativeTime(DateTime time, {required bool fa, DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(time);
  if (diff.inSeconds < 60) return fa ? 'همین حالا' : 'just now';
  if (diff.inMinutes < 60) {
    return fa
        ? '${formatNumber(diff.inMinutes, fa: true)} دقیقه پیش'
        : '${diff.inMinutes} min ago';
  }
  if (diff.inHours < 24) {
    return fa
        ? '${formatNumber(diff.inHours, fa: true)} ساعت پیش'
        : '${diff.inHours} h ago';
  }
  return formatDate(time, fa: fa);
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime truncateToHour(DateTime date) =>
    DateTime(date.year, date.month, date.day, date.hour);

bool isTomorrow(DateTime date, DateTime today) {
  final tomorrow = startOfDay(today).add(const Duration(days: 1));
  return isSameDay(date, tomorrow);
}
