import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/location.dart';
import '../models/weather.dart';
import 'weather_provider.dart';

/// Weather from https://open-meteo.com. Free, no API key.
class OpenMeteoProvider implements WeatherProvider {
  /// Tests pass a fake client here; the app uses the real one.
  final http.Client _client;

  OpenMeteoProvider({http.Client? client}) : _client = client ?? http.Client();

  @override
  String get name => 'Open-Meteo.com';

  @override
  String get websiteUrl => 'https://open-meteo.com/';

  @override
  String forecastPageUrl(Location location) =>
      Uri.https('open-meteo.com', '/en/docs', _coords(location)).toString();

  @override
  String airQualityPageUrl(Location location) =>
      Uri.https('open-meteo.com', '/en/docs/air-quality-api', _coords(location))
          .toString();

  Map<String, String> _coords(Location location) => {
        'latitude': location.latitude.toStringAsFixed(4),
        'longitude': location.longitude.toStringAsFixed(4),
      };

  @override
  Future<WeatherReport> fetchReport(Location location) async {

    final results = await Future.wait([
      _fetchForecast(location),
      _fetchAirQuality(location),
    ]);
    final forecast = results[0] as Map<String, dynamic>;
    final air = results[1] as AirQuality?;

    return WeatherReport(
      current: _parseCurrent(forecast),
      daily: _parseDaily(forecast),
      airQuality: air,
    );
  }

  Future<Map<String, dynamic>> _fetchForecast(Location location) async {
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${location.latitude}',
      'longitude': '${location.longitude}',
      'current': 'temperature_2m,apparent_temperature,relative_humidity_2m,'
          'weather_code,is_day,uv_index',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max,precipitation_sum,uv_index_max,'
          'wind_gusts_10m_max,sunrise,sunset',
      'timezone': 'auto',
      'forecast_days': '7',
    });
    final response = await _client.get(url);
    if (response.statusCode != 200) {
      throw Exception('Weather request failed (${response.statusCode})');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }


  Future<AirQuality?> _fetchAirQuality(Location location) async {
    try {
      final url =
          Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
        'latitude': '${location.latitude}',
        'longitude': '${location.longitude}',
        'current': 'us_aqi,pm2_5',
      });
      final response = await _client.get(url);
      if (response.statusCode != 200) return null;
      final data = json.decode(response.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>;
      return AirQuality(
        usAqi: _toDouble(current['us_aqi']).round(),
        pm25: _toDouble(current['pm2_5']),
      );
    } catch (_) {
      return null;
    }
  }

  CurrentWeather _parseCurrent(Map<String, dynamic> data) {
    final c = data['current'] as Map<String, dynamic>;
    return CurrentWeather(
      temperature: _toDouble(c['temperature_2m']),
      feelsLike: _toDouble(c['apparent_temperature']),
      humidity: _toDouble(c['relative_humidity_2m']).round(),
      weatherCode: _toDouble(c['weather_code']).round(),
      isDay: c['is_day'] == 1,
      uvIndex: _toDouble(c['uv_index']),
    );
  }

  List<DailyForecast> _parseDaily(Map<String, dynamic> data) {
    final d = data['daily'] as Map<String, dynamic>;
    final dates = d['time'] as List;
    final days = <DailyForecast>[];
    for (var i = 0; i < dates.length; i++) {
      days.add(DailyForecast(
        date: DateTime.parse(dates[i] as String),
        weatherCode: _toDouble(d['weather_code'][i]).round(),
        maxTemp: _toDouble(d['temperature_2m_max'][i]),
        minTemp: _toDouble(d['temperature_2m_min'][i]),
        rainChance: _toDouble(d['precipitation_probability_max'][i]).round(),
        rainAmount: _toDouble(d['precipitation_sum'][i]),
        uvIndexMax: _toDouble(d['uv_index_max'][i]),
        windGustMax: _toDouble(d['wind_gusts_10m_max'][i]),
        // Open-Meteo returns local time without a zone, e.g. 2026-11-18T06:14
        sunrise: DateTime.parse(d['sunrise'][i] as String),
        sunset: DateTime.parse(d['sunset'][i] as String),
      ));
    }
    return days;
  }

  double _toDouble(dynamic value) =>
      value == null ? 0 : (value as num).toDouble();
}
