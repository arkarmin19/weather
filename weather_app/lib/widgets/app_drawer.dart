import 'package:flutter/material.dart';

import '../models/location.dart';

class AppDrawer extends StatelessWidget {
  final List<Location> locations; 
  final Location selected;
  final List<Location> savedCities;
  final ValueChanged<Location> onLocationChanged;
  final VoidCallback onAddCity;
  final ValueChanged<Location> onDeleteCity;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAbout;

  const AppDrawer({
    super.key,
    required this.locations,
    required this.selected,
    required this.savedCities,
    required this.onLocationChanged,
    required this.onAddCity,
    required this.onDeleteCity,
    required this.onOpenSettings,
    required this.onOpenAbout,
  });

  @override
  Widget build(BuildContext context) {

    var selectedIndex = locations.indexWhere((l) => l.samePlace(selected));
    if (selectedIndex < 0) selectedIndex = 0;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration:
                BoxDecoration(color: Theme.of(context).colorScheme.primary),
            child: const Align(
              alignment: Alignment.bottomLeft,
              child: Text('Weather',
                  style: TextStyle(color: Colors.white, fontSize: 28)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child:
                Text('Location', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<int>(
              isExpanded: true,
              value: selectedIndex,
              items: [
                for (var i = 0; i < locations.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Row(
                      children: [
                        if (locations[i].isSaved)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child:
                                Icon(Icons.star, size: 16, color: Colors.amber),
                          ),
                        Expanded(
                          child: Text(locations[i].label,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  onLocationChanged(locations[value]);
                  Navigator.pop(context); // close the drawer
                }
              },
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text('My cities',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          for (final city in savedCities)
            ListTile(
              dense: true,
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text(city.label),
              onTap: () {
                onLocationChanged(city);
                Navigator.pop(context);
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove',
                onPressed: () => onDeleteCity(city),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.add_location_alt_outlined),
            title: const Text('Add a city'),
            onTap: () {
              Navigator.pop(context);
              onAddCity();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              onOpenSettings();
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              onOpenAbout();
            },
          ),
        ],
      ),
    );
  }
}
