import 'dart:math' as math;

class MoonInfo {
  const MoonInfo({
    required this.phase,
    required this.illumination,
    required this.index,
    required this.en,
    required this.fa,
    required this.emoji,
  });

  final double phase;
  final double illumination;
  final int index;
  final String en;
  final String fa;
  final String emoji;

  String name(bool fa) => fa ? this.fa : en;
}

const List<String> _namesEn = [
  'New Moon',
  'Waxing Crescent',
  'First Quarter',
  'Waxing Gibbous',
  'Full Moon',
  'Waning Gibbous',
  'Last Quarter',
  'Waning Crescent',
];

const List<String> _namesFa = [
  'ماه نو',
  'هلال افزاینده',
  'تربیع اول',
  'کوژ افزاینده',
  'ماه کامل',
  'کوژ کاهنده',
  'تربیع آخر',
  'هلال کاهنده',
];

const List<String> _emojis = ['🌑', '🌒', '🌓', '🌔', '🌕', '🌖', '🌗', '🌘'];

MoonInfo moonInfo(DateTime date) {
  final reference = DateTime.utc(2000, 1, 6, 18, 14);
  final noonUtc = DateTime.utc(date.year, date.month, date.day, 12);
  final days = noonUtc.difference(reference).inSeconds / Duration.secondsPerDay;
  const synodic = 29.530588853;
  var phase = (days / synodic) % 1;
  if (phase < 0) phase += 1;
  final illumination = (1 - math.cos(2 * math.pi * phase)) / 2;
  final index = (phase * 8).round() % 8;
  return MoonInfo(
    phase: phase,
    illumination: illumination,
    index: index,
    en: _namesEn[index],
    fa: _namesFa[index],
    emoji: _emojis[index],
  );
}
