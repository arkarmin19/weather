import 'package:flutter/material.dart';

import '../models/location.dart';
import '../services/backend_service.dart';
import '../services/city_search.dart';


class AddCityScreen extends StatefulWidget {
  final BackendService backend;
  final CitySearch citySearch;

  /// Cities already in the drawer (presets and saved), used to stop duplicates.
  final List<Location> existingCities;

  const AddCityScreen({
    super.key,
    required this.backend,
    required this.citySearch,
    this.existingCities = const [],
  });

  @override
  State<AddCityScreen> createState() => _AddCityScreenState();
}

class _AddCityScreenState extends State<AddCityScreen> {
  final _controller = TextEditingController();
  List<Location> _results = [];
  bool _searching = false;
  bool _saving = false;
  String? _message;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _message = null;
    });
    try {
      final results = await widget.citySearch.search(_controller.text);
      setState(() {
        _results = results;
        _message = results.isEmpty ? 'No cities found.' : null;
      });
    } catch (e) {
      setState(
          () => _message = 'Search failed. Check your internet connection.');
    } finally {
      setState(() => _searching = false);
    }
  }

  Future<void> _save(Location city) async {
    setState(() => _saving = true);
    try {
      // Checked here first so the message shows at once; the backend
      // checks again (409) in case the list here is out of date.
      if (widget.existingCities.any((c) => c.samePlace(city))) {
        throw Exception('${city.name} is already in your cities');
      }
      final saved = await widget.backend.addCity(city);
      if (!mounted) return;
      Navigator.pop(context, saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a city')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                labelText: 'City name',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                    icon: const Icon(Icons.search), onPressed: _search),
              ),
            ),
          ),
          if (_searching || _saving) const LinearProgressIndicator(),
          if (_message != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(_message!)),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final city = _results[index];
                return ListTile(
                  leading: const Icon(Icons.location_city),
                  title: Text(city.name),
                  subtitle: Text(city.country),
                  trailing: const Icon(Icons.add),
                  onTap: _saving ? null : () => _save(city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
