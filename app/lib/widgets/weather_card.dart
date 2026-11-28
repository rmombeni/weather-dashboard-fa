import 'package:flutter/material.dart';

import '../models/weather_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.data});

  final WeatherData data;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = widget.data;
    final today = data.forecast.isNotEmpty ? data.forecast.first : null;
    final regionLine = [
      data.region,
      data.country,
    ].whereType<String>().join('، ');

    final stats = <_Stat>[
      _Stat('🌡️', '${fa(data.feelsLikeC)}°', 'احساس می‌شود'),
      _Stat('💧', '${fa(data.humidity)}٪', 'رطوبت'),
      _Stat(
        '🧭',
        '${fa(data.windKmph)} km/h',
        'باد از ${windFa(data.windDir)}',
      ),
      _Stat('📊', fa(data.pressure), 'فشار (hPa)'),
      _Stat('👁️', '${fa(data.visibility)} km', 'میدان دید'),
      _Stat('🔆', uvLevelFa(data.uvIndex), 'شاخص UV'),
      _Stat('☁️', '${fa(data.cloudCover)}٪', 'ابرناکی'),
      _Stat('🌧️', '${fa(data.precipMm)} mm', 'بارش'),
      _Stat('🌇', timeAmPmToFa(today?.sunset), 'غروب آفتاب'),
    ];

    final extra = <ExtraEntry>[
      ExtraEntry('دما (فارنهایت)', '${fa(data.tempF)}°F'),
      ExtraEntry('احساس‌شده (فارنهایت)', '${fa(data.feelsLikeF)}°F'),
      ExtraEntry('سرعت باد (مایل/ساعت)', '${fa(data.windMiles)} mph'),
      ExtraEntry('جهت باد (درجه)', '${fa(data.windDirDeg)}°'),
      ExtraEntry('فشار (اینچ جیوه)', '${fa(data.pressureInches)} inHg'),
      ExtraEntry('میدان دید (مایل)', '${fa(data.visibilityMiles)} mi'),
      ExtraEntry('بارش (اینچ)', '${fa(data.precipInches)} in'),
      ExtraEntry('آخرین به‌روزرسانی', data.observationTime ?? '—'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.city,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: palette.ink,
                      ),
                    ),
                    if (regionLine.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        regionLine,
                        style: TextStyle(fontSize: 12.5, color: palette.ink3),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                iconFor(data.weatherCode),
                style: const TextStyle(fontSize: 42, height: 1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                fa(data.tempC),
                style: TextStyle(
                  fontSize: 58,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: palette.ink,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '°C',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: palette.ink3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            data.description,
            style: TextStyle(fontSize: 14, color: palette.ink2),
          ),
          if (today != null) ...[
            const SizedBox(height: 2),
            Text(
              'بیشینه ${fa(today.maxTempC)}° · کمینه ${fa(today.minTempC)}°',
              style: TextStyle(fontSize: 12.5, color: palette.ink3),
            ),
          ],
          const SizedBox(height: 16),
          Divider(height: 1, color: palette.line),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.86,
            children: [for (final stat in stats) _StatItem(stat: stat)],
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: palette.line),
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Text(
                      _open ? '−' : '+',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'جزئیات بیشتر و واحدهای امپریال',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
                        ),
                      ),
                    ),
                    Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      size: 20,
                      color: palette.accent,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open) ...[const SizedBox(height: 4), ExtraGrid(entries: extra)],
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat(this.icon, this.value, this.label);

  final String icon;
  final String value;
  final String label;
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(stat.icon, style: const TextStyle(fontSize: 17)),
          const SizedBox(height: 4),
          Text(
            stat.value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stat.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, height: 1.3, color: palette.ink3),
          ),
        ],
      ),
    );
  }
}
