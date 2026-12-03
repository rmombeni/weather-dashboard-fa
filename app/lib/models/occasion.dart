enum OccasionTheme {
  yalda,
  nowruz,
  spring,
  fire,
  mehregan,
  national,
  mourning,
  celebration,
  general,
}

class Occasion {
  const Occasion({
    required this.id,
    required this.titleFa,
    this.titleEn,
    this.descriptionFa,
    this.descriptionEn,
    required this.month,
    required this.day,
    this.theme = OccasionTheme.general,
    this.isOfficialHoliday = false,
    this.notable = false,
  });

  final String id;
  final String titleFa;
  final String? titleEn;
  final String? descriptionFa;
  final String? descriptionEn;
  final int month;
  final int day;
  final OccasionTheme theme;
  final bool isOfficialHoliday;
  final bool notable;

  String title(bool fa) => fa ? titleFa : (titleEn ?? titleFa);

  String? description(bool fa) =>
      fa ? descriptionFa : (descriptionEn ?? descriptionFa);

  Map<String, dynamic> toJson() => {
    'id': id,
    'titleFa': titleFa,
    'titleEn': titleEn,
    'descriptionFa': descriptionFa,
    'descriptionEn': descriptionEn,
    'month': month,
    'day': day,
    'theme': theme.name,
    'isOfficialHoliday': isOfficialHoliday,
    'notable': notable,
  };

  factory Occasion.fromJson(Map<String, dynamic> json) {
    final themeName = json['theme'];
    final theme = OccasionTheme.values.firstWhere(
      (value) => value.name == themeName,
      orElse: () => OccasionTheme.general,
    );
    return Occasion(
      id: json['id'] as String? ?? 'occasion',
      titleFa: json['titleFa'] as String? ?? '',
      titleEn: json['titleEn'] as String?,
      descriptionFa: json['descriptionFa'] as String?,
      descriptionEn: json['descriptionEn'] as String?,
      month: (json['month'] as num?)?.toInt() ?? 1,
      day: (json['day'] as num?)?.toInt() ?? 1,
      theme: theme,
      isOfficialHoliday: json['isOfficialHoliday'] == true,
      notable: json['notable'] == true,
    );
  }
}

class OccasionOccurrence {
  const OccasionOccurrence({
    required this.occasion,
    required this.date,
    required this.jalaliYear,
    required this.month,
    required this.day,
  });

  final Occasion occasion;
  final DateTime date;
  final int jalaliYear;
  final int month;
  final int day;

  int daysUntil(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final target = DateTime.utc(date.year, date.month, date.day);
    return target.difference(today).inDays;
  }

  bool isOn(DateTime now) => daysUntil(now) == 0;
}
