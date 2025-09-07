import 'package:hive/hive.dart';
@HiveType(typeId: 0)
class WeatherModel extends HiveObject {
  @HiveField(0)
  final String cityName;

  @HiveField(1)
  final String country;

  @HiveField(2)
  final double latitude;

  @HiveField(3)
  final double longitude;

  @HiveField(4)
  final double temperature;

  @HiveField(5)
  final double feelsLike;

  @HiveField(6)
  final int humidity;

  @HiveField(7)
  final double pressure;

  @HiveField(8)
  final double windSpeed;

  @HiveField(9)
  final int windDirection;

  @HiveField(10)
  final int visibility;

  @HiveField(11)
  final String condition;

  @HiveField(12)
  final String description;

  @HiveField(13)
  final String iconCode;

  @HiveField(14)
  final DateTime dateTime;

  @HiveField(15)
  final DateTime sunrise;

  @HiveField(16)
  final DateTime sunset;

  @HiveField(17)
  final double? uvIndex;

  @HiveField(18)
  final int? cloudiness;

  @HiveField(19)
  final double? tempMin;

  @HiveField(20)
  final double? tempMax;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDirection,
    required this.visibility,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.dateTime,
    required this.sunrise,
    required this.sunset,
    this.uvIndex,
    this.cloudiness,
    this.tempMin,
    this.tempMax,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      country: json['sys']?['country'] ?? '',
      latitude: (json['coord']?['lat'] ?? 0.0).toDouble(),
      longitude: (json['coord']?['lon'] ?? 0.0).toDouble(),
      temperature: (json['main']?['temp'] ?? 0.0).toDouble(),
      feelsLike: (json['main']?['feels_like'] ?? 0.0).toDouble(),
      humidity: json['main']?['humidity'] ?? 0,
      pressure: (json['main']?['pressure'] ?? 0.0).toDouble(),
      windSpeed: (json['wind']?['speed'] ?? 0.0).toDouble(),
      windDirection: json['wind']?['deg'] ?? 0,
      visibility: json['visibility'] ?? 0,
      condition: json['weather']?[0]?['main'] ?? '',
      description: json['weather']?[0]?['description'] ?? '',
      iconCode: json['weather']?[0]?['icon'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch((json['dt'] ?? 0) * 1000),
      sunrise: DateTime.fromMillisecondsSinceEpoch((json['sys']?['sunrise'] ?? 0) * 1000),
      sunset: DateTime.fromMillisecondsSinceEpoch((json['sys']?['sunset'] ?? 0) * 1000),
      uvIndex: json['uvi']?.toDouble(),
      cloudiness: json['clouds']?['all'],
      tempMin: json['main']?['temp_min']?.toDouble(),
      tempMax: json['main']?['temp_max']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'sys': {'country': country, 'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000, 'sunset': sunset.millisecondsSinceEpoch ~/ 1000},
      'coord': {'lat': latitude, 'lon': longitude},
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'humidity': humidity,
        'pressure': pressure,
        'temp_min': tempMin,
        'temp_max': tempMax,
      },
      'wind': {'speed': windSpeed, 'deg': windDirection},
      'visibility': visibility,
      'weather': [
        {'main': condition, 'description': description, 'icon': iconCode}
      ],
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'uvi': uvIndex,
      'clouds': {'all': cloudiness},
    };
  }

  WeatherModel copyWith({
    String? cityName,
    String? country,
    double? latitude,
    double? longitude,
    double? temperature,
    double? feelsLike,
    int? humidity,
    double? pressure,
    double? windSpeed,
    int? windDirection,
    int? visibility,
    String? condition,
    String? description,
    String? iconCode,
    DateTime? dateTime,
    DateTime? sunrise,
    DateTime? sunset,
    double? uvIndex,
    int? cloudiness,
    double? tempMin,
    double? tempMax,
  }) {
    return WeatherModel(
      cityName: cityName ?? this.cityName,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      temperature: temperature ?? this.temperature,
      feelsLike: feelsLike ?? this.feelsLike,
      humidity: humidity ?? this.humidity,
      pressure: pressure ?? this.pressure,
      windSpeed: windSpeed ?? this.windSpeed,
      windDirection: windDirection ?? this.windDirection,
      visibility: visibility ?? this.visibility,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      iconCode: iconCode ?? this.iconCode,
      dateTime: dateTime ?? this.dateTime,
      sunrise: sunrise ?? this.sunrise,
      sunset: sunset ?? this.sunset,
      uvIndex: uvIndex ?? this.uvIndex,
      cloudiness: cloudiness ?? this.cloudiness,
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
    );
  }

  @override
  String toString() {
    return 'WeatherModel(cityName: $cityName, temperature: $temperature°, condition: $condition)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeatherModel &&
        other.cityName == cityName &&
        other.country == country &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode {
    return cityName.hashCode ^ country.hashCode ^ latitude.hashCode ^ longitude.hashCode;
  }
}