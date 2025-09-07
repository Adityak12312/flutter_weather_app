import 'dart:io';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../models/air_quality_model.dart';
import '../models/location_model.dart';
import '../utils/app_constants.dart';

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  late final Dio _dio;
  final Connectivity _connectivity = Connectivity();
  String? _apiKey;

  // Initialize service
  void initialize() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors for logging and error handling
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      logPrint: (object) => print('[API] $object'),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        _handleDioError(error);
        handler.next(error);
      },
    ));

    _loadApiKey();
  }

  // Load API key from shared preferences
  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString(AppConstants.apiKeyStorageKey);
  }

  // Set API key
  Future<void> setApiKey(String apiKey) async {
    _apiKey = apiKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.apiKeyStorageKey, apiKey);
  }

  // Get API key
  String? get apiKey => _apiKey;

  // Check if API key is set
  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  // Check internet connectivity
  Future<bool> get hasInternet async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Get current weather by city name
  Future<WeatherModel> getCurrentWeather(String cityName) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapBaseUrl}/weather',
        queryParameters: {
          'q': cityName,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch weather data');
      }
    } catch (e) {
      throw _handleApiException(e);
    }
  }

  // Get current weather by coordinates
  Future<WeatherModel> getCurrentWeatherByCoords(double lat, double lon) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapBaseUrl}/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch weather data');
      }
    } catch (e) {
      throw _handleApiException(e);
    }
  }

  // Get 5-day weather forecast
  Future<List<ForecastModel>> getForecast(String cityName) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapBaseUrl}/forecast',
        queryParameters: {
          'q': cityName,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = response.data['list'] ?? [];
        return list.map((item) => ForecastModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to fetch forecast data');
      }
    } catch (e) {
      throw _handleApiException(e);
    }
  }

  // Get 5-day weather forecast by coordinates
  Future<List<ForecastModel>> getForecastByCoords(double lat, double lon) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapBaseUrl}/forecast',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = response.data['list'] ?? [];
        return list.map((item) => ForecastModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to fetch forecast data');
      }
    } catch (e) {
      throw _handleApiException(e);
    }
  }

  // Get air quality data
  Future<AirQualityModel> getAirQuality(double lat, double lon) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapBaseUrl}/air_pollution',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = response.data['list'] ?? [];
        if (list.isNotEmpty) {
          return AirQualityModel.fromJson(list.first);
        } else {
          throw Exception('No air quality data available');
        }
      } else {
        throw Exception('Failed to fetch air quality data');
      }
    } catch (e) {
      throw _handleApiException(e);
    }
  }

  // Search locations by query
  Future<List<LocationModel>> searchLocations(String query) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');
    if (query.length < 2) return [];

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapGeoUrl}/direct',
        queryParameters: {
          'q': query,
          'limit': 5,
          'appid': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = response.data ?? [];
        return list.map((item) => LocationModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to search locations');
      }
    } catch (e) {
      throw _handleApiException(e);
    }
  }

  // Reverse geocoding - get location from coordinates
  Future<LocationModel?> getLocationFromCoords(double lat, double lon) async {
    if (!hasApiKey) throw Exception('API key not set');
    if (!await hasInternet) throw Exception('No internet connection');

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapGeoUrl}/reverse',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'limit': 1,
          'appid': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = response.data ?? [];
        if (list.isNotEmpty) {
          return LocationModel.fromJson(list.first);
        }
      }
      return null;
    } catch (e) {
      print('Error in reverse geocoding: $e');
      return null;
    }
  }

  // Validate API key
  Future<bool> validateApiKey(String apiKey) async {
    if (!await hasInternet) return false;

    try {
      final response = await _dio.get(
        '${AppConstants.openWeatherMapBaseUrl}/weather',
        queryParameters: {
          'q': 'London',
          'appid': apiKey,
          'units': 'metric',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Create demo weather data
  WeatherModel createDemoWeather() {
    return WeatherModel(
      cityName: 'New York',
      country: 'US',
      latitude: 40.7128,
      longitude: -74.0060,
      temperature: 22.5,
      feelsLike: 24.2,
      humidity: 65,
      pressure: 1013.25,
      windSpeed: 3.5,
      windDirection: 230,
      visibility: 10000,
      condition: 'Clouds',
      description: 'partly cloudy',
      iconCode: '02d',
      dateTime: DateTime.now(),
      sunrise: DateTime.now().subtract(const Duration(hours: 2)),
      sunset: DateTime.now().add(const Duration(hours: 6)),
      uvIndex: 5.2,
      cloudiness: 40,
      tempMin: 18.0,
      tempMax: 26.0,
    );
  }

  // Create demo forecast data
  List<ForecastModel> createDemoForecast() {
    final now = DateTime.now();
    return List.generate(40, (index) {
      final dateTime = now.add(Duration(hours: index * 3));
      return ForecastModel(
        dateTime: dateTime,
        temperature: 20.0 + (index % 10) * 0.5,
        feelsLike: 22.0 + (index % 10) * 0.5,
        tempMin: 18.0 + (index % 8) * 0.3,
        tempMax: 25.0 + (index % 12) * 0.4,
        humidity: 60 + (index % 20),
        pressure: 1010.0 + (index % 15),
        windSpeed: 2.0 + (index % 5) * 0.5,
        windDirection: (index * 45) % 360,
        condition: ['Clear', 'Clouds', 'Rain'][index % 3],
        description: ['clear sky', 'partly cloudy', 'light rain'][index % 3],
        iconCode: ['01d', '02d', '10d'][index % 3],
        cloudiness: (index * 10) % 100,
      );
    });
  }

  // Create demo air quality data
  AirQualityModel createDemoAirQuality() {
    return AirQualityModel(
      dateTime: DateTime.now(),
      aqi: 2, // Fair
      co: 233.4,
      no: 0.12,
      no2: 28.15,
      o3: 65.44,
      so2: 7.32,
      pm2_5: 12.55,
      pm10: 18.21,
      nh3: 0.89,
    );
  }

  // Handle Dio errors
  void _handleDioError(DioException error) {
    String message;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        message = 'Connection timeout. Please try again.';
        break;
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          message = 'Invalid API key. Please check your settings.';
        } else if (statusCode == 404) {
          message = 'Location not found. Please check the spelling.';
        } else if (statusCode == 429) {
          message = 'Too many requests. Please wait and try again.';
        } else {
          message = 'Server error. Please try again later.';
        }
        break;
      case DioExceptionType.cancel:
        message = 'Request cancelled.';
        break;
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
      default:
        if (error.error is SocketException) {
          message = 'No internet connection. Please check your network.';
        } else {
          message = 'An unexpected error occurred. Please try again.';
        }
        break;
    }

    print('[API Error] $message - ${error.message}');
  }

  // Handle API exceptions
  Exception _handleApiException(dynamic error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 401) {
        return Exception('Invalid API key. Please check your settings.');
      } else if (statusCode == 404) {
        return Exception('Location not found. Please check the spelling.');
      } else if (statusCode == 429) {
        return Exception('Too many requests. Please wait and try again.');
      } else if (error.type == DioExceptionType.connectionTimeout ||
                 error.type == DioExceptionType.receiveTimeout) {
        return Exception('Connection timeout. Please try again.');
      } else if (error.error is SocketException) {
        return Exception('No internet connection. Please check your network.');
      }
    }

    return Exception('An unexpected error occurred. Please try again.');
  }

  // Get weather icon emoji
  String getWeatherIcon(String iconCode) {
    return AppConstants.weatherIcons[iconCode] ?? '🌤️';
  }

  // Format temperature
  String formatTemperature(double temperature, bool isCelsius) {
    if (isCelsius) {
      return '${temperature.round()}°C';
    } else {
      final fahrenheit = (temperature * 9/5) + 32;
      return '${fahrenheit.round()}°F';
    }
  }

  // Format wind speed
  String formatWindSpeed(double windSpeed, bool isMetric) {
    if (isMetric) {
      final kmh = windSpeed * 3.6;
      return '${kmh.round()} km/h';
    } else {
      final mph = windSpeed * 2.237;
      return '${mph.round()} mph';
    }
  }

  // Format pressure
  String formatPressure(double pressure, bool isMetric) {
    if (isMetric) {
      return '${pressure.round()} hPa';
    } else {
      final inHg = pressure * 0.02953;
      return '${inHg.toStringAsFixed(2)} inHg';
    }
  }

  // Format visibility
  String formatVisibility(int visibility, bool isMetric) {
    if (isMetric) {
      if (visibility >= 1000) {
        return '${(visibility / 1000).toStringAsFixed(1)} km';
      } else {
        return '$visibility m';
      }
    } else {
      final miles = visibility * 0.000621371;
      return '${miles.toStringAsFixed(1)} mi';
    }
  }

  // Get wind direction
  String getWindDirection(int degrees) {
    const directions = [
      'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'
    ];
    final index = ((degrees + 11.25) / 22.5).floor() % 16;
    return directions[index];
  }

  // Dispose resources
  void dispose() {
    _dio.close();
  }
}