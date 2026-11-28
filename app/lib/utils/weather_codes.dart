enum WeatherVisual {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  thunder,
  sleet,
}

class WeatherCodeInfo {
  const WeatherCodeInfo({
    required this.code,
    required this.en,
    required this.fa,
    required this.visual,
  });

  final int code;
  final String en;
  final String fa;
  final WeatherVisual visual;

  String description(bool fa) => fa ? this.fa : en;
}

const Map<int, WeatherCodeInfo> _codes = {
  0: WeatherCodeInfo(
    code: 0,
    en: 'Clear sky',
    fa: 'آسمان صاف',
    visual: WeatherVisual.clear,
  ),
  1: WeatherCodeInfo(
    code: 1,
    en: 'Mainly clear',
    fa: 'عمدتاً صاف',
    visual: WeatherVisual.clear,
  ),
  2: WeatherCodeInfo(
    code: 2,
    en: 'Partly cloudy',
    fa: 'نیمه‌ابری',
    visual: WeatherVisual.partlyCloudy,
  ),
  3: WeatherCodeInfo(
    code: 3,
    en: 'Overcast',
    fa: 'ابری',
    visual: WeatherVisual.cloudy,
  ),
  45: WeatherCodeInfo(code: 45, en: 'Fog', fa: 'مه', visual: WeatherVisual.fog),
  48: WeatherCodeInfo(
    code: 48,
    en: 'Depositing rime fog',
    fa: 'مه یخ‌زده',
    visual: WeatherVisual.fog,
  ),
  51: WeatherCodeInfo(
    code: 51,
    en: 'Light drizzle',
    fa: 'نم‌نم باران سبک',
    visual: WeatherVisual.drizzle,
  ),
  53: WeatherCodeInfo(
    code: 53,
    en: 'Moderate drizzle',
    fa: 'نم‌نم باران متوسط',
    visual: WeatherVisual.drizzle,
  ),
  55: WeatherCodeInfo(
    code: 55,
    en: 'Dense drizzle',
    fa: 'نم‌نم باران شدید',
    visual: WeatherVisual.drizzle,
  ),
  56: WeatherCodeInfo(
    code: 56,
    en: 'Light freezing drizzle',
    fa: 'نم‌نم باران یخ‌زده سبک',
    visual: WeatherVisual.sleet,
  ),
  57: WeatherCodeInfo(
    code: 57,
    en: 'Dense freezing drizzle',
    fa: 'نم‌نم باران یخ‌زده شدید',
    visual: WeatherVisual.sleet,
  ),
  61: WeatherCodeInfo(
    code: 61,
    en: 'Slight rain',
    fa: 'باران سبک',
    visual: WeatherVisual.rain,
  ),
  63: WeatherCodeInfo(
    code: 63,
    en: 'Moderate rain',
    fa: 'باران متوسط',
    visual: WeatherVisual.rain,
  ),
  65: WeatherCodeInfo(
    code: 65,
    en: 'Heavy rain',
    fa: 'باران شدید',
    visual: WeatherVisual.rain,
  ),
  66: WeatherCodeInfo(
    code: 66,
    en: 'Light freezing rain',
    fa: 'باران یخ‌زده سبک',
    visual: WeatherVisual.sleet,
  ),
  67: WeatherCodeInfo(
    code: 67,
    en: 'Heavy freezing rain',
    fa: 'باران یخ‌زده شدید',
    visual: WeatherVisual.sleet,
  ),
  71: WeatherCodeInfo(
    code: 71,
    en: 'Slight snowfall',
    fa: 'بارش برف سبک',
    visual: WeatherVisual.snow,
  ),
  73: WeatherCodeInfo(
    code: 73,
    en: 'Moderate snowfall',
    fa: 'بارش برف متوسط',
    visual: WeatherVisual.snow,
  ),
  75: WeatherCodeInfo(
    code: 75,
    en: 'Heavy snowfall',
    fa: 'بارش برف شدید',
    visual: WeatherVisual.snow,
  ),
  77: WeatherCodeInfo(
    code: 77,
    en: 'Snow grains',
    fa: 'دانه‌های برف',
    visual: WeatherVisual.snow,
  ),
  80: WeatherCodeInfo(
    code: 80,
    en: 'Slight rain showers',
    fa: 'رگبار سبک',
    visual: WeatherVisual.rain,
  ),
  81: WeatherCodeInfo(
    code: 81,
    en: 'Moderate rain showers',
    fa: 'رگبار متوسط',
    visual: WeatherVisual.rain,
  ),
  82: WeatherCodeInfo(
    code: 82,
    en: 'Violent rain showers',
    fa: 'رگبار شدید',
    visual: WeatherVisual.rain,
  ),
  85: WeatherCodeInfo(
    code: 85,
    en: 'Slight snow showers',
    fa: 'رگبار برف سبک',
    visual: WeatherVisual.snow,
  ),
  86: WeatherCodeInfo(
    code: 86,
    en: 'Heavy snow showers',
    fa: 'رگبار برف شدید',
    visual: WeatherVisual.snow,
  ),
  95: WeatherCodeInfo(
    code: 95,
    en: 'Thunderstorm',
    fa: 'رعدوبرق',
    visual: WeatherVisual.thunder,
  ),
  96: WeatherCodeInfo(
    code: 96,
    en: 'Thunderstorm with slight hail',
    fa: 'رعدوبرق با تگرگ سبک',
    visual: WeatherVisual.thunder,
  ),
  99: WeatherCodeInfo(
    code: 99,
    en: 'Thunderstorm with heavy hail',
    fa: 'رعدوبرق با تگرگ شدید',
    visual: WeatherVisual.thunder,
  ),
};

const WeatherCodeInfo _unknown = WeatherCodeInfo(
  code: -1,
  en: 'Unknown',
  fa: 'نامشخص',
  visual: WeatherVisual.cloudy,
);

WeatherCodeInfo weatherInfo(int? code) => _codes[code] ?? _unknown;

String weatherDescription(int? code, bool fa) =>
    weatherInfo(code).description(fa);

String weatherEmoji(int? code, {bool isDay = true}) {
  switch (weatherInfo(code).visual) {
    case WeatherVisual.clear:
      return isDay ? '☀️' : '🌙';
    case WeatherVisual.partlyCloudy:
      return isDay ? '🌤️' : '☁️';
    case WeatherVisual.cloudy:
      return '☁️';
    case WeatherVisual.fog:
      return '🌫️';
    case WeatherVisual.drizzle:
      return '🌦️';
    case WeatherVisual.rain:
      return '🌧️';
    case WeatherVisual.snow:
      return '❄️';
    case WeatherVisual.thunder:
      return '⛈️';
    case WeatherVisual.sleet:
      return '🌨️';
  }
}
