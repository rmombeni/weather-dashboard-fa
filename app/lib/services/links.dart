import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/strings.dart';

Future<bool> openExternal(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.s.t('linkError'))));
  }
  return opened;
}

Future<bool> openEmail(BuildContext context, String address) =>
    openExternal(context, 'mailto:$address');

Future<bool> openMap(
  BuildContext context, {
  required double latitude,
  required double longitude,
}) => openExternal(
  context,
  'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
);
