import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/weather_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

class LocationCard extends StatelessWidget {
  const LocationCard({super.key, required this.data});

  final WeatherData data;

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // Ignore launch failures.
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final coords = data.hasCoords
        ? '${fa(data.latitude)}، ${fa(data.longitude)}'
        : '—';
    final addressSuffix = data.hasCoords
        ? ' [${fa(data.latitude)}، ${fa(data.longitude)}]'
        : '';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle(emoji: '📍', title: 'موقعیت'),
          if (data.fullAddress != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.detailItemBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${data.fullAddress}$addressSuffix',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.7,
                  color: palette.ink2,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.0,
            children: [
              _LocItem(value: data.region ?? '—', label: 'استان / منطقه'),
              _LocItem(value: data.country ?? '—', label: 'کشور'),
              _LocItem(
                value: (data.population != null && data.population! > 0)
                    ? '${fa(data.population)} نفر'
                    : '—',
                label: 'جمعیت',
              ),
              _LocItem(value: coords, label: 'مختصات جغرافیایی'),
            ],
          ),
          if (data.hasCoords) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => _open(
                  'https://www.google.com/maps?q=${data.latitude},${data.longitude}',
                ),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text(
                  'نمایش روی نقشه',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: palette.link,
                  minimumSize: const Size(0, 44),
                ),
              ),
            ),
          ],
          Center(
            child: TextButton.icon(
              onPressed: () => _open(data.weatherUrl),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text(
                'مشاهده در wttr.in',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: palette.link,
                minimumSize: const Size(0, 44),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocItem extends StatelessWidget {
  const _LocItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: palette.detailItemBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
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
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, color: palette.ink3),
          ),
        ],
      ),
    );
  }
}
