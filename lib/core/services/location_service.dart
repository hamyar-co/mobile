import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationService {
  static const double urmiaLatitude = 37.2808;
  static const double urmiaLongitude = 45.0758;
  static const double urmiaZoomRadius = 0.15; // ~15km radius

  Future<bool> requestLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final result = await Geolocator.requestPermission();
      return result != LocationPermission.denied &&
          result != LocationPermission.deniedForever;
    }
    return permission != LocationPermission.deniedForever;
  }

  Future<LatLng?> getCurrentLocation() async {
    try {
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
          timeLimit: Duration(seconds: 5),
        ),
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  bool isWithinUrmia(LatLng location) {
    final urmiaCenter = LatLng(urmiaLatitude, urmiaLongitude);
    final distance = Distance().distance(urmiaCenter, location);
    return distance <= 20000; // ~20km from city center (distance in meters)
  }

  LatLng getUrmiaCenter() => LatLng(urmiaLatitude, urmiaLongitude);
}
