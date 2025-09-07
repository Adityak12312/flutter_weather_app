import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../models/location_model.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  // Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Check location permission status
  Future<LocationPermission> checkLocationPermission() async {
    return await Geolocator.checkPermission();
  }

  // Request location permission
  Future<LocationPermission> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  // Check if we have location permission
  Future<bool> hasLocationPermission() async {
    final permission = await checkLocationPermission();
    return permission == LocationPermission.always || 
           permission == LocationPermission.whileInUse;
  }

  // Get current position
  Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      if (!await isLocationServiceEnabled()) {
        throw Exception('Location services are disabled.');
      }

      // Check and request permission
      LocationPermission permission = await checkLocationPermission();

      if (permission == LocationPermission.denied) {
        permission = await requestLocationPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied, we cannot request permissions.');
      }

      // Get current position
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  // Get location from coordinates using reverse geocoding
  Future<LocationModel?> getLocationFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;

        return LocationModel(
          name: placemark.locality ?? placemark.subAdministrativeArea ?? 'Unknown',
          country: placemark.isoCountryCode ?? placemark.country ?? 'Unknown',
          state: placemark.administrativeArea,
          latitude: latitude,
          longitude: longitude,
        );
      }
    } catch (e) {
      print('Error in reverse geocoding: $e');
    }

    return null;
  }

  // Get coordinates from location name
  Future<List<LocationModel>> getLocationFromName(String locationName) async {
    try {
      List<Location> locations = await locationFromAddress(locationName);

      return locations.map((location) => LocationModel(
        name: locationName,
        country: 'Unknown',
        latitude: location.latitude,
        longitude: location.longitude,
      )).toList();
    } catch (e) {
      print('Error in geocoding: $e');
      return [];
    }
  }

  // Calculate distance between two locations (in kilometers)
  double calculateDistance(double startLatitude, double startLongitude,
                          double endLatitude, double endLongitude) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude, 
      endLatitude,
      endLongitude,
    ) / 1000; // Convert to kilometers
  }

  // Check if user is within a certain distance of a location
  bool isWithinDistance(double userLat, double userLon,
                       double targetLat, double targetLon,
                       double maxDistanceKm) {
    final distance = calculateDistance(userLat, userLon, targetLat, targetLon);
    return distance <= maxDistanceKm;
  }

  // Get current location as LocationModel
  Future<LocationModel?> getCurrentLocationModel() async {
    try {
      final position = await getCurrentPosition();
      if (position == null) return null;

      final locationModel = await getLocationFromCoordinates(
        position.latitude, 
        position.longitude,
      );

      return locationModel;
    } catch (e) {
      print('Error getting current location model: $e');
      return null;
    }
  }

  // Open location settings
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      print('Error opening location settings: $e');
      return false;
    }
  }

  // Open app settings
  Future<bool> openAppSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      print('Error opening app settings: $e');
      return false;
    }
  }

  // Get location permission status as string
  String getPermissionStatusString(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
        return 'Always allowed';
      case LocationPermission.whileInUse:
        return 'While in use';
      case LocationPermission.denied:
        return 'Denied';
      case LocationPermission.deniedForever:
        return 'Permanently denied';
      case LocationPermission.unableToDetermine:
        return 'Unable to determine';
    }
  }

  // Stream of position changes
  Stream<Position> getPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 100, // Update every 100 meters
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  // Get last known position
  Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      print('Error getting last known position: $e');
      return null;
    }
  }
}