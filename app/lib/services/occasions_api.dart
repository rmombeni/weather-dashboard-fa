import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/occasion.dart';
import '../utils/jalali.dart';

class OccasionsApiException implements Exception {
  const OccasionsApiException(this.message);

  final String message;

  @override
  String toString() => 'OccasionsApiException: $message';
}

class OccasionsApi {
  OccasionsApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _baseUrl = 'https://holidayapi.ir/jalali';
  static const _timeout = Duration(seconds: 8);
  static const _batchSize = 10;
  static const _headers = {
    'Accept': 'application/json',
    'User-Agent': 'HavaShenasi/3.0 (+https://github.com/rmombeni/weather-dashboard-fa; info@timit.ir)',
  };

  static const _genericTitles = {
    'جمعه',
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'سه شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'پنج‌شنبه',
    'پنج شنبه',
  };

  static const _occasionKeywords = [
    'نوروز',
    'یلدا',
    'مهرگان',
    'سپندارمذگان',
    'چهارشنبه',
    'سیزده',
    'خلیج فارس',
  ];

  static const _notableKeywords = [
    'نوروز',
    'یلدا',
    'فطر',
    'قربان',
    'غدیر',
    'عاشورا',
    'تاسوعا',
    'انقلاب اسلامی',
    'مبعث',
    'سیزده',
    'جمهوری اسلامی',
    'مهرگان',
    'چهارشنبه',
  ];

  static const _gregorianMonths = [
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  Future<List<Occasion>> fetchMonth(int jalaliYear, int month) async {
    final days = jalaliMonthLength(jalaliYear, month);
    if (days <= 0) return const [];

    final result = <Occasion>[];
    final seen = <String>{};

    for (var start = 1; start <= days; start += _batchSize) {
      final end = start + _batchSize - 1 > days ? days : start + _batchSize - 1;
      final batch = <Future<List<Occasion>>>[
        for (var day = start; day <= end; day++)
          _fetchDay(jalaliYear, month, day),
      ];
      final responses = await Future.wait(batch);
      for (final occasions in responses) {
        for (final occasion in occasions) {
          final key =
              '${occasion.month}-${occasion.day}-${_normalize(occasion.titleFa)}';
          if (seen.add(key)) result.add(occasion);
        }
      }
    }

    result.sort(_compare);
    return result;
  }

  Future<List<Occasion>> _fetchDay(int jalaliYear, int month, int day) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/$jalaliYear/$month/$day'),
            headers: _headers,
          )
          .timeout(_timeout);
      if (response.statusCode != 200) return const [];
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) return const [];
      final events = decoded['events'];
      if (events is! List) return const [];

      final result = <Occasion>[];
      var index = 0;
      for (final raw in events) {
        if (raw is! Map) continue;
        final title = _cleanTitle(raw['description']);
        if (title.isEmpty) continue;
        if (_genericTitles.contains(title)) continue;
        if (!_isOccasion(
          title,
          raw['additional_description'],
          raw['is_holiday'],
        )) {
          continue;
        }
        result.add(
          Occasion(
            id: 'api-$jalaliYear-$month-$day-${index++}',
            titleFa: title,
            month: month,
            day: day,
            theme: _themeFor(title),
            isOfficialHoliday: raw['is_holiday'] == true,
            notable: _isNotable(title),
          ),
        );
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  bool _isOccasion(String title, Object? additional, Object? holiday) {
    if (holiday == true) return true;
    if (title.contains('قدس')) return true;
    if (title.startsWith('روز جهانی')) return false;
    if (_looksForeign(additional)) return false;
    if (_startsWithDigit(additional)) return true;
    return _occasionKeywords.any(title.contains);
  }

  bool _looksForeign(Object? value) {
    if (value is! String) return false;
    final text = _normalizeDigits(value).trim().toLowerCase();
    if (text.isEmpty) return false;
    if (_gregorianMonths.any(text.startsWith)) return true;
    final match = RegExp(r'(\d{4})\s*$').firstMatch(text);
    final year = match == null ? null : int.tryParse(match.group(1)!);
    return year != null && year > 1500;
  }

  String _normalizeDigits(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      if (rune >= 0x06f0 && rune <= 0x06f9) {
        buffer.writeCharCode(rune - 0x06f0 + 0x30);
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(rune - 0x0660 + 0x30);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  bool _startsWithDigit(Object? value) {
    if (value is! String) return false;
    for (final rune in value.trim().runes) {
      if (rune == 0x20) continue;
      return (rune >= 0x30 && rune <= 0x39) ||
          (rune >= 0x06f0 && rune <= 0x06f9) ||
          (rune >= 0x0660 && rune <= 0x0669);
    }
    return false;
  }

  String _cleanTitle(Object? value) {
    if (value is! String) return '';
    final collapsed = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return collapsed.replaceFirst(RegExp(r'^[\s\-–—•.،:;]+'), '').trim();
  }

  String _normalize(String value) => value
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  bool _hasWord(String text, String word) {
    final tokens = text.split(RegExp(r'[\s،؛:,.()\[\]{}«»\-–—/\\]+'));
    return tokens.contains(word);
  }

  OccasionTheme _themeFor(String title) {
    bool has(List<String> words) => words.any(title.contains);

    if (has(['یلدا'])) return OccasionTheme.yalda;
    if (has(['نوروز'])) return OccasionTheme.nowruz;
    if (has(['طبیعت', 'سیزده'])) return OccasionTheme.spring;
    if (has(['چهارشنبه'])) return OccasionTheme.fire;
    if (has(['مهرگان'])) return OccasionTheme.mehregan;
    if (_hasWord(title, 'ملی') ||
        _hasWord(title, 'انقلاب') ||
        _hasWord(title, 'جمهوری') ||
        title.contains('نفت') ||
        title.contains('خلیج فارس')) {
      return OccasionTheme.national;
    }
    if (has(['شهادت', 'رحلت', 'عاشورا', 'تاسوعا', 'اربعین', 'قیام'])) {
      return OccasionTheme.mourning;
    }
    if (has(['عید', 'ولادت', 'مبعث', 'غدیر', 'فطر', 'قربان', 'بعثت'])) {
      return OccasionTheme.celebration;
    }
    return OccasionTheme.general;
  }

  bool _isNotable(String title) => _notableKeywords.any(title.contains);

  static int _compare(Occasion a, Occasion b) {
    final monthCompare = a.month.compareTo(b.month);
    if (monthCompare != 0) return monthCompare;
    final dayCompare = a.day.compareTo(b.day);
    if (dayCompare != 0) return dayCompare;
    return a.titleFa.compareTo(b.titleFa);
  }
}
