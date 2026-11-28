import 'package:flutter/material.dart';

import '../models/weather_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

class SunMoonCard extends StatelessWidget {
  const SunMoonCard({super.key, required this.day});

  final DayForecast? day;

  @override
  Widget build(BuildContext context) {
    final data = day;
    if (data == null) return const SizedBox.shrink();

    final palette = context.palette;
    final snow = (data.totalSnowCm != null && data.totalSnowCm! > 0)
        ? ' · ❄️ ${fa(data.totalSnowCm)} سانتی‌متر برف'
        : '';

    final items = <_SmItemData>[
      _SmItemData('🌅', timeAmPmToFa(data.sunrise), 'طلوع آفتاب'),
      _SmItemData('🌇', timeAmPmToFa(data.sunset), 'غروب آفتاب'),
      _SmItemData('🌙', timeAmPmToFa(data.moonrise), 'طلوع ماه'),
      _SmItemData('🌑', timeAmPmToFa(data.moonset), 'غروب ماه'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle(emoji: '🌗', title: 'خورشید و ماه'),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _SmItem(data: items[i])),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: palette.line),
          const SizedBox(height: 10),
          Text(
            '${moonFa(data.moonPhase)} · روشنایی ${fa(data.moonIllumination)}٪\n'
            '☀️ ${fa(data.sunHour)} ساعت آفتابی امروز$snow',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.8, color: palette.ink3),
          ),
        ],
      ),
    );
  }
}

class _SmItemData {
  const _SmItemData(this.icon, this.value, this.label);

  final String icon;
  final String value;
  final String label;
}

class _SmItem extends StatelessWidget {
  const _SmItem({required this.data});

  final _SmItemData data;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(data.icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(
            data.value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: palette.ink3),
          ),
        ],
      ),
    );
  }
}
