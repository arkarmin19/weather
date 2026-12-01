import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/data/locations.dart';
import 'package:weather_app/services/open_meteo_provider.dart';
import 'package:weather_app/utils/alerts.dart';

/// Sample responses in the same shape Open-Meteo returns.
final forecastJson = {
  'current': {
    'temperature_2m': 31.4,
    'apparent_temperature': 36.2,
    'relative_humidity_2m': 68,
    'weather_code': 2,
    'is_day': 1,
    'uv_index': 7.35,
  },
  'daily': {
    'time': List.generate(7, (i) => '2026-11-${18 + i}'),
    'weather_code': [95, 3, 61, 0, 1, 2, 80],
    'temperature_2m_max': [34.1, 33.0, 32.5, 33.8, 34.0, 33.2, 32.9],
    'temperature_2m_min': [25.2, 24.9, 24.1, 24.5, 25.0, 24.8, 24.6],
    'precipitation_probability_max': [80, 20, 55, 5, 0, 10, 60],
    'precipitation_sum': [12.3, 0.0, 4.1, 0.0, 0.0, 0.2, 6.0],
    'uv_index_max': [9.1, 8.0, 6.5, 9.0, 9.2, 8.8, 7.0],
    'wind_gusts_10m_max': [40.0, 25.0, 30.0, 20.0, 18.0, 22.0, 35.0],
    'sunrise': List.generate(7, (i) => '2026-11-${18 + i}T06:14'),
    'sunset': List.generate(7, (i) => '2026-11-${18 + i}T17:49'),
  },
};

final airJson = {
  'current': {'us_aqi': 162, 'pm2_5': 61.5},
};

void main() {
  test('parses Open-Meteo forecast and air quality', () async {
    final client = MockClient((request) async {
      if (request.url.host.startsWith('air-quality')) {
        return http.Response(json.encode(airJson), 200);
      }
      expect(request.url.queryParameters['forecast_days'], '7');
      return http.Response(json.encode(forecastJson), 200);
    });

    final report = await OpenMeteoProvider(client: client).fetchReport(presetLocations.first);

    expect(report.current.temperature, 31.4);
    expect(report.current.feelsLike, 36.2);
    expect(report.current.humidity, 68);
    expect(report.daily.length, 7);
    expect(report.today.maxTemp, 34.1);
    expect(report.today.rainChance, 80);
    expect(report.today.sunrise.hour, 6);
    expect(report.airQuality!.usAqi, 162);

    final alerts = buildAlerts(report);
    expect(alerts.any((a) => a.contains('Thunderstorm')), isTrue);
    expect(alerts.any((a) => a.contains('UV index')), isTrue);
    expect(alerts.any((a) => a.contains('Air quality')), isTrue);
  });

  test('still works when the air-quality call fails', () async {
    final client = MockClient((request) async {
      if (request.url.host.startsWith('air-quality')) {
        return http.Response('error', 500);
      }
      return http.Response(json.encode(forecastJson), 200);
    });

    final report = await OpenMeteoProvider(client: client).fetchReport(presetLocations.first);
    expect(report.airQuality, isNull);
  });

  test('throws when the forecast call fails', () async {
    final client = MockClient((request) async => http.Response('error', 500));
    expect(
      OpenMeteoProvider(client: client).fetchReport(presetLocations.first),
      throwsException,
    );
  });
}
