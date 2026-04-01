import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

class LocationService {
  /// Fetches the current location and returns the city name (locality).
  /// 
  /// Returns "Unknown" if permission is denied or location is unavailable.
  Future<String> getCurrentCity() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled.');
        return 'Services Disabled';
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          return 'Permission Denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied.');
        return 'Permission Denied';
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );

      // Reverse geocode to get city name
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        // The city is usually in the 'locality' field
        String? city = placemarks[0].locality;
        if (city != null && city.isNotEmpty) {
          debugPrint('LocationService: Detected city: $city');
          return city;
        }
      }
      
      return 'Unknown City';
    } catch (e) {
      debugPrint('Error getting location: $e');
      return 'Error';
    }
  }
}
