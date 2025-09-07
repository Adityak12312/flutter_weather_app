import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/weather_model.dart';
import '../providers/weather_provider.dart';

class WeatherDetailsWidget extends StatelessWidget {
  final WeatherModel? weather;

  const WeatherDetailsWidget({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    if (weather == null) {
      return const SizedBox.shrink();
    }

    return Consumer<WeatherProvider>(
      builder: (context, weatherProvider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.thermostat,
                    color: Colors.white.withOpacity(0.8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Weather Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Temperature Details
              _buildDetailSection(
                title: 'Temperature',
                icon: Icons.device_thermostat,
                children: [
                  _buildDetailRow(
                    'Current',
                    weatherProvider.formatTemperature(weather!.temperature),
                  ),
                  _buildDetailRow(
                    'Feels like',
                    weatherProvider.formatTemperature(weather!.feelsLike),
                  ),
                  if (weather!.tempMin != null && weather!.tempMax != null) ...[
                    _buildDetailRow(
                      'Min / Max',
                      '${weatherProvider.formatTemperature(weather!.tempMin!)} / ${weatherProvider.formatTemperature(weather!.tempMax!)}',
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),

              // Wind Details
              _buildDetailSection(
                title: 'Wind',
                icon: Icons.air,
                children: [
                  _buildDetailRow(
                    'Speed',
                    weatherProvider.formatWindSpeed(weather!.windSpeed),
                  ),
                  _buildDetailRow(
                    'Direction',
                    '${weatherProvider.getWindDirection(weather!.windDirection)} (${weather!.windDirection}°)',
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Atmospheric Details
              _buildDetailSection(
                title: 'Atmosphere',
                icon: Icons.waves,
                children: [
                  _buildDetailRow(
                    'Pressure',
                    weatherProvider.formatPressure(weather!.pressure),
                  ),
                  _buildDetailRow(
                    'Humidity',
                    '${weather!.humidity}%',
                  ),
                  _buildDetailRow(
                    'Visibility',
                    weatherProvider.formatVisibility(weather!.visibility),
                  ),
                  if (weather!.cloudiness != null)
                    _buildDetailRow(
                      'Cloudiness',
                      '${weather!.cloudiness}%',
                    ),
                ],
              ),

              if (weather!.uvIndex != null) ...[
                const SizedBox(height: 20),

                // UV Index Details
                _buildDetailSection(
                  title: 'UV Index',
                  icon: Icons.wb_sunny,
                  children: [
                    _buildDetailRow(
                      'UV Index',
                      '${weather!.uvIndex!.toStringAsFixed(1)} - ${_getUVDescription(weather!.uvIndex!)}',
                    ),
                    _buildDetailRow(
                      'Risk Level',
                      _getUVRisk(weather!.uvIndex!),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: Colors.white.withOpacity(0.8),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _getUVDescription(double uvIndex) {
    if (uvIndex <= 2) return 'Low';
    if (uvIndex <= 5) return 'Moderate';
    if (uvIndex <= 7) return 'High';
    if (uvIndex <= 10) return 'Very High';
    return 'Extreme';
  }

  String _getUVRisk(double uvIndex) {
    if (uvIndex <= 2) return 'Minimal risk';
    if (uvIndex <= 5) return 'Low risk';
    if (uvIndex <= 7) return 'Moderate risk';
    if (uvIndex <= 10) return 'High risk';
    return 'Extreme risk';
  }
}