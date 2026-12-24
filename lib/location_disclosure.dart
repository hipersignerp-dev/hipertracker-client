import 'package:flutter/material.dart';

import 'geolocation_service.dart';
import 'main.dart' show navigatorKey;
import 'preferences.dart';
import 'privacy_policy.dart';

/// Google Play requires a clear notice inside the app before Android asks for
/// "Allow all the time" location. Shown once; if the worker declines, nothing is asked.
class LocationDisclosure {
  static bool get accepted => Preferences.instance.getBool(Preferences.locationDisclosure) ?? false;

  /// Shows the notice the first time. Returns true when location may be requested.
  static Future<bool> ensure([BuildContext? context]) async {
    if (accepted) return true;
    final ctx = context ?? navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return false;
    final ok = await showDialog<bool>(
      context: ctx,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.location_on_outlined, size: 36),
        title: const Text('HiperTracker uses your location'),
        content: const SingleChildScrollView(
          child: Text(
            'HiperTracker collects your phone\'s location, even when the app is closed or not in use, and sends it '
            'to your employer\'s Hipersign ERP. It is used to show your manager where field staff are, record the '
            'place of check in and check out, plan and follow trips, work out travel distance for petrol claims, '
            'and send your place with an SOS.\n\n'
            'If you sign in with your ERP account, tracking normally runs from check in to check out. '
            'If this phone is set to "tracking only", your location is collected all the time until tracking is '
            'switched off. A notification shows whenever tracking is on.\n\n'
            'Location is not used for ads and is not sold.\n\n'
            'On the next screens, choose "Allow all the time" so tracking keeps working while the phone is in your pocket.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => PrivacyPolicy.open(context), child: const Text('Privacy policy')),
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Not now')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Continue')),
        ],
      ),
    );
    if (ok == true) {
      await Preferences.instance.setBool(Preferences.locationDisclosure, true);
      return true;
    }
    return false;
  }

  /// Starts background tracking after the notice. Throws [StateError] when the worker declines and
  /// [TrackingException] when notifications are off.
  static Future<void> startTracking([BuildContext? context]) async {
    if (!await ensure(context)) throw StateError('Location notice declined');
    await GeolocationService.start();
  }
}
