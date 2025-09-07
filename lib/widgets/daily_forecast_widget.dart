import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/forecast_model.dart';
import '../providers/weather_provider.dart';

class DailyForecastWidget extends StatelessWidget {
  final List<ForecastModel> forecasts;

  const DailyForecastWidget({
    super.key,
    required this.forecasts,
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
                    Icons.calendar_today,
                    color: Colors.white.withOpacity(0.8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '5-Day Forecast',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              ...forecasts.asMap().entries.map((entry) {
                final index = entry.key;
                final forecast = entry.value;
                final isToday = index == 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Day
                      Expanded(
                        flex: 2,
                        child: Text(
                          isToday 
                              ? 'Today'
                              : DateFormat('EEE').format(forecast.dateTime),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      // Weather Icon
                      Text(
                        weatherProvider.getWeatherIcon(forecast.iconCode),
                        style: const TextStyle(fontSize: 24),
                      ),

                      const SizedBox(width: 16),

                      // Description
                      Expanded(
                        flex: 2,
                        child: Text(
                          forecast.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      // Temperature Range
                      Expanded(
                        flex: 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              weatherProvider.formatTemperature(forecast.tempMax),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              ' / ',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                            Text(
                              weatherProvider.formatTemperature(forecast.tempMin),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}