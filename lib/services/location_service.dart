import 'package:kltheguide/l10n/l10n.dart';
import 'package:geolocator/geolocator.dart';

/// Why the user's location couldn't be obtained, with a friendly message.
class LocationFailure implements Exception {
  final String message;
  const LocationFailure(this.message);

  @override
  String toString() => message;
}

/// One-shot location lookup for "near me" search. Permission is requested
/// here — i.e. only when the user actually runs a "near me" search, never on
/// app launch.
class LocationService {
  static Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationFailure(CurrentLanguage.l10n.locationOff);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationFailure(CurrentLanguage.l10n.locationDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationFailure(CurrentLanguage.l10n.locationBlocked);
    }

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
    } catch (_) {
      // Weak GPS fix (e.g. indoors): a recent last-known position is still
      // plenty accurate for a 5 km radius.
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      throw LocationFailure(CurrentLanguage.l10n.locationFailed);
    }
  }
}
