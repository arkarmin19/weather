import 'package:flutter/material.dart';

import '../services/settings_store.dart';


class SettingsScreen extends StatefulWidget {
  final AppSettings settings;

  const SettingsScreen({super.key, required this.settings});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
  }

  @override
  Widget build(BuildContext context) {
 
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, _settings);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.thermostat),
              title: const Text('Use Fahrenheit (°F)'),
              subtitle:
                  Text(_settings.useFahrenheit ? 'Showing °F' : 'Showing °C'),
              value: _settings.useFahrenheit,
              onChanged: (value) {
                setState(
                    () => _settings = _settings.copyWith(useFahrenheit: value));
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.warning_amber_rounded),
              title: const Text('Extreme weather alerts'),
              subtitle: const Text(
                'Warn about storms, heavy rain, extreme heat or cold, '
                'strong wind, high UV and bad air',
              ),
              value: _settings.alertsEnabled,
              onChanged: (value) {
                setState(
                    () => _settings = _settings.copyWith(alertsEnabled: value));
              },
            ),
          ],
        ),
      ),
    );
  }
}
