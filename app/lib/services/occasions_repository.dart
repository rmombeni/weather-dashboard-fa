import 'dart:convert';

import '../data/occasions_catalog.dart';
import '../models/occasion.dart';
import '../services/occasions_api.dart';
import '../services/storage_service.dart';
import '../utils/jalali.dart';

class OccasionsView {
  const OccasionsView({required this.today, required this.upcoming});

  final List<OccasionOccurrence> today;
  final List<OccasionOccurrence> upcoming;
}

class OccasionsTimeline {
  const OccasionsTimeline({required this.past, required this.upcoming});

  final List<OccasionOccurrence> past;
  final List<OccasionOccurrence> upcoming;
}

class OccasionsRepository {
  OccasionsRepository({required this.storage, OccasionsApi? api})
    : _api = api ?? OccasionsApi();

  final StorageService storage;
  final OccasionsApi _api;

  static const _freshTtl = Duration(days: 7);
  static const _pastTtl = Duration(days: 365);

  final Map<String, Future<List<Occasion>>> _futures = {};
  final Map<String, List<Occasion>> _memory = {};

  Future<List<Occasion>> forMonth(
    int jalaliYear,
    int month, {
    bool force = false,
  }) {
    final key = '$jalaliYear-$month';
    if (!force) {
      final pending = _futures[key];
      if (pending != null) return pending;
      final cached = _memory[key];
      if (cached != null) return Future.value(cached);
    }
    late final Future<List<Occasion>> future;
    future = _loadMonth(jalaliYear, month, force: force).whenComplete(() {
      if (identical(_futures[key], future)) _futures.remove(key);
    });
    _futures[key] = future;
    return future;
  }

  Future<OccasionsView> view(DateTime now) async {
    final jalali = gregorianToJalali(now);
    final currentMonth = await forMonth(jalali.year, jalali.month);
    final occurrences = _dedupe([
      ..._resolve(kLocalOccasions, jalali.year),
      ..._resolve(kLocalOccasions, jalali.year + 1),
      ..._resolve(currentMonth, jalali.year),
    ]);

    final today = occurrences.where((item) => item.isOn(now)).toList()
      ..sort(_compare);

    final upcoming =
        occurrences.where((item) => item.daysUntil(now) > 0).toList()
          ..sort(_compare);

    return OccasionsView(today: today, upcoming: upcoming);
  }

  Future<OccasionsTimeline> timeline(DateTime now, {bool force = false}) async {
    final jalali = gregorianToJalali(now);
    final currentMonth = await forMonth(
      jalali.year,
      jalali.month,
      force: force,
    );
    final occurrences = _dedupe([
      ..._resolve(kLocalOccasions, jalali.year - 1),
      ..._resolve(kLocalOccasions, jalali.year),
      ..._resolve(kLocalOccasions, jalali.year + 1),
      ..._resolve(currentMonth, jalali.year),
    ]);

    final past =
        occurrences
            .where(
              (item) => item.daysUntil(now) < 0 && item.daysUntil(now) >= -366,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final upcoming =
        occurrences.where((item) => item.daysUntil(now) >= 0).toList()
          ..sort(_compare);

    return OccasionsTimeline(
      past: past.take(12).toList(growable: false),
      upcoming: upcoming.take(12).toList(growable: false),
    );
  }

  List<OccasionOccurrence> resolveYear(
    List<Occasion> occasions,
    int jalaliYear,
  ) => _resolve(occasions, jalaliYear);

  Future<List<Occasion>> _loadMonth(
    int jalaliYear,
    int month, {
    required bool force,
  }) async {
    final local = kLocalOccasions
        .where((occasion) => occasion.month == month)
        .toList();
    var remote = <Occasion>[];

    final cached = _readCache(jalaliYear, month);
    final now = DateTime.now();
    final ttl = _isPast(jalaliYear, month, now) ? _pastTtl : _freshTtl;
    final isFresh = cached != null && now.difference(cached.savedAt) < ttl;

    if (!force && isFresh) {
      remote = cached.items;
    } else {
      try {
        remote = await _api.fetchMonth(jalaliYear, month);
        if (remote.isNotEmpty) {
          await _writeCache(jalaliYear, month, remote);
        } else if (cached != null) {
          remote = cached.items;
        }
      } catch (_) {
        remote = cached?.items ?? <Occasion>[];
      }
    }

    final merged = _merge(local, remote);
    _memory['$jalaliYear-$month'] = merged;
    return merged;
  }

  bool _isPast(int year, int month, DateTime now) {
    final current = gregorianToJalali(now);
    return year < current.year ||
        (year == current.year && month < current.month);
  }

  List<Occasion> _merge(List<Occasion> local, List<Occasion> remote) {
    final result = <Occasion>[];
    final seen = <String>{};

    for (final occasion in local) {
      final key =
          '${occasion.month}-${occasion.day}-${_normalize(occasion.titleFa)}';
      if (seen.add(key)) result.add(occasion);
    }

    for (final occasion in remote) {
      final key =
          '${occasion.month}-${occasion.day}-${_normalize(occasion.titleFa)}';
      if (!seen.add(key)) continue;
      final overlapsLocal = local.any(
        (item) =>
            item.month == occasion.month &&
            item.day == occasion.day &&
            item.theme == occasion.theme,
      );
      if (overlapsLocal) continue;
      result.add(occasion);
    }

    result.sort(_compareOccasions);
    return result;
  }

  List<OccasionOccurrence> _dedupe(List<OccasionOccurrence> items) {
    final result = <OccasionOccurrence>[];
    final seen = <String>{};
    for (final item in items) {
      final key =
          '${item.jalaliYear}-${item.month}-${item.day}-${_normalize(item.occasion.titleFa)}';
      if (seen.add(key)) result.add(item);
    }
    return result;
  }

  List<OccasionOccurrence> _resolve(List<Occasion> occasions, int jalaliYear) {
    return occasions.map((occasion) {
      final date = jalaliToGregorianParts(
        jalaliYear,
        occasion.month,
        occasion.day,
      );
      return OccasionOccurrence(
        occasion: occasion,
        date: date,
        jalaliYear: jalaliYear,
        month: occasion.month,
        day: occasion.day,
      );
    }).toList();
  }

  _CachedOccasions? _readCache(int jalaliYear, int month) {
    final raw = storage.loadOccasionsMonth(jalaliYear, month);
    final savedAt = storage.loadOccasionsMonthSavedAt(jalaliYear, month);
    if (raw == null || raw.isEmpty || savedAt == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      final items = <Occasion>[];
      for (final item in decoded) {
        if (item is Map) {
          items.add(Occasion.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return _CachedOccasions(items: items, savedAt: savedAt);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCache(
    int jalaliYear,
    int month,
    List<Occasion> occasions,
  ) async {
    final raw = jsonEncode(
      occasions.map((occasion) => occasion.toJson()).toList(),
    );
    await storage.saveOccasionsMonth(jalaliYear, month, raw);
  }

  static String _normalize(String value) => value
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .trim();

  static int _compare(OccasionOccurrence a, OccasionOccurrence b) {
    final dateCompare = a.date.compareTo(b.date);
    if (dateCompare != 0) return dateCompare;
    return _compareOccasions(a.occasion, b.occasion);
  }

  static int _compareOccasions(Occasion a, Occasion b) {
    final monthCompare = a.month.compareTo(b.month);
    if (monthCompare != 0) return monthCompare;
    final dayCompare = a.day.compareTo(b.day);
    if (dayCompare != 0) return dayCompare;
    return a.titleFa.compareTo(b.titleFa);
  }
}

class _CachedOccasions {
  const _CachedOccasions({required this.items, required this.savedAt});

  final List<Occasion> items;
  final DateTime savedAt;
}
