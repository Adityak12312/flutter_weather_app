import 'package:hive/hive.dart';


@HiveType(typeId: 2)
class AirQualityModel extends HiveObject {
  @HiveField(0)
  final DateTime dateTime;

  @HiveField(1)
  final int aqi; // Air Quality Index (1-5)

  @HiveField(2)
  final double co; // Carbon monoxide (μg/m³)

  @HiveField(3)
  final double no; // Nitric oxide (μg/m³)

  @HiveField(4)
  final double no2; // Nitrogen dioxide (μg/m³)

  @HiveField(5)
  final double o3; // Ozone (μg/m³)

  @HiveField(6)
  final double so2; // Sulphur dioxide (μg/m³)

  @HiveField(7)
  final double pm2_5; // Fine particles matter (μg/m³)

  @HiveField(8)
  final double pm10; // Coarse particulate matter (μg/m³)

  @HiveField(9)
  final double nh3; // Ammonia (μg/m³)

  AirQualityModel({
    required this.dateTime,
    required this.aqi,
    required this.co,
    required this.no,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.pm2_5,
    required this.pm10,
    required this.nh3,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    final components = json['components'] ?? {};
    return AirQualityModel(
      dateTime: DateTime.fromMillisecondsSinceEpoch((json['dt'] ?? 0) * 1000),
      aqi: json['main']?['aqi'] ?? 1,
      co: (components['co'] ?? 0.0).toDouble(),
      no: (components['no'] ?? 0.0).toDouble(),
      no2: (components['no2'] ?? 0.0).toDouble(),
      o3: (components['o3'] ?? 0.0).toDouble(),
      so2: (components['so2'] ?? 0.0).toDouble(),
      pm2_5: (components['pm2_5'] ?? 0.0).toDouble(),
      pm10: (components['pm10'] ?? 0.0).toDouble(),
      nh3: (components['nh3'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'main': {'aqi': aqi},
      'components': {
        'co': co,
        'no': no,
        'no2': no2,
        'o3': o3,
        'so2': so2,
        'pm2_5': pm2_5,
        'pm10': pm10,
        'nh3': nh3,
      },
    };
  }

  String get aqiDescription {
    switch (aqi) {
      case 1:
        return 'Good';
      case 2:
        return 'Fair';
      case 3:
        return 'Moderate';
      case 4:
        return 'Poor';
      case 5:
        return 'Very Poor';
      default:
        return 'Unknown';
    }
  }

  String get aqiAdvice {
    switch (aqi) {
      case 1:
        return 'Air quality is considered satisfactory, and air pollution poses little or no risk.';
      case 2:
        return 'Air quality is acceptable; however, there may be a moderate health concern for a very small number of people.';
      case 3:
        return 'Members of sensitive groups may experience health effects. The general public is not likely to be affected.';
      case 4:
        return 'Everyone may begin to experience health effects; members of sensitive groups may experience more serious health effects.';
      case 5:
        return 'Health warnings of emergency conditions. The entire population is more likely to be affected.';
      default:
        return 'No information available about air quality.';
    }
  }

  AirQualityModel copyWith({
    DateTime? dateTime,
    int? aqi,
    double? co,
    double? no,
    double? no2,
    double? o3,
    double? so2,
    double? pm2_5,
    double? pm10,
    double? nh3,
  }) {
    return AirQualityModel(
      dateTime: dateTime ?? this.dateTime,
      aqi: aqi ?? this.aqi,
      co: co ?? this.co,
      no: no ?? this.no,
      no2: no2 ?? this.no2,
      o3: o3 ?? this.o3,
      so2: so2 ?? this.so2,
      pm2_5: pm2_5 ?? this.pm2_5,
      pm10: pm10 ?? this.pm10,
      nh3: nh3 ?? this.nh3,
    );
  }

  @override
  String toString() {
    return 'AirQualityModel(dateTime: $dateTime, aqi: $aqi, description: $aqiDescription)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AirQualityModel &&
        other.dateTime == dateTime &&
        other.aqi == aqi &&
        other.pm2_5 == pm2_5 &&
        other.pm10 == pm10;
  }

  @override
  int get hashCode {
    return dateTime.hashCode ^ aqi.hashCode ^ pm2_5.hashCode ^ pm10.hashCode;
  }
}