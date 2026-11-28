import 'package:flutter/material.dart';

import '../models/weather_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import 'common.dart';

class ForecastCard extends StatefulWidget {
  const ForecastCard({
    super.key,
    required this.data,
    required this.activeDay,
    required this.onDayChanged,
  });

  final WeatherData data;
  final int activeDay;
  final ValueChanged<int> onDayChanged;

  @override
  State<ForecastCard> createState() => _ForecastCardState();
}

class _ForecastCardState extends State<ForecastCard> {
  int _activeHour = 0;

  int _clampIndex(int value, int length) {
    if (length <= 0) return 0;
    if (value < 0) return 0;
    if (value >= length) return length - 1;
    return value;
  }

  @override
  void didUpdateWidget(covariant ForecastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeDay != widget.activeDay ||
        oldWidget.data != widget.data) {
      _activeHour = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final days = widget.data.forecast;
    if (days.isEmpty) return const SizedBox.shrink();

    final dayIndex = _clampIndex(widget.activeDay, days.length);
    final day = days[dayIndex];
    final hourly = day.hourly;
    final hourIndex = _clampIndex(_activeHour, hourly.length);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            emoji: '📅',
            title: 'پیش‌بینی ${fa(days.length)} روز آینده',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < days.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _DayTab(
                    label: _dayLabel(days[i], i),
                    range: '${fa(days[i].maxTempC)}°/${fa(days[i].minTempC)}°',
                    selected: i == dayIndex,
                    onTap: () {
                      setState(() => _activeHour = 0);
                      widget.onDayChanged(i);
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (hourly.isEmpty)
            Text(
              'اطلاعات ساعتی موجود نیست.',
              style: TextStyle(fontSize: 12.5, color: palette.ink3),
            )
          else
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: hourly.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final hour = hourly[index];
                  return _HourCard(
                    hour: hour,
                    selected: index == hourIndex,
                    onTap: () => setState(() => _activeHour = index),
                  );
                },
              ),
            ),
          if (hourly.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(height: 1, color: palette.line),
            const SizedBox(height: 12),
            _HourDetail(hour: hourly[hourIndex]),
          ],
        ],
      ),
    );
  }

  String _dayLabel(DayForecast day, int index) {
    if (index == 0) return 'امروز';
    if (index == 1) return 'فردا';
    return weekdayFa(day.date);
  }
}

class _DayTab extends StatelessWidget {
  const _DayTab({
    required this.label,
    required this.range,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String range;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.accent : palette.surface2,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? palette.accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? palette.accentInk : palette.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                range,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: selected
                      ? palette.accentInk.withAlpha(210)
                      : palette.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HourCard extends StatelessWidget {
  const _HourCard({
    required this.hour,
    required this.selected,
    required this.onTap,
  });

  final HourlyForecast hour;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.hourlyActiveBg : palette.surface2,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 74,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? palette.accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                hourLabelFa(hour.time),
                style: TextStyle(fontSize: 10.5, color: palette.ink3),
              ),
              const SizedBox(height: 4),
              Text(
                iconFor(hour.weatherCode),
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                '${fa(hour.tempC)}°',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${fa(hour.chanceOfRain)}٪ بارش',
                style: TextStyle(fontSize: 9.5, color: palette.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HourDetail extends StatelessWidget {
  const _HourDetail({required this.hour});

  final HourlyForecast hour;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final entries = <ExtraEntry>[
      ExtraEntry('🌡️ احساس می‌شود', '${fa(hour.feelsLikeC)}°C'),
      ExtraEntry('💧 رطوبت', '${fa(hour.humidity)}٪'),
      ExtraEntry(
        '🧭 باد',
        '${fa(hour.windKmph)} km/h از ${windFa(hour.windDir)}',
      ),
      ExtraEntry('🌬️ تندباد', '${fa(hour.windGustKmph)} km/h'),
      ExtraEntry('💦 نقطه شبنم', '${fa(hour.dewPointC)}°C'),
      ExtraEntry('🥶 سرمای باد', '${fa(hour.windChillC)}°C'),
      ExtraEntry('🥵 شاخص گرما', '${fa(hour.heatIndexC)}°C'),
      ExtraEntry('📊 فشار', '${fa(hour.pressure)} hPa'),
      ExtraEntry('👁️ میدان دید', '${fa(hour.visibility)} km'),
      ExtraEntry('☁️ ابرناکی', '${fa(hour.cloudCover)}٪'),
      ExtraEntry('🔆 شاخص UV', uvLevelFa(hour.uvIndex)),
      ExtraEntry('☀️ تابش خورشیدی', '${fa(hour.solarRadiation)} W/m²'),
      ExtraEntry('🌧️ احتمال باران', '${fa(hour.chanceOfRain)}٪'),
      ExtraEntry('❄️ احتمال برف', '${fa(hour.chanceOfSnow)}٪'),
      ExtraEntry('⛈️ احتمال رعدوبرق', '${fa(hour.chanceOfThunder)}٪'),
      ExtraEntry('🌫️ احتمال مه', '${fa(hour.chanceOfFog)}٪'),
      ExtraEntry('🧊 احتمال یخبندان', '${fa(hour.chanceOfFrost)}٪'),
      ExtraEntry('☁️ احتمال ابری کامل', '${fa(hour.chanceOfOvercast)}٪'),
      ExtraEntry('☀️ احتمال آفتابی بودن', '${fa(hour.chanceOfSunshine)}٪'),
      ExtraEntry('🌬️ احتمال بادی بودن', '${fa(hour.chanceOfWindy)}٪'),
      ExtraEntry('🏜️ احتمال خشک ماندن', '${fa(hour.chanceOfRemdry)}٪'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'جزئیات ساعت ${hourLabelFa(hour.time)}'
          '${hour.description.isEmpty ? '' : ' · ${hour.description}'}',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: palette.ink3,
          ),
        ),
        const SizedBox(height: 12),
        ExtraGrid(entries: entries),
      ],
    );
  }
}
