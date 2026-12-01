import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/location.dart';


class CitySearch {
  final http.Client _client;

  CitySearch({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Location>> search(String name) async {
    if (name.trim().length < 2) return [];
    final url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name.trim(),
      'count': '10',
      'language': 'en',
    });
    final response = await _client.get(url);
    if (response.statusCode != 200) {
      throw Exception('City search failed (${response.statusCode})');
    }
    final data = json.decode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List?) ?? [];
    return results.map((r) {
      final m = r as Map<String, dynamic>;
      final region = m['admin1'] as String?;
      final country = m['country'] as String? ?? '';
      return Location(

        name: region != null && region != m['name']
            ? '${m['name']} ($region)'
            : m['name'] as String,
        country: country,
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
      );
    }).toList();
  }
}
