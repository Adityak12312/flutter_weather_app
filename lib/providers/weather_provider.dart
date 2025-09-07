import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../models/air_quality_model.dart';
import '../models/location_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../utils/app_constants.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  // Current state
  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  AirQualityModel? _airQuality;
  LocationModel? _currentLocation;
  String _errorMessage = '';
  bool _isDemoMode = false;

  // Favorites and recent searches
  List<LocationModel> _favoriteLocations = [];
  List<LocationModel> _recentSearches = [];

  // Settings
  bool _isCelsius = true;
  bool _isMetric = true;

  // Getters
  WeatherStatus get status => _status;
  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  AirQualityModel? get airQuality => _airQuality;
  LocationModel? get currentLocation => _currentLocation;
  String get errorMessage => _errorMessage;
  bool get isDemoMode => _isDemoMode;

  List<LocationModel> get favoriteLocations => _favoriteLocations;
  List<LocationModel> get recentSearches => _recentSearches;

  bool get isCelsius => _isCelsius;
  bool get isMetric => _isMetric;

  // Computed properties
  bool get hasData => _currentWeather != null;
  bool get hasError => _status == WeatherStatus.error;
  bool get isLoading => _status == WeatherStatus.loading;

  List<ForecastModel> get hourlyForecast {
    final now = DateTime.now();
    return _forecast.where((f) => 
      f.dateTime.isAfter(now) && 
      f.dateTime.isBefore(now.add(const Duration(hours: 24)))
    ).take(AppConstants.hourlyForecastLimit).toList();
  }

  List<ForecastModel> get dailyForecast {
    Map<String, ForecastModel> dailyMap = {};

    for (var forecast in _forecast) {
      String dayKey = '${forecast.dateTime.year}-${forecast.dateTime.month}-${forecast.dateTime.day}';

      if (!dailyMap.containsKey(dayKey)) {
        dailyMap[dayKey] = forecast;
      } else {
        // Keep the forecast with higher max temperature
        if (forecast.tempMax > dailyMap[dayKey]!.tempMax) {
          dailyMap[dayKey] = forecast;
        }
      }
    }

    return dailyMap.values.take(AppConstants.dailyForecastLimit).toList();
  }

  // Initialize provider
  Future<void> initialize() async {
    _weatherService.initialize();
    await _loadSettings();
    await _loadFavorites();
    await _loadRecentSearches();

    // Check if we have an API key
    if (!_weatherService.hasApiKey) {
      _enableDemoMode();
    } else {
      // Try to load last location or current location
      await _loadLastLocationWeather();
    }
  }

  // Enable demo mode
  void _enableDemoMode() {
    _isDemoMode = true;
    _currentWeather = _weatherService.createDemoWeather();
    _forecast = _weatherService.createDemoForecast();
    _airQuality = _weatherService.createDemoAirQuality();
    _currentLocation = LocationModel(
      name: _currentWeather!.cityName,
      country: _currentWeather!.country,
      latitude: _currentWeather!.latitude,
      longitude: _currentWeather!.longitude,
    );
    _status = WeatherStatus.loaded;
    notifyListeners();
  }

  // Set API key and disable demo mode
  Future<void> setApiKey(String apiKey) async {
    try {
      _setLoading();

      final isValid = await _weatherService.validateApiKey(apiKey);
      if (!isValid) {
        throw Exception('Invalid API key');
      }

      await _weatherService.setApiKey(apiKey);
      _isDemoMode = false;

      // Reload weather data with real API
      await getCurrentLocationWeather();

    } catch (e) {
      _setError('Failed to set API key: ${e.toString()}');
    }
  }

  // Get weather for current location
  Future<void> getCurrentLocationWeather() async {
    try {
      _setLoading();

      if (!await _locationService.hasLocationPermission()) {
        final permission = await _locationService.requestLocationPermission();
        if (permission.name == 'denied' || permission.name == 'deniedForever') {
          throw Exception('Location permission denied');
        }
      }

      final locationModel = await _locationService.getCurrentLocationModel();
      if (locationModel == null) {
        throw Exception('Could not get current location');
      }

      await _getWeatherForLocation(locationModel);

    } catch (e) {
      _setError('Failed to get current location weather: ${e.toString()}');
    }
  }

  // Get weather for specific location
  Future<void> getWeatherForLocation(LocationModel location) async {
    try {
      _setLoading();
      await _getWeatherForLocation(location);
      _addToRecentSearches(location);
    } catch (e) {
      _setError('Failed to get weather for location: ${e.toString()}');
    }
  }

  // Search locations
  Future<List<LocationModel>> searchLocations(String query) async {
    try {
      if (_isDemoMode) {
        // Return demo locations
        return AppConstants.demoLocations
            .where((location) => 
                location['name'].toString().toLowerCase().contains(query.toLowerCase()))
            .map((location) => LocationModel(
                name: location['name'],
                country: location['country'],
                latitude: location['lat'],
                longitude: location['lon'],
            )).toList();
      }

      return await _weatherService.searchLocations(query);
    } catch (e) {
      print('Error searching locations: $e');
      return [];
    }
  }

  // Private method to get weather for location
  Future<void> _getWeatherForLocation(LocationModel location) async {
    if (_isDemoMode) {
      _currentWeather = _weatherService.createDemoWeather();
      _forecast = _weatherService.createDemoForecast();
      _airQuality = _weatherService.createDemoAirQuality();
    } else {
      // Get real weather data
      final weatherFuture = _weatherService.getCurrentWeatherByCoords(
        location.latitude, 
        location.longitude,
      );

      final forecastFuture = _weatherService.getForecastByCoords(
        location.latitude, 
        location.longitude,
      );

      final airQualityFuture = _weatherService.getAirQuality(
        location.latitude, 
        location.longitude,
      );

      final results = await Future.wait([
        weatherFuture,
        forecastFuture,
        airQualityFuture.catchError((e) => null), // Air quality is optional
      ]);

      _currentWeather = results[0] as WeatherModel;
      _forecast = results[1] as List<ForecastModel>;
      _airQuality = results[2] as AirQualityModel?;
    }

    _currentLocation = location;
    await _saveLastLocation(location);
    _status = WeatherStatus.loaded;
    notifyListeners();
  }

  // Refresh current weather
  Future<void> refreshWeather() async {
    if (_currentLocation != null) {
      await getWeatherForLocation(_currentLocation!);
    }
  }

  // Toggle temperature unit
  void toggleTemperatureUnit() {
    _isCelsius = !_isCelsius;
    _saveSettings();
    notifyListeners();
  }

  // Toggle measurement system
  void toggleMeasurementSystem() {
    _isMetric = !_isMetric;
    _isCelsius = _isMetric;
    _saveSettings();
    notifyListeners();
  }

  // Add location to favorites
  Future<void> addToFavorites(LocationModel location) async {
    if (!_favoriteLocations.any((fav) => 
        fav.name == location.name && fav.country == location.country)) {
      _favoriteLocations.insert(0, location.copyWith(isFavorite: true));

      // Limit to max favorites
      if (_favoriteLocations.length > AppConstants.maxFavoriteLocations) {
        _favoriteLocations.removeLast();
      }

      await _saveFavorites();
      notifyListeners();
    }
  }

  // Remove location from favorites
  Future<void> removeFromFavorites(LocationModel location) async {
    _favoriteLocations.removeWhere((fav) => 
        fav.name == location.name && fav.country == location.country);
    await _saveFavorites();
    notifyListeners();
  }

  // Check if location is favorite
  bool isFavorite(LocationModel location) {
    return _favoriteLocations.any((fav) => 
        fav.name == location.name && fav.country == location.country);
  }

  // Add to recent searches
  void _addToRecentSearches(LocationModel location) {
    _recentSearches.removeWhere((recent) => 
        recent.name == location.name && recent.country == location.country);

    _recentSearches.insert(0, location);

    // Limit to max recent searches
    if (_recentSearches.length > AppConstants.maxRecentSearches) {
      _recentSearches.removeLast();
    }

    _saveRecentSearches();
  }

  // Format temperature
  String formatTemperature(double temperature) {
    return _weatherService.formatTemperature(temperature, _isCelsius);
  }

  // Format wind speed
  String formatWindSpeed(double windSpeed) {
    return _weatherService.formatWindSpeed(windSpeed, _isMetric);
  }

  // Format pressure
  String formatPressure(double pressure) {
    return _weatherService.formatPressure(pressure, _isMetric);
  }

  // Format visibility
  String formatVisibility(int visibility) {
    return _weatherService.formatVisibility(visibility, _isMetric);
  }

  // Get weather icon
  String getWeatherIcon(String iconCode) {
    return _weatherService.getWeatherIcon(iconCode);
  }

  // Get wind direction
  String getWindDirection(int degrees) {
    return _weatherService.getWindDirection(degrees);
  }

  // Private helper methods
  void _setLoading() {
    _status = WeatherStatus.loading;
    _errorMessage = '';
    notifyListeners();
  }

  void _setError(String message) {
    _status = WeatherStatus.error;
    _errorMessage = message;
    notifyListeners();
  }

  // Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isCelsius = prefs.getBool('is_celsius') ?? true;
    _isMetric = prefs.getBool('is_metric') ?? true;
  }

  // Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_celsius', _isCelsius);
    await prefs.setBool('is_metric', _isMetric);
  }

  // Load favorites from SharedPreferences
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(AppConstants.favoritesStorageKey) ?? [];
    _favoriteLocations = favoritesJson.map((json) => 
        LocationModel.fromJson(Map<String, dynamic>.from(
            Uri.splitQueryString(json)))).toList();
  }

  // Save favorites to SharedPreferences
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = _favoriteLocations.map((location) => 
        Uri(queryParameters: location.toJson().map((k, v) => 
            MapEntry(k, v.toString()))).query).toList();
    await prefs.setStringList(AppConstants.favoritesStorageKey, favoritesJson);
  }

  // Load recent searches from SharedPreferences
  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final recentJson = prefs.getStringList(AppConstants.recentSearchesStorageKey) ?? [];
    _recentSearches = recentJson.map((json) => 
        LocationModel.fromJson(Map<String, dynamic>.from(
            Uri.splitQueryString(json)))).toList();
  }

  // Save recent searches to SharedPreferences
  Future<void> _saveRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final recentJson = _recentSearches.map((location) => 
        Uri(queryParameters: location.toJson().map((k, v) => 
            MapEntry(k, v.toString()))).query).toList();
    await prefs.setStringList(AppConstants.recentSearchesStorageKey, recentJson);
  }

  // Save last location
  Future<void> _saveLastLocation(LocationModel location) async {
    final prefs = await SharedPreferences.getInstance();
    final locationQuery = Uri(queryParameters: 
        location.toJson().map((k, v) => MapEntry(k, v.toString()))).query;
    await prefs.setString(AppConstants.lastLocationStorageKey, locationQuery);
  }

  // Load last location weather
  Future<void> _loadLastLocationWeather() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationQuery = prefs.getString(AppConstants.lastLocationStorageKey);

      if (locationQuery != null) {
        final locationData = Uri.splitQueryString(locationQuery);
        final location = LocationModel.fromJson(locationData);
        await _getWeatherForLocation(location);
      } else {
        // No last location, try current location
        await getCurrentLocationWeather();
      }
    } catch (e) {
      // If loading last location fails, enable demo mode
      print('Failed to load last location weather: $e');
      _enableDemoMode();
    }
  }

  @override
  void dispose() {
    _weatherService.dispose();
    super.dispose();
  }
}