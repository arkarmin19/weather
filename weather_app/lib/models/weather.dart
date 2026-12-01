
class CurrentWeather {
  final double temperature;
  final double feelsLike; // "RealFeel"
  final int humidity; // %
  final int weatherCode; // WMO code, see utils/weather_codes.dart
  final bool isDay;
  final double uvIndex;

  const CurrentWeather({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.weatherCode,
    required this.isDay,
    required this.uvIndex,
  });
}

class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;
  final int rainChance; // %
  final double rainAmount; // mm
  final double uvIndexMax;
  final double windGustMax; // km/h
  final DateTime sunrise;
  final DateTime sunset;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
    required this.rainChance,
    required this.rainAmount,
    required this.uvIndexMax,
    required this.windGustMax,
    required this.sunrise,
    required this.sunset,
  });
}

class AirQuality {
  final int usAqi;
  final double pm25;

  const AirQuality({required this.usAqi, required this.pm25});

  String get category {
    if (usAqi <= 50) return 'Good';
    if (usAqi <= 100) return 'Moderate';
    if (usAqi <= 150) return 'Unhealthy for sensitive groups';
    if (usAqi <= 200) return 'Unhealthy';
    if (usAqi <= 300) return 'Very unhealthy';
    return 'Hazardous';
  }
}

class WeatherReport {
  final CurrentWeather current;
  final List<DailyForecast> daily;
  final AirQuality? airQuality; 
  final List<String> officialAlerts;

  const WeatherReport({
    required this.current,
    required this.daily,
    this.airQuality,
    this.officialAlerts = const [],
  });

  DailyForecast get today => daily.first;
}
