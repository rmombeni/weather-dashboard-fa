enum WeatherSourceKind { openMeteo, wttr }

class WeatherSourceInfo {
  const WeatherSourceInfo({
    required this.id,
    required this.kind,
    required this.nameFa,
    required this.nameEn,
    required this.descriptionFa,
    required this.descriptionEn,
    required this.maxDays,
    this.model,
    this.recommended = false,
    this.hasAirQuality = true,
  });

  final String id;
  final WeatherSourceKind kind;
  final String nameFa;
  final String nameEn;
  final String descriptionFa;
  final String descriptionEn;
  final int maxDays;
  final String? model;
  final bool recommended;
  final bool hasAirQuality;

  String name(bool fa) => fa ? nameFa : nameEn;

  String description(bool fa) => fa ? descriptionFa : descriptionEn;
}

const List<WeatherSourceInfo> weatherSources = [
  WeatherSourceInfo(
    id: 'open_meteo_best',
    kind: WeatherSourceKind.openMeteo,
    model: 'best_match',
    nameFa: 'Open-Meteo (ترکیبی)',
    nameEn: 'Open-Meteo (Best Match)',
    descriptionFa:
        'دقیق‌ترین حالت؛ ترکیب چند مدل معتبر، پیش‌بینی ۷ روزه و کیفیت هوا',
    descriptionEn: 'Best overall match; blends leading models with a 7-day forecast and air quality',
    maxDays: 7,
    recommended: true,
  ),
  WeatherSourceInfo(
    id: 'open_meteo_ecmwf',
    kind: WeatherSourceKind.openMeteo,
    model: 'ecmwf_ifs025',
    nameFa: 'ECMWF (اروپایی)',
    nameEn: 'ECMWF (European)',
    descriptionFa:
        'مدل معتبر اروپایی؛ معمولاً برای پیش‌بینی چندروزه دقیق‌تر است',
    descriptionEn: 'The European ECMWF model; often the most accurate medium-range forecast',
    maxDays: 7,
  ),
  WeatherSourceInfo(
    id: 'open_meteo_icon',
    kind: WeatherSourceKind.openMeteo,
    model: 'icon_seamless',
    nameFa: 'ICON (آلمانی)',
    nameEn: 'ICON (German)',
    descriptionFa:
        'مدل آلمانی با جزئیات خوب؛ برای اروپا و بیشتر نقاط جهان مناسب است',
    descriptionEn:
        'The German ICON model; good detail for Europe and many other regions',
    maxDays: 7,
  ),
  WeatherSourceInfo(
    id: 'wttr_in',
    kind: WeatherSourceKind.wttr,
    nameFa: 'wttr.in',
    nameEn: 'wttr.in',
    descriptionFa: 'جزئیات بیشتر از وضعیت فعلی؛ اما پیش‌بینی آن فقط ۳ روزه است',
    descriptionEn: 'More detail for current conditions, but the forecast covers only 3 days',
    maxDays: 3,
  ),
];

WeatherSourceInfo weatherSourceById(String? id) {
  for (final source in weatherSources) {
    if (source.id == id) return source;
  }
  return weatherSources.first;
}
