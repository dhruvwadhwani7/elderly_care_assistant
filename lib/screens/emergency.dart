import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _call(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.red.shade50,
          child: ListTile(
            leading: const Icon(Icons.sos, color: Colors.red),
            title: const Text("Emergency SOS"),
            subtitle: const Text("Call your emergency contact"),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => _call('112'), // Replace with a saved contact later
              child: const Text("CALL"),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.local_hospital),
            title: const Text("Nearest Hospital"),
            subtitle: const Text("Tap to call hospital"),
            onTap: () => _call('108'),
          ),
        ),
      ],
    );
  }
}
