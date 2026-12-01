import 'package:flutter/material.dart';

class AlertBanner extends StatelessWidget {
  final List<String> alerts;

  const AlertBanner({super.key, required this.alerts});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red[50],
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red[700]),
                const SizedBox(width: 8),
                Text(
                  'Weather warning',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red[700]),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final alert in alerts)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('• $alert'),
              ),
          ],
        ),
      ),
    );
  }
}
