import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/section_title.dart';
import '../widgets/quick_action_card.dart';
import 'health_logs.dart';
import 'reminders.dart';
import 'emergency.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? 'Caregiver';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text("Hello, $email 👋", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text("Here’s a quick overview & shortcuts."),

        const SectionTitle("Quick Actions"),
        Wrap(
          spacing: 12, runSpacing: 12,
          children: [
            QuickActionCard(
              icon: Icons.monitor_heart, label: "Add Vitals", color: Colors.red,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthLogsScreen())),
            ),
            QuickActionCard(
              icon: Icons.alarm, label: "New Reminder", color: Colors.indigo,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen())),
            ),
            QuickActionCard(
              icon: Icons.sos, label: "Emergency", color: Colors.orange,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
            ),
          ],
        ),

        const SectionTitle("Today"),
        // Placeholder for schedule/resource links; you can expand later
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text("No items scheduled"),
            subtitle: const Text("Add reminders to see them here"),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen())),
            ),
          ),
        ),
      ],
    );
  }
}
