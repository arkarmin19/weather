import 'package:flutter/material.dart';

import '../services/backend_service.dart';
import '../utils/links.dart';
import 'feedback_screen.dart';


class AboutScreen extends StatelessWidget {
  final BackendService backend;

  const AboutScreen({super.key, required this.backend});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.cloud),
            title: Text('Weather'),
            subtitle: Text('Version 1.0.0 · CSC452 project'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of service'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showText(context, 'Terms of service', _terms),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy notice'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showText(context, 'Privacy notice', _privacy),
          ),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('Send feedback'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => FeedbackScreen(backend: backend)),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: const Text('Weather data by Open-Meteo.com'),
            subtitle: const Text('Licensed CC BY 4.0'),
            onTap: () => openLink(context, 'https://open-meteo.com/'),
          ),
        ],
      ),
    );
  }

  void _showText(BuildContext context, String title, String body) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child:
                Text(body, style: const TextStyle(fontSize: 16, height: 1.5)),
          ),
        ),
      ),
    );
  }
}

const _terms = '''
This app is a student project for CSC452 Mobile Programming.

Weather information comes from a third-party service and may be wrong or out of date. Do not rely on it for safety decisions. Always follow official warnings from your local weather service.

The app is provided "as is", without any warranty.''';

const _privacy = '''
The app does not collect personal information and has no user accounts.

Your settings (temperature unit, alerts on or off, chosen city) are saved only on your phone.

Cities you add under "My cities" are saved on our server with a random ID made by the app, so they are not linked to your name.

To get the weather, the app sends the chosen city's coordinates to the weather service.

Feedback you send (your name if you give it, your rating and your message) is saved on our server and only used to improve the app.''';
