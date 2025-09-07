import 'package:hive/hive.dart';



@HiveType(typeId: 1)
class ForecastModel extends HiveObject {
  @HiveField(0)
  final DateTime dateTime;

  @HiveField(1)
  final double temperature;

  @HiveField(2)
  final double feelsLike;

  @HiveField(3)
  final double tempMin;

  @HiveField(4)
  final double tempMax;

  @HiveField(5)
  final int humidity;

  @HiveField(6)
  final double pressure;

  @HiveField(7)
  final double windSpeed;

  @HiveField(8)
  final int windDirection;

  @HiveField(9)
  final String condition;

  @HiveField(10)
  final String description;

  @HiveField(11)
  final String iconCode;

  @HiveField(12)
  final int? cloudiness;

  @HiveField(13)
  final double? rainVolume;

  @HiveField(14)
  final double? snowVolume;

  ForecastModel({
    required this.dateTime,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDirection,
    required this.condition,
    required this.description,
    required this.iconCode,
    this.cloudiness,
    this.rainVolume,
    this.snowVolume,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    return ForecastModel(
      dateTime: DateTime.fromMillisecondsSinceEpoch((json['dt'] ?? 0) * 1000),
      temperature: (json['main']?['temp'] ?? 0.0).toDouble(),
      feelsLike: (json['main']?['feels_like'] ?? 0.0).toDouble(),
      tempMin: (json['main']?['temp_min'] ?? 0.0).toDouble(),
      tempMax: (json['main']?['temp_max'] ?? 0.0).toDouble(),
      humidity: json['main']?['humidity'] ?? 0,
      pressure: (json['main']?['pressure'] ?? 0.0).toDouble(),
      windSpeed: (json['wind']?['speed'] ?? 0.0).toDouble(),
      windDirection: json['wind']?['deg'] ?? 0,
      condition: json['weather']?[0]?['main'] ?? '',
      description: json['weather']?[0]?['description'] ?? '',
      iconCode: json['weather']?[0]?['icon'] ?? '',
      cloudiness: json['clouds']?['all'],
      rainVolume: json['rain']?['3h']?.toDouble(),
      snowVolume: json['snow']?['3h']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'temp_min': tempMin,
        'temp_max': tempMax,
        'humidity': humidity,
        'pressure': pressure,
      },
      'wind': {'speed': windSpeed, 'deg': windDirection},
      'weather': [
        {'main': condition, 'description': description, 'icon': iconCode}
      ],
      'clouds': {'all': cloudiness},
      'rain': rainVolume != null ? {'3h': rainVolume} : null,
      'snow': snowVolume != null ? {'3h': snowVolume} : null,
    };
  }

  ForecastModel copyWith({
    DateTime? dateTime,
    double? temperature,
    double? feelsLike,
    double? tempMin,
    double? tempMax,
    int? humidity,
    double? pressure,
    double? windSpeed,
    int? windDirection,
    String? condition,
    String? description,
    String? iconCode,
    int? cloudiness,
    double? rainVolume,
    double? snowVolume,
  }) {
    return ForecastModel(
      dateTime: dateTime ?? this.dateTime,
      temperature: temperature ?? this.temperature,
      feelsLike: feelsLike ?? this.feelsLike,
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
      humidity: humidity ?? this.humidity,
      pressure: pressure ?? this.pressure,
      windSpeed: windSpeed ?? this.windSpeed,
      windDirection: windDirection ?? this.windDirection,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      iconCode: iconCode ?? this.iconCode,
      cloudiness: cloudiness ?? this.cloudiness,
      rainVolume: rainVolume ?? this.rainVolume,
      snowVolume: snowVolume ?? this.snowVolume,
    );
  }

  @override
  String toString() {
    return 'ForecastModel(dateTime: $dateTime, temperature: $temperature°, condition: $condition)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ForecastModel &&
        other.dateTime == dateTime &&
        other.temperature == temperature &&
        other.condition == condition;
  }

  @override
  int get hashCode {
    return dateTime.hashCode ^ temperature.hashCode ^ condition.hashCode;
  }
}