import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/location.dart';
import 'settings_store.dart';


class BackendService {
  final http.Client _client;
  final String baseUrl;

  BackendService({http.Client? client, this.baseUrl = backendUrl})
      : _client = client ?? http.Client();

  static const _headers = {'Content-Type': 'application/json'};

  bool get isConfigured => baseUrl.startsWith('http');

  void _checkConfigured() {
    if (!isConfigured) {
      throw Exception('Backend URL is not set. Put it in lib/config.dart.');
    }
  }

  Future<List<Location>> getCities() async {
    _checkConfigured();
    final deviceId = await SettingsStore.deviceId();
    final response =
        await _client.get(Uri.parse('$baseUrl/cities?device_id=$deviceId'));
    if (response.statusCode != 200) {
      throw Exception('Could not load saved cities (${response.statusCode})');
    }
    final list = json.decode(response.body) as List;
    return list
        .map((e) => Location.fromJson(e as Map<String, dynamic>))
        .toList();
  }


  Future<Location> addCity(Location city) async {
    _checkConfigured();
    final body = jsonEncode(
        {'device_id': await SettingsStore.deviceId(), ...city.toJson()});
    final response = await _client.post(Uri.parse('$baseUrl/cities'),
        headers: _headers, body: body);
    if (response.statusCode == 409) {
      
      throw Exception(_errorText(response, 'This city is already saved'));
    }
    if (response.statusCode != 200) {
      throw Exception('Could not save city (${response.statusCode})');
    }
    return Location.fromJson(
        json.decode(response.body) as Map<String, dynamic>);
  }


  String _errorText(http.Response response, String fallback) {
    try {
      final error = (json.decode(response.body) as Map)['error'];
      if (error is String && error.isNotEmpty) return error;
    } catch (_) {}
    return fallback;
  }

  Future<void> deleteCity(Location city) async {
    _checkConfigured();
    final body = jsonEncode(
        {'id': city.id, 'device_id': await SettingsStore.deviceId()});
    final response = await _client.delete(Uri.parse('$baseUrl/cities'),
        headers: _headers, body: body);
    if (response.statusCode != 200) {
      throw Exception('Could not delete city (${response.statusCode})');
    }
  }

  Future<void> sendFeedback(
      {required String name,
      required int rating,
      required String message}) async {
    _checkConfigured();
    final body = jsonEncode({
      'device_id': await SettingsStore.deviceId(),
      'name': name,
      'rating': rating,
      'message': message,
    });
    final response = await _client.post(Uri.parse('$baseUrl/feedback'),
        headers: _headers, body: body);
    if (response.statusCode != 200) {
      throw Exception('Could not send feedback (${response.statusCode})');
    }
  }
}
