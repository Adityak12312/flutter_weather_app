import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/forecast_model.dart';
import '../providers/weather_provider.dart';

class HourlyForecastWidget extends StatelessWidget {
  final List<ForecastModel> forecasts;
  final bool showDetailed;

  const HourlyForecastWidget({
    super.key,
    required this.forecasts,
    this.showDetailed = false,
  });

  @override
  Widget build(BuildContext context) {
    if (forecasts.isEmpty) {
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
                    Icons.schedule,
                    color: Colors.white.withOpacity(0.8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Hourly Forecast',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: showDetailed ? 120 : 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: forecasts.length,
                  itemBuilder: (context, index) {
                    final forecast = forecasts[index];
                    final isNow = index == 0;

                    return Container(
                      width: showDetailed ? 80 : 70,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isNow 
                            ? Colors.white.withOpacity(0.2)
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isNow 
                              ? Colors.white.withOpacity(0.4)
                              : Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Time
                          Text(
                            isNow 
                                ? 'Now'
                                : DateFormat('HH:mm').format(forecast.dateTime),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isNow ? FontWeight.w600 : FontWeight.w400,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),

                          // Weather Icon
                          Text(
                            weatherProvider.getWeatherIcon(forecast.iconCode),
                            style: const TextStyle(fontSize: 24),
                          ),

                          // Temperature
                          Text(
                            weatherProvider.formatTemperature(forecast.temperature),
                            style: TextStyle(
                              fontSize: showDetailed ? 14 : 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),

                          if (showDetailed) ...[
                            // Additional details for detailed view
                            Text(
                              '${forecast.humidity}%',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}