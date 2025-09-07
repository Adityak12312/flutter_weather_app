class AppConstants {
  // API Configuration
  static const String openWeatherMapBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String openWeatherMapGeoUrl = 'https://api.openweathermap.org/geo/1.0';
  static const String defaultApiKey = ''; // Users will add their own

  // Cache Duration
  static const Duration cacheValidDuration = Duration(minutes: 10);
  static const Duration favoritesRetentionDuration = Duration(days: 30);

  // Pagination & Limits
  static const int maxFavoriteLocations = 10;
  static const int maxRecentSearches = 5;
  static const int hourlyForecastLimit = 24;
  static const int dailyForecastLimit = 5;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double largeBorderRadius = 16.0;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Weather Icons Mapping
  static const Map<String, String> weatherIcons = {
    '01d': '☀️', // Clear sky day
    '01n': '🌙', // Clear sky night
    '02d': '⛅', // Few clouds day
    '02n': '☁️', // Few clouds night
    '03d': '☁️', // Scattered clouds day
    '03n': '☁️', // Scattered clouds night
    '04d': '☁️', // Broken clouds day
    '04n': '☁️', // Broken clouds night
    '09d': '🌧️', // Shower rain day
    '09n': '🌧️', // Shower rain night
    '10d': '🌦️', // Rain day
    '10n': '🌦️', // Rain night
    '11d': '⛈️', // Thunderstorm day
    '11n': '⛈️', // Thunderstorm night
    '13d': '❄️', // Snow day
    '13n': '❄️', // Snow night
    '50d': '🌫️', // Mist day
    '50n': '🌫️', // Mist night
  };

  // Air Quality Index Descriptions
  static const Map<int, String> aqiDescriptions = {
    1: 'Good',
    2: 'Fair',
    3: 'Moderate',
    4: 'Poor',
    5: 'Very Poor',
  };

  // Air Quality Index Colors
  static const Map<int, int> aqiColors = {
    1: 0xFF00E400, // Green
    2: 0xFFFFFF00, // Yellow
    3: 0xFFFF7E00, // Orange
    4: 0xFFFF0000, // Red
    5: 0xFF99004C, // Purple
  };

  // UV Index Descriptions
  static const Map<int, String> uvIndexDescriptions = {
    0: 'Low',
    1: 'Low',
    2: 'Low',
    3: 'Moderate',
    4: 'Moderate',
    5: 'Moderate',
    6: 'High',
    7: 'High',
    8: 'Very High',
    9: 'Very High',
    10: 'Very High',
    11: 'Extreme',
  };

  // Storage Keys
  static const String apiKeyStorageKey = 'weather_api_key';
  static const String unitsStorageKey = 'weather_units';
  static const String themeStorageKey = 'weather_theme';
  static const String favoritesStorageKey = 'weather_favorites';
  static const String recentSearchesStorageKey = 'weather_recent_searches';
  static const String lastLocationStorageKey = 'weather_last_location';
  static const String notificationsEnabledKey = 'notifications_enabled';
  static const String autoRefreshEnabledKey = 'auto_refresh_enabled';

  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String locationErrorMessage = 'Unable to get your location. Please enable location services.';
  static const String apiKeyErrorMessage = 'Invalid API key. Please check your API key in settings.';
  static const String cityNotFoundMessage = 'City not found. Please check the spelling and try again.';
  static const String generalErrorMessage = 'Something went wrong. Please try again later.';

  // Default Locations for Demo
  static const List<Map<String, dynamic>> demoLocations = [
    {
      'name': 'New York',
      'country': 'US',
      'lat': 40.7128,
      'lon': -74.0060,
    },
    {
      'name': 'London',
      'country': 'GB',
      'lat': 51.5074,
      'lon': -0.1278,
    },
    {
      'name': 'Tokyo',
      'country': 'JP',
      'lat': 35.6762,
      'lon': 139.6503,
    },
    {
      'name': 'Sydney',
      'country': 'AU',
      'lat': -33.8688,
      'lon': 151.2093,
    },
    {
      'name': 'Paris',
      'country': 'FR',
      'lat': 48.8566,
      'lon': 2.3522,
    },
  ];

  // App Information
  static const String appName = 'Weather App';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Comprehensive weather application with forecasts, air quality, and more.';
  static const String developerName = 'Flutter Weather Team';
  static const String supportEmail = 'support@weatherapp.com';

  // External Links
  static const String openWeatherMapUrl = 'https://openweathermap.org';
  static const String privacyPolicyUrl = 'https://weatherapp.com/privacy';
  static const String termsOfServiceUrl = 'https://weatherapp.com/terms';
  static const String githubUrl = 'https://github.com/weatherapp/flutter-weather';

  // Feature Flags
  static const bool enableDemoMode = true;
  static const bool enableNotifications = true;
  static const bool enableLocationServices = true;
  static const bool enableCaching = true;
  static const bool enableAnalytics = false; // Privacy-first approach

  // Refresh Intervals
  static const Duration autoRefreshInterval = Duration(minutes: 15);
  static const Duration backgroundRefreshInterval = Duration(minutes: 30);
}