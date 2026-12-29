import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Whether the app can read the phone's location now.
enum LocationAccess {
  granted,

  /// Not granted: never asked, or refused but can be asked again.
  denied,

  /// Refused for good: only the app's settings page can change it.
  deniedForever,

  /// Allowed, but the phone's location is switched off.
  serviceOff,
}

/// One position reading.
class LocationFix {
  const LocationFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.isMock,
  });

  final double lat;
  final double lng;
  final double accuracyM;

  /// From a mock location app.
  final bool isMock;

  /// For display only: the server measures the distance that counts.
  double distanceTo(double lat, double lng) =>
      Geolocator.distanceBetween(this.lat, this.lng, lat, lng);
}

/// The phone's location, read once per call and only while the app is in
/// use (never in the background). No method throws, and none asks for
/// permission except [access] with `request: true`.
class DeviceLocationService {
  Future<LocationAccess> access({bool request = false}) async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && request) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
        case LocationPermission.unableToDetermine:
          return LocationAccess.denied;
        case LocationPermission.deniedForever:
          return LocationAccess.deniedForever;
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          return await Geolocator.isLocationServiceEnabled()
              ? LocationAccess.granted
              : LocationAccess.serviceOff;
      }
    } catch (e) {
      debugPrint('DeviceLocationService: access: ${e.runtimeType}');
      return LocationAccess.denied;
    }
  }

  /// A new reading, or null when there is none within 15 seconds. Never an
  /// old position: it would say where the member was, not where they are.
  /// Also null when [stop] is called first.
  Future<LocationFix?> current() async {
    VoidCallback? expire;
    try {
      // Geolocator has no "cancel", but on reaching its time limit it stops
      // the phone's location request. The zone catches the timer of that
      // limit, so [stop] can end it early.
      final p = await runZoned(
        () => Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 15),
        ),
        zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, duration, callback) {
            final timer = parent.createTimer(zone, duration, callback);
            _expire = expire = () {
              if (!timer.isActive) return;
              timer.cancel();
              callback();
            };
            return timer;
          },
        ),
      );
      return LocationFix(
        lat: p.latitude,
        lng: p.longitude,
        accuracyM: p.accuracy,
        isMock: p.isMocked,
      );
    } catch (e) {
      debugPrint('DeviceLocationService: current: ${e.runtimeType}');
      return null;
    } finally {
      if (identical(_expire, expire)) _expire = null;
    }
  }

  VoidCallback? _expire;

  /// Stops a [current] that is still waiting, and the phone's location
  /// request with it.
  void stop() => _expire?.call();

  /// Whether the user only allowed an approximate location, which is never
  /// accurate enough to check in.
  Future<bool> isApproximateOnly() async {
    try {
      return await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced;
    } catch (_) {
      return false;
    }
  }

  Future<void> openAppSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (_) {}
  }

  Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
  }
}
