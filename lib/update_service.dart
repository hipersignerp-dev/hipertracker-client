import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// HiperTracker is installed from Google Play, which keeps it up to date.
/// "Check for updates" only opens the app's Play Store page.
class UpdateService {
  static const String packageName = 'com.hipersign.hipertracker';
  static const int buildNumber = int.fromEnvironment('BUILD_NUMBER');

  static Future<void> check(BuildContext context, {bool force = false}) async {
    if (!force) return;
    final market = Uri.parse('market://details?id=$packageName');
    final web = Uri.parse('https://play.google.com/store/apps/details?id=$packageName');
    try {
      if (await launchUrl(market, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    try {
      await launchUrl(web, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Open Google Play and search for HiperTracker to update.')),
        );
      }
    }
  }
}
