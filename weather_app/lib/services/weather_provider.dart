import '../models/location.dart';
import '../models/weather.dart';

abstract class WeatherProvider {
  String get name;

  String get websiteUrl;

  String forecastPageUrl(Location location);

  String airQualityPageUrl(Location location);


  Future<WeatherReport> fetchReport(Location location);
}
