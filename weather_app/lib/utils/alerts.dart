import '../models/weather.dart';

List<String> buildAlerts(WeatherReport report) {
  final alerts = <String>[...report.officialAlerts];
  final days = report.daily.take(2).toList();

  for (var i = 0; i < days.length; i++) {
    final d = days[i];
    final when = i == 0 ? 'today' : 'tomorrow';

    if (d.weatherCode >= 95) {
      alerts.add('Thunderstorms expected $when.');
    }
    if (d.rainAmount >= 50 || d.weatherCode == 65 || d.weatherCode == 82) {
      alerts.add(
          'Heavy rain $when (${d.rainAmount.round()} mm). Watch for flooding.');
    }
    if (d.maxTemp >= 40) {
      alerts.add('Extreme heat $when, up to ${d.maxTemp.round()}°C.');
    }
    if (d.minTemp <= -15) {
      alerts.add('Extreme cold $when, down to ${d.minTemp.round()}°C.');
    }
    if (d.windGustMax >= 75) {
      alerts
          .add('Strong wind gusts $when, up to ${d.windGustMax.round()} km/h.');
    }
    if (i == 0 && d.uvIndexMax >= 8) {
      alerts
          .add('UV index ${d.uvIndexMax.round()} today. Avoid the midday sun.');
    }
  }

  final aqi = report.airQuality?.usAqi;
  if (aqi != null && aqi > 150) {
    alerts.add('Air quality is unhealthy (AQI $aqi). Limit time outdoors.');
  }
  return alerts;
}
