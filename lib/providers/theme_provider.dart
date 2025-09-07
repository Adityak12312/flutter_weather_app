import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_constants.dart';

enum AppTheme { light, dark, system }

class ThemeProvider with ChangeNotifier {
  AppTheme _currentTheme = AppTheme.system;

  AppTheme get currentTheme => _currentTheme;

  ThemeMode get themeMode {
    switch (_currentTheme) {
      case AppTheme.light:
        return ThemeMode.light;
      case AppTheme.dark:
        return ThemeMode.dark;
      case AppTheme.system:
        return ThemeMode.system;
    }
  }

  bool get isDarkMode {
    if (_currentTheme == AppTheme.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    }
    return _currentTheme == AppTheme.dark;
  }

  String get currentThemeName {
    switch (_currentTheme) {
      case AppTheme.light:
        return 'Light';
      case AppTheme.dark:
        return 'Dark';
      case AppTheme.system:
        return 'System';
    }
  }

  // Initialize theme from SharedPreferences
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(AppConstants.themeStorageKey) ?? AppTheme.system.index;
    _currentTheme = AppTheme.values[themeIndex];
    notifyListeners();
  }

  // Set theme
  Future<void> setTheme(AppTheme theme) async {
    if (_currentTheme != theme) {
      _currentTheme = theme;

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.themeStorageKey, theme.index);

      notifyListeners();
    }
  }

  // Toggle between light and dark (skips system)
  Future<void> toggleTheme() async {
    AppTheme newTheme;

    switch (_currentTheme) {
      case AppTheme.light:
        newTheme = AppTheme.dark;
        break;
      case AppTheme.dark:
        newTheme = AppTheme.system;
        break;
      case AppTheme.system:
        newTheme = AppTheme.light;
        break;
    }

    await setTheme(newTheme);
  }

  // Get theme icon
  IconData get themeIcon {
    switch (_currentTheme) {
      case AppTheme.light:
        return Icons.light_mode;
      case AppTheme.dark:
        return Icons.dark_mode;
      case AppTheme.system:
        return Icons.brightness_auto;
    }
  }

  // Get theme color based on current theme
  Color getThemeAwareColor(Color lightColor, Color darkColor) {
    return isDarkMode ? darkColor : lightColor;
  }

  // Get primary color with theme awareness
  Color get primaryColor => const Color(0xFF2196F3);

  Color get backgroundColor => isDarkMode 
      ? const Color(0xFF121212) 
      : const Color(0xFFF5F5F5);

  Color get surfaceColor => isDarkMode 
      ? const Color(0xFF1E1E1E) 
      : const Color(0xFFFFFFFF);

  Color get textColor => isDarkMode 
      ? const Color(0xFFFFFFFF) 
      : const Color(0xFF212121);

  Color get secondaryTextColor => isDarkMode 
      ? const Color(0xFFB3B3B3) 
      : const Color(0xFF757575);
}