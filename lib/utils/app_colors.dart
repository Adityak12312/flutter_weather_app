import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2196F3); // Blue
  static const Color primaryDark = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF64B5F6);

  // Secondary Colors
  static const Color secondary = Color(0xFFFF9800); // Orange
  static const Color secondaryDark = Color(0xFFF57C00);
  static const Color secondaryLight = Color(0xFFFFB74D);

  // Status Colors
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color warning = Color(0xFFFF9800); // Orange
  static const Color error = Color(0xFFF44336); // Red
  static const Color info = Color(0xFF2196F3); // Blue

  // Neutral Colors - Light Theme
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF8F9FA);
  static const Color textPrimaryLight = Color(0xFF212121);
  static const Color textSecondaryLight = Color(0xFF757575);
  static const Color textTertiaryLight = Color(0xFF9E9E9E);
  static const Color borderLight = Color(0xFFE0E0E0);
  static const Color shadowLight = Color(0x1A000000);

  // Neutral Colors - Dark Theme
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color surfaceVariantDark = Color(0xFF2D2D2D);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB3B3B3);
  static const Color textTertiaryDark = Color(0xFF888888);
  static const Color borderDark = Color(0xFF404040);
  static const Color shadowDark = Color(0x4D000000);

  // Weather Condition Colors
  static const Color clearSky = Color(0xFF87CEEB); // Sky Blue
  static const Color clouds = Color(0xFF778899); // Light Slate Gray
  static const Color rain = Color(0xFF4682B4); // Steel Blue
  static const Color thunderstorm = Color(0xFF483D8B); // Dark Slate Blue
  static const Color snow = Color(0xFFF0F8FF); // Alice Blue
  static const Color mist = Color(0xFFD3D3D3); // Light Gray

  // Temperature Colors
  static const Color tempExtremelyCold = Color(0xFF00BCD4); // Cyan
  static const Color tempVeryCold = Color(0xFF2196F3); // Blue
  static const Color tempCold = Color(0xFF4CAF50); // Green
  static const Color tempMild = Color(0xFFFFEB3B); // Yellow
  static const Color tempWarm = Color(0xFFFF9800); // Orange
  static const Color tempHot = Color(0xFFE53935); // Red
  static const Color tempExtremelyHot = Color(0xFF9C27B0); // Purple

  // Air Quality Colors
  static const Color aqiGood = Color(0xFF00E400); // Green
  static const Color aqiFair = Color(0xFFFFFF00); // Yellow
  static const Color aqiModerate = Color(0xFFFF7E00); // Orange
  static const Color aqiPoor = Color(0xFFFF0000); // Red
  static const Color aqiVeryPoor = Color(0xFF99004C); // Purple

  // UV Index Colors
  static const Color uvLow = Color(0xFF289500); // Green
  static const Color uvModerate = Color(0xFFF7E400); // Yellow
  static const Color uvHigh = Color(0xFFF85900); // Orange
  static const Color uvVeryHigh = Color(0xFFD90011); // Red
  static const Color uvExtreme = Color(0xFF6B49C8); // Purple

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF74B9FF),
    Color(0xFF0984E3),
  ];

  static const List<Color> secondaryGradient = [
    Color(0xFFFFB74D),
    Color(0xFFFF8A65),
  ];

  static const List<Color> sunnyGradient = [
    Color(0xFFFFA726),
    Color(0xFFFF7043),
  ];

  static const List<Color> cloudyGradient = [
    Color(0xFF90A4AE),
    Color(0xFF607D8B),
  ];

  static const List<Color> rainyGradient = [
    Color(0xFF42A5F5),
    Color(0xFF1E88E5),
  ];

  static const List<Color> nightGradient = [
    Color(0xFF1A237E),
    Color(0xFF303F9F),
  ];

  // Helper Methods
  static Color getTemperatureColor(double temperature, bool isCelsius) {
    double celsius = isCelsius ? temperature : (temperature - 32) * 5 / 9;

    if (celsius <= -10) return tempExtremelyCold;
    if (celsius <= 0) return tempVeryCold;
    if (celsius <= 10) return tempCold;
    if (celsius <= 20) return tempMild;
    if (celsius <= 30) return tempWarm;
    if (celsius <= 40) return tempHot;
    return tempExtremelyHot;
  }

  static Color getAQIColor(int aqi) {
    switch (aqi) {
      case 1:
        return aqiGood;
      case 2:
        return aqiFair;
      case 3:
        return aqiModerate;
      case 4:
        return aqiPoor;
      case 5:
        return aqiVeryPoor;
      default:
        return Colors.grey;
    }
  }

  static Color getUVIndexColor(double uvIndex) {
    if (uvIndex <= 2) return uvLow;
    if (uvIndex <= 5) return uvModerate;
    if (uvIndex <= 7) return uvHigh;
    if (uvIndex <= 10) return uvVeryHigh;
    return uvExtreme;
  }

  static List<Color> getWeatherGradient(String condition, bool isNight) {
    if (isNight) return nightGradient;

    switch (condition.toLowerCase()) {
      case 'clear':
        return sunnyGradient;
      case 'clouds':
        return cloudyGradient;
      case 'rain':
      case 'drizzle':
        return rainyGradient;
      case 'thunderstorm':
        return [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)];
      case 'snow':
        return [Colors.white, const Color(0xFFE3F2FD)];
      case 'mist':
      case 'fog':
        return [const Color(0xFFB2BEC3), const Color(0xFF636E72)];
      default:
        return primaryGradient;
    }
  }

  // Opacity Helpers
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  static Color lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  static Color darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
}