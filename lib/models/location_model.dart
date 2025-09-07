import 'package:hive/hive.dart';
import 'dart:math';


@HiveType(typeId: 3)
class LocationModel extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String country;

  @HiveField(2)
  final String? state;

  @HiveField(3)
  final double latitude;

  @HiveField(4)
  final double longitude;

  @HiveField(5)
  final DateTime addedAt;

  @HiveField(6)
  final bool isFavorite;

  LocationModel({
    required this.name,
    required this.country,
    this.state,
    required this.latitude,
    required this.longitude,
    DateTime? addedAt,
    this.isFavorite = false,
  }) : addedAt = addedAt ?? DateTime.now();

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      name: json['name'] ?? '',
      country: json['country'] ?? '',
      state: json['state'],
      latitude: (json['lat'] ?? 0.0).toDouble(),
      longitude: (json['lon'] ?? 0.0).toDouble(),
      addedAt: json['added_at'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['added_at'])
          : DateTime.now(),
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'country': country,
      'state': state,
      'lat': latitude,
      'lon': longitude,
      'added_at': addedAt.millisecondsSinceEpoch,
      'is_favorite': isFavorite,
    };
  }

  String get displayName {
    if (state != null && state!.isNotEmpty) {
      return '$name, $state, $country';
    }
    return '$name, $country';
  }

  String get shortDisplayName {
    return '$name, $country';
  }

  LocationModel copyWith({
    String? name,
    String? country,
    String? state,
    double? latitude,
    double? longitude,
    DateTime? addedAt,
    bool? isFavorite,
  }) {
    return LocationModel(
      name: name ?? this.name,
      country: country ?? this.country,
      state: state ?? this.state,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      addedAt: addedAt ?? this.addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  LocationModel toggleFavorite() {
    return copyWith(isFavorite: !isFavorite);
  }

  @override
  String toString() {
    return 'LocationModel(name: $name, country: $country, lat: $latitude, lon: $longitude, isFavorite: $isFavorite)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationModel &&
        other.name == name &&
        other.country == country &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode {
    return name.hashCode ^ country.hashCode ^ latitude.hashCode ^ longitude.hashCode;
  }

  // Distance calculation (Haversine formula)
  double distanceTo(LocationModel other) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    double lat1Rad = latitude * (3.14159265359 / 180);
    double lat2Rad = other.latitude * (3.14159265359 / 180);
    double deltaLatRad = (other.latitude - latitude) * (3.14159265359 / 180);
    double deltaLonRad = (other.longitude - longitude) * (3.14159265359 / 180);

    double a = sin(deltaLatRad / 2) * sin(deltaLatRad / 2) +
        cos(lat1Rad) * cos(lat2Rad) *
        sin(deltaLonRad / 2) * sin(deltaLonRad / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }
}