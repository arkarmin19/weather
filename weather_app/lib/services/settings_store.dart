import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/locations.dart';
import '../models/location.dart';

class AppSettings {
  final bool useFahrenheit;
  final bool alertsEnabled;
  final Location location;

  const AppSettings({
    this.useFahrenheit = false,
    this.alertsEnabled = true,
    required this.location,
  });

  AppSettings copyWith(
      {bool? useFahrenheit, bool? alertsEnabled, Location? location}) {
    return AppSettings(
      useFahrenheit: useFahrenheit ?? this.useFahrenheit,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      location: location ?? this.location,
    );
  }
}

class SettingsStore {
  static const _fahrenheitKey = 'useFahrenheit';
  static const _alertsKey = 'alertsEnabled';
  static const _locationKey = 'selectedLocation';
  static const _deviceIdKey = 'deviceId';

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    var location = presetLocations.first;
    final savedLocation = prefs.getString(_locationKey);
    if (savedLocation != null) {
      try {
        location = Location.fromJson(
            json.decode(savedLocation) as Map<String, dynamic>);
      } catch (_) {

      }
    }
    return AppSettings(
      useFahrenheit: prefs.getBool(_fahrenheitKey) ?? false,
      alertsEnabled: prefs.getBool(_alertsKey) ?? true,
      location: location,
    );
  }

  static Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fahrenheitKey, settings.useFahrenheit);
    await prefs.setBool(_alertsKey, settings.alertsEnabled);
    await prefs.setString(
        _locationKey, json.encode(settings.location.toJson()));
  }

  static Future<String> deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null) {
      final random = Random.secure();
      id = List.generate(
              16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'))
          .join();
      await prefs.setString(_deviceIdKey, id);
    }
    return id;
  }
}
