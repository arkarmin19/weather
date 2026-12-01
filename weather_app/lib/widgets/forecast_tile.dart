import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../utils/units.dart';
import '../utils/weather_codes.dart';


class ForecastTile extends StatelessWidget {
  final DailyForecast day;
  final int index;
  final bool useFahrenheit;

  const ForecastTile({
    super.key,
    required this.day,
    required this.index,
    required this.useFahrenheit,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(weatherIcon(day.weatherCode),
          color: weatherColor(day.weatherCode), size: 32),
      title: Text(formatDay(day.date, index)),
      subtitle: Text(weatherLabel(day.weatherCode)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.water_drop, size: 16, color: Colors.blue),
          SizedBox(width: 40, child: Text('${day.rainChance}%')),
          SizedBox(
            width: 80,
            child: Text(
              '${formatTemp(day.maxTemp, useFahrenheit, showUnit: false)} / '
              '${formatTemp(day.minTemp, useFahrenheit, showUnit: false)}',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
