import 'package:flutter/material.dart';

import '../data/locations.dart';
import '../models/location.dart';
import '../models/weather.dart';
import '../services/backend_service.dart';
import '../services/city_search.dart';
import '../services/settings_store.dart';
import '../services/weather_provider.dart';
import '../utils/alerts.dart';
import '../utils/links.dart';
import '../utils/units.dart';
import '../widgets/alert_banner.dart';
import '../widgets/app_drawer.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/detail_tile.dart';
import '../widgets/forecast_tile.dart';
import 'about_screen.dart';
import 'add_city_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final WeatherProvider provider;
  final BackendService backend;
  final CitySearch citySearch;

  const HomeScreen({
    super.key,
    required this.provider,
    required this.backend,
    required this.citySearch,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppSettings _settings = AppSettings(location: presetLocations.first);
  List<Location> _savedCities = []; // from TiDB
  WeatherReport? _report;
  bool _loading = true;
  String? _error;
  bool _showAllDays = false; // false = 3 days, true = 7 days

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final saved = await SettingsStore.load();
    if (!mounted) return;
    setState(() => _settings = saved);
    _loadSavedCities(); 
    await _loadWeather();
  }

  Future<void> _loadSavedCities() async {
    if (!widget.backend.isConfigured) return;
    try {
      final cities = await widget.backend.getCities();
      if (!mounted) return;
      setState(() => _savedCities = cities);
    } catch (e) {
      _showMessage('Could not load your saved cities.');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await widget.provider.fetchReport(_settings.location);
      if (!mounted) return;
      setState(() {
        _report = report;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load weather. Check your internet connection.';
      });
      _showMessage(_error!);
    }
  }

  void _changeLocation(Location location) {
    setState(() {
      _settings = _settings.copyWith(location: location);
      _showAllDays = false;
    });
    SettingsStore.save(_settings);
    _loadWeather();
  }

  Future<void> _addCity() async {
    if (!widget.backend.isConfigured) {
      _showMessage('Set the backend URL in lib/config.dart to save cities.');
      return;
    }
    final city = await Navigator.push<Location>(
      context,
      MaterialPageRoute(
        builder: (context) => AddCityScreen(
          backend: widget.backend,
          citySearch: widget.citySearch,
          existingCities: [...presetLocations, ..._savedCities],
        ),
      ),
    );
    if (city != null) {
      setState(() => _savedCities = [..._savedCities, city]);
      _changeLocation(city);
    }
  }

  Future<void> _deleteCity(Location city) async {
    try {
      await widget.backend.deleteCity(city);
      setState(() =>
          _savedCities = _savedCities.where((c) => c.id != city.id).toList());
      _showMessage('Removed ${city.name}');
      if (_settings.location.samePlace(city)) {
        _changeLocation(presetLocations.first);
      }
    } catch (e) {
      _showMessage('Could not remove ${city.name}.');
    }
  }

  Future<void> _openSettings() async {
    // Settings returns the new values with Navigator.pop.
    final result = await Navigator.push<AppSettings>(
      context,
      MaterialPageRoute(
          builder: (context) => SettingsScreen(settings: _settings)),
    );
    if (result != null) {
      setState(() => _settings = result);
      SettingsStore.save(result);
    }
  }

  void _openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AboutScreen(backend: widget.backend)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        // The drawer's menu button appears on the left automatically.
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      drawer: AppDrawer(
        locations: [...presetLocations, ..._savedCities],
        selected: _settings.location,
        savedCities: _savedCities,
        onLocationChanged: _changeLocation,
        onAddCity: _addCity,
        onDeleteCity: _deleteCity,
        onOpenSettings: _openSettings,
        onOpenAbout: _openAbout,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _report == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_report == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'No data'),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: _loadWeather, child: const Text('Try again')),
          ],
        ),
      );
    }

    final report = _report!;
    final f = _settings.useFahrenheit;
    final alerts = _settings.alertsEnabled ? buildAlerts(report) : <String>[];
    final days = _showAllDays ? report.daily : report.daily.take(3).toList();

    return RefreshIndicator(
      onRefresh: _loadWeather,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (alerts.isNotEmpty) AlertBanner(alerts: alerts),
          CurrentWeatherCard(
            locationName: _settings.location.label,
            report: report,
            useFahrenheit: f,
          ),
          const SizedBox(height: 8),
          _sectionTitle('Daily forecast'),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < days.length; i++)
                  ForecastTile(day: days[i], index: i, useFahrenheit: f),
                TextButton(
                  onPressed: () => setState(() => _showAllDays = !_showAllDays),
                  child:
                      Text(_showAllDays ? 'Show less' : 'Show more (7 days)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _sectionTitle('Details'),
          _detailsGrid(report, f),
          const SizedBox(height: 16),
          _footer(),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _detailsGrid(WeatherReport report, bool f) {
    final c = report.current;
    final air = report.airQuality;

    final place = _settings.location;
    void openForecast() =>
        openLink(context, widget.provider.forecastPageUrl(place));
    void openAirQuality() =>
        openLink(context, widget.provider.airQualityPageUrl(place));
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      children: [
        DetailTile(
          onTap: openForecast,
          icon: Icons.thermostat,
          title: 'RealFeel',
          value: formatTemp(c.feelsLike, f),
        ),
        DetailTile(
          onTap: openForecast,
          icon: Icons.wb_sunny_outlined,
          title: 'UV index',
          value: c.uvIndex.toStringAsFixed(0),
          note: uvLabel(c.uvIndex),
        ),
        DetailTile(
          onTap: openAirQuality,
          icon: Icons.air,
          title: 'Air quality',
          value: air == null ? '--' : '${air.usAqi}',
          note: air?.category ?? 'Not available',
        ),
        DetailTile(
          onTap: openForecast,
          icon: Icons.water_drop_outlined,
          title: 'Humidity',
          value: '${c.humidity}%',
        ),
        DetailTile(
          onTap: openForecast,
          icon: Icons.wb_twilight,
          title: 'Sunrise',
          value: formatTime(report.today.sunrise),
        ),
        DetailTile(
          onTap: openForecast,
          icon: Icons.nights_stay_outlined,
          title: 'Sunset',
          value: formatTime(report.today.sunset),
        ),
      ],
    );
  }

  Widget _footer() {
    return Center(
      child: TextButton.icon(
        icon: const Icon(Icons.open_in_new, size: 16),
        label: Text('Weather data by ${widget.provider.name}'),
        onPressed: () => openLink(context, widget.provider.websiteUrl),
      ),
    );
  }
}
