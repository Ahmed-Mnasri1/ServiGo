import 'package:geolocator/geolocator.dart';

/// Gives the position of the phone once, when the user asks for it.
/// Replaced by a fake one in tests.
class LocationService {
  const LocationService();

  /// `(latitude, longitude)`, or `null` when the location is off, refused or
  /// not found in time. Never throws.
  Future<(double, double)?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return (p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }
}
