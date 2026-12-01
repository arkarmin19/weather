import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/screens/home_screen.dart';
import 'package:weather_app/services/backend_service.dart';
import 'package:weather_app/services/city_search.dart';
import 'package:weather_app/services/open_meteo_provider.dart';

import 'open_meteo_provider_test.dart' show forecastJson, airJson;

/// Fake internet: Open-Meteo, geocoding and our backend.
class FakeServer {
  final requests = <http.Request>[];
  final cities = <Map<String, dynamic>>[
    {'id': 1, 'name': 'Hat Yai', 'country': 'Thailand', 'latitude': 7.0, 'longitude': 100.47},
  ];

  late final client = MockClient((request) async {
    requests.add(request);
    final host = request.url.host;
    if (host.startsWith('air')) return http.Response(json.encode(airJson), 200);
    if (host.startsWith('api.open-meteo')) return http.Response(json.encode(forecastJson), 200);
    if (host.startsWith('geocoding')) {
      return http.Response(
          json.encode({
            'results': [
              {'name': 'Paris', 'admin1': 'Île-de-France', 'country': 'France', 'latitude': 48.85, 'longitude': 2.35},
            ]
          }),
          200);
    }
    // Backend
    final path = request.url.path;
    if (path == '/cities' && request.method == 'GET') return http.Response(json.encode(cities), 200);
    if (path == '/cities' && request.method == 'POST') {
      final body = json.decode(request.body) as Map<String, dynamic>;
      final saved = {...body, 'id': 2}..remove('device_id');
      cities.add(saved);
      return http.Response(json.encode(saved), 200);
    }
    if (path == '/cities' && request.method == 'DELETE') {
      return http.Response(json.encode({'deleted': 1}), 200);
    }
    if (path == '/feedback') return http.Response(json.encode({'id': 1}), 200);
    return http.Response('not found', 404);
  });

  Widget app() => MaterialApp(
        home: HomeScreen(
          provider: OpenMeteoProvider(client: client),
          backend: BackendService(client: client, baseUrl: 'https://backend.test'),
          citySearch: CitySearch(client: client),
        ),
      );
}

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeServer server;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = FakeServer();
  });

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(server.app());
    await tester.pumpAndSettle();
  }

  testWidgets('Home shows weather, 3 days, then 7 after Show more', (tester) async {
    await start(tester);

    expect(find.text('31°C'), findsOneWidget);
    expect(find.text('Bangkok, Thailand'), findsOneWidget);
    expect(find.text('Weather warning'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    await tester.ensureVisible(find.text('Show more (7 days)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show more (7 days)'));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('Saved cities from the backend appear in the drawer and can be picked', (tester) async {
    await start(tester);
    await openDrawer(tester);

    expect(find.text('Hat Yai, Thailand'), findsWidgets);
    await tester.tap(find.widgetWithText(ListTile, 'Hat Yai, Thailand'));
    await tester.pumpAndSettle();
    expect(find.text('Hat Yai, Thailand'), findsOneWidget); // now on the weather card
  });

  testWidgets('Add a city searches, saves to the backend and shows it', (tester) async {
    await start(tester);
    await openDrawer(tester);
    await tester.tap(find.text('Add a city'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Paris');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paris (Île-de-France)'));
    await tester.pumpAndSettle();

    final post = server.requests.firstWhere((r) => r.method == 'POST' && r.url.path == '/cities');
    final body = json.decode(post.body) as Map<String, dynamic>;
    expect(body['name'], 'Paris (Île-de-France)');
    expect((body['device_id'] as String).length, 32);
    expect(find.text('Paris (Île-de-France), France'), findsOneWidget);
  });

  testWidgets('Deleting a saved city calls the backend', (tester) async {
    await start(tester);
    await openDrawer(tester);
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();

    final del = server.requests.firstWhere((r) => r.method == 'DELETE');
    expect(json.decode(del.body)['id'], 1);
    expect(find.widgetWithText(ListTile, 'Hat Yai, Thailand'), findsNothing);
  });

  testWidgets('Feedback form needs a message, then posts it', (tester) async {
    await start(tester);
    await openDrawer(tester);
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Please write your feedback'), findsOneWidget);

    await tester.tap(find.byTooltip('4 stars'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Your name (optional)'), 'Ann');
    await tester.enterText(find.widgetWithText(TextFormField, 'Your feedback'), 'Nice app');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    final post = server.requests.firstWhere((r) => r.url.path == '/feedback');
    final body = json.decode(post.body) as Map<String, dynamic>;
    expect(body['rating'], 4);
    expect(body['name'], 'Ann');
    expect(body['message'], 'Nice app');
    expect(find.text('Thank you for your feedback!'), findsOneWidget);
  });
}
