import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/backend_service.dart';
import 'services/city_search.dart';
import 'services/open_meteo_provider.dart';
import 'services/weather_provider.dart';

void main() {
  runApp(const WeatherApp());
}


final WeatherProvider weatherProvider = OpenMeteoProvider();

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: HomeScreen(
        provider: weatherProvider,
        backend: BackendService(),
        citySearch: CitySearch(),
      ),
    );
  }
}
