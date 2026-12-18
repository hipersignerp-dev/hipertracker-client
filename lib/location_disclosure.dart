import 'package:flutter/material.dart';

import 'geolocation_service.dart';
import 'main.dart' show navigatorKey;
import 'preferences.dart';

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
            'HiperTracker collects your phone\'s location, including when the app is closed or not in use, '
            'while you are checked in for work.\n\n'
            'It is sent to your employer\'s Hipersign ERP so your manager can see where field staff are, '
            'record your check in / check out place, plan and follow trips, and work out travel distance '
            'for petrol claims.\n\n'
            'Tracking stops when you check out. Location is not used for ads and is not shared with anyone '
            'outside your employer.\n\n'
            'On the next screen, choose "Allow all the time" so tracking keeps working while the phone is in your pocket.',
          ),
        ),
        actions: [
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

  /// Starts background tracking after the notice. Throws [StateError] when the worker declines.
  static Future<void> startTracking([BuildContext? context]) async {
    if (!await ensure(context)) throw StateError('Location notice declined');
    await GeolocationService.tracker.start();
  }
}
