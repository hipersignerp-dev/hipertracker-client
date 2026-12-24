import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// The public privacy policy. Google Play needs it in Play Console and inside the app.
class PrivacyPolicy {
  static const String url = 'https://hipersignerp.com/hipertracker-privacy';

  static Future<void> open(BuildContext context) async {
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('Open $url in your browser.')));
    }
  }
}
