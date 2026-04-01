import '../services/location_service.dart';

class LocationRepository {
  final LocationService _locationService;

  LocationRepository({LocationService? locationService})
      : _locationService = locationService ?? LocationService();

  Future<String> getCurrentCity() => _locationService.getCurrentCity();
}
