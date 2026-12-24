import 'package:traccar_client_sdk/traccar_client_sdk.dart';

import 'erp_service.dart';
import 'location_disclosure.dart';
import 'location_guard_service.dart';
import 'preferences.dart';

/// Tracking could not start; [message] can be shown to the worker.
class TrackingException implements Exception {
  final String message;
  const TrackingException(this.message);

  @override
  String toString() => message;
}

class GeolocationService {
  static final tracker = TraccarClientSdk();

  /// Starts background tracking. Google Play only allows staff tracking while a notification shows it,
  /// and the tracker itself keeps running without one, so it is stopped again if notifications are off.
  static Future<void> start() async {
    await tracker.start();
    if (!await LocationGuardService.notificationsAllowed()) {
      // let Android finish starting the tracking service before it is stopped again
      await Future<void>.delayed(const Duration(seconds: 1));
      await tracker.stop();
      await syncGuard();
      throw const TrackingException('Allow notifications for HiperTracker, so you can always see when tracking is on.');
    }
    await syncGuard();
  }

  static Future<void> stop() async {
    await tracker.stop();
    await syncGuard();
  }

  /// The GPS-off watcher runs only while the worker is checked in, or (without check in) while tracking is on.
  static Future<void> syncGuard() async {
    final p = Preferences.instance;
    final byDuty = ErpService.isConnected && ErpService.dutyMode;
    final active = LocationDisclosure.accepted && (byDuty ? ErpService.onDuty : await tracker.isTracking());
    await LocationGuardService.setDuty(
      dutyMode: byDuty,
      onDuty: active,
      alarmInterval: p.getInt(Preferences.alarmInterval) ?? 30,
      escalateAfter: p.getInt(Preferences.escalateAfter) ?? 1,
    );
  }
}
