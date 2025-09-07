import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SettingsProvider with ChangeNotifier {
  // App settings
  bool _notificationsEnabled = true;
  bool _autoRefreshEnabled = true;
  int _refreshIntervalMinutes = 15;
  bool _locationServicesEnabled = true;
  bool _showHourlyForecast = true;
  bool _showAirQuality = true;
  bool _show24HourFormat = true;

  // Units
  bool _useCelsius = true;
  bool _useMetricUnits = true;

  // Privacy settings
  bool _shareUsageData = false;
  bool _shareCrashReports = true;

  // Getters
  bool get notificationsEnabled => _notificationsEnabled;
  bool get autoRefreshEnabled => _autoRefreshEnabled;
  int get refreshIntervalMinutes => _refreshIntervalMinutes;
  bool get locationServicesEnabled => _locationServicesEnabled;
  bool get showHourlyForecast => _showHourlyForecast;
  bool get showAirQuality => _showAirQuality;
  bool get show24HourFormat => _show24HourFormat;

  bool get useCelsius => _useCelsius;
  bool get useMetricUnits => _useMetricUnits;

  bool get shareUsageData => _shareUsageData;
  bool get shareCrashReports => _shareCrashReports;

  // Computed properties
  String get temperatureUnit => _useCelsius ? '°C' : '°F';
  String get windSpeedUnit => _useMetricUnits ? 'km/h' : 'mph';
  String get pressureUnit => _useMetricUnits ? 'hPa' : 'inHg';
  String get visibilityUnit => _useMetricUnits ? 'km' : 'mi';

  Duration get refreshInterval => Duration(minutes: _refreshIntervalMinutes);

  // Initialize settings
  Future<void> initialize() async {
    await _loadSettings();
  }

  // Toggle notifications
  Future<void> toggleNotifications() async {
    _notificationsEnabled = !_notificationsEnabled;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle auto refresh
  Future<void> toggleAutoRefresh() async {
    _autoRefreshEnabled = !_autoRefreshEnabled;
    await _saveSettings();
    notifyListeners();
  }

  // Set refresh interval
  Future<void> setRefreshInterval(int minutes) async {
    if (minutes >= 5 && minutes <= 60) {
      _refreshIntervalMinutes = minutes;
      await _saveSettings();
      notifyListeners();
    }
  }

  // Toggle location services
  Future<void> toggleLocationServices() async {
    _locationServicesEnabled = !_locationServicesEnabled;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle hourly forecast display
  Future<void> toggleHourlyForecast() async {
    _showHourlyForecast = !_showHourlyForecast;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle air quality display
  Future<void> toggleAirQuality() async {
    _showAirQuality = !_showAirQuality;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle time format
  Future<void> toggleTimeFormat() async {
    _show24HourFormat = !_show24HourFormat;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle temperature unit
  Future<void> toggleTemperatureUnit() async {
    _useCelsius = !_useCelsius;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle metric units
  Future<void> toggleMetricUnits() async {
    _useMetricUnits = !_useMetricUnits;
    // If switching to imperial, also switch temperature to Fahrenheit
    if (!_useMetricUnits) {
      _useCelsius = false;
    } else {
      _useCelsius = true;
    }
    await _saveSettings();
    notifyListeners();
  }

  // Toggle usage data sharing
  Future<void> toggleUsageDataSharing() async {
    _shareUsageData = !_shareUsageData;
    await _saveSettings();
    notifyListeners();
  }

  // Toggle crash report sharing
  Future<void> toggleCrashReportSharing() async {
    _shareCrashReports = !_shareCrashReports;
    await _saveSettings();
    notifyListeners();
  }

  // Reset all settings to default
  Future<void> resetToDefaults() async {
    _notificationsEnabled = true;
    _autoRefreshEnabled = true;
    _refreshIntervalMinutes = 15;
    _locationServicesEnabled = true;
    _showHourlyForecast = true;
    _showAirQuality = true;
    _show24HourFormat = true;
    _useCelsius = true;
    _useMetricUnits = true;
    _shareUsageData = false;
    _shareCrashReports = true;

    await _saveSettings();
    notifyListeners();
  }

  // Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    _autoRefreshEnabled = prefs.getBool('auto_refresh_enabled') ?? true;
    _refreshIntervalMinutes = prefs.getInt('refresh_interval_minutes') ?? 15;
    _locationServicesEnabled = prefs.getBool('location_services_enabled') ?? true;
    _showHourlyForecast = prefs.getBool('show_hourly_forecast') ?? true;
    _showAirQuality = prefs.getBool('show_air_quality') ?? true;
    _show24HourFormat = prefs.getBool('show_24_hour_format') ?? true;
    _useCelsius = prefs.getBool('use_celsius') ?? true;
    _useMetricUnits = prefs.getBool('use_metric_units') ?? true;
    _shareUsageData = prefs.getBool('share_usage_data') ?? false;
    _shareCrashReports = prefs.getBool('share_crash_reports') ?? true;
  }

  // Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setBool('auto_refresh_enabled', _autoRefreshEnabled);
    await prefs.setInt('refresh_interval_minutes', _refreshIntervalMinutes);
    await prefs.setBool('location_services_enabled', _locationServicesEnabled);
    await prefs.setBool('show_hourly_forecast', _showHourlyForecast);
    await prefs.setBool('show_air_quality', _showAirQuality);
    await prefs.setBool('show_24_hour_format', _show24HourFormat);
    await prefs.setBool('use_celsius', _useCelsius);
    await prefs.setBool('use_metric_units', _useMetricUnits);
    await prefs.setBool('share_usage_data', _shareUsageData);
    await prefs.setBool('share_crash_reports', _shareCrashReports);
  }

  // Get all settings as a map (for debugging or export)
  Map<String, dynamic> getAllSettings() {
    return {
      'notifications_enabled': _notificationsEnabled,
      'auto_refresh_enabled': _autoRefreshEnabled,
      'refresh_interval_minutes': _refreshIntervalMinutes,
      'location_services_enabled': _locationServicesEnabled,
      'show_hourly_forecast': _showHourlyForecast,
      'show_air_quality': _showAirQuality,
      'show_24_hour_format': _show24HourFormat,
      'use_celsius': _useCelsius,
      'use_metric_units': _useMetricUnits,
      'share_usage_data': _shareUsageData,
      'share_crash_reports': _shareCrashReports,
    };
  }

  // Import settings from a map
  Future<void> importSettings(Map<String, dynamic> settings) async {
    _notificationsEnabled = settings['notifications_enabled'] ?? _notificationsEnabled;
    _autoRefreshEnabled = settings['auto_refresh_enabled'] ?? _autoRefreshEnabled;
    _refreshIntervalMinutes = settings['refresh_interval_minutes'] ?? _refreshIntervalMinutes;
    _locationServicesEnabled = settings['location_services_enabled'] ?? _locationServicesEnabled;
    _showHourlyForecast = settings['show_hourly_forecast'] ?? _showHourlyForecast;
    _showAirQuality = settings['show_air_quality'] ?? _showAirQuality;
    _show24HourFormat = settings['show_24_hour_format'] ?? _show24HourFormat;
    _useCelsius = settings['use_celsius'] ?? _useCelsius;
    _useMetricUnits = settings['use_metric_units'] ?? _useMetricUnits;
    _shareUsageData = settings['share_usage_data'] ?? _shareUsageData;
    _shareCrashReports = settings['share_crash_reports'] ?? _shareCrashReports;

    await _saveSettings();
    notifyListeners();
  }
}