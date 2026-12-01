import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../utils/units.dart';
import '../utils/weather_codes.dart';


class CurrentWeatherCard extends StatelessWidget {
  final String locationName;
  final WeatherReport report;
  final bool useFahrenheit;

  const CurrentWeatherCard({
    super.key,
    required this.locationName,
    required this.report,
    required this.useFahrenheit,
  });

  @override
  Widget build(BuildContext context) {
    final c = report.current;
    final today = report.today;
    final color = weatherColor(c.weatherCode, isDay: c.isDay);

    return Card(
      color: color.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, size: 20),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    locationName,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Icon(weatherIcon(c.weatherCode, isDay: c.isDay),
                size: 80, color: color),
            Text(
              formatTemp(c.temperature, useFahrenheit),
              style: Theme.of(context).textTheme.displayLarge,
            ),
            Text(weatherLabel(c.weatherCode),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'H: ${formatTemp(today.maxTemp, useFahrenheit, showUnit: false)}'
              '   L: ${formatTemp(today.minTemp, useFahrenheit, showUnit: false)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
