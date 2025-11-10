// dashboard.dart - Completely redesigned with modern UI
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/section_title.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stats_card.dart';
import 'health_logs.dart';
import 'reminders.dart';
import 'emergency.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? 'Caregiver';
    final displayName = email.split('@').first;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with greeting
          _buildHeader(displayName, context),
          const SizedBox(height: 24),
          
          // Quick Stats Row
          _buildStatsRow(context),
          const SizedBox(height: 24),
          
          // Quick Actions
          const SectionTitle("Quick Actions"),
          const SizedBox(height: 16),
          _buildQuickActions(context),
          const SizedBox(height: 24),
          
          // Health Graph Section
          _buildHealthGraphSection(context),
          const SizedBox(height: 24),
          
          // Today's Schedule
          _buildTodaysSchedule(context),
          const SizedBox(height: 24),
          
          // Emergency Quick Access
          _buildEmergencyQuickAccess(context),
        ],
      ),
    );
  }

  Widget _buildHeader(String name, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Good ${_getTimeOfDayGreeting()},",
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "$name 👋",
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Here's your health overview for today",
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatsCard(
            icon: Icons.monitor_heart,
            value: "72",
            unit: "bpm",
            label: "Heart Rate",
            color: Colors.red.shade100,
            iconColor: Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatsCard(
            icon: Icons.directions_walk,
            value: "8,234",
            unit: "steps",
            label: "Today's Steps",
            color: Colors.blue.shade100,
            iconColor: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatsCard(
            icon: Icons.speed,
            value: "120/80",
            unit: "mmHg",
            label: "Blood Pressure",
            color: Colors.green.shade100,
            iconColor: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        QuickActionCard(
          icon: Icons.monitor_heart_outlined,
          label: "Log Vitals",
          color: Colors.red.shade50,
          iconColor: Colors.red,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthLogsScreen())),
        ),
        QuickActionCard(
          icon: Icons.alarm_outlined,
          label: "Set Reminder",
          color: Colors.indigo.shade50,
          iconColor: Colors.indigo,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen())),
        ),
        QuickActionCard(
          icon: Icons.medication_outlined,
          label: "Medication",
          color: Colors.teal.shade50,
          iconColor: Colors.teal,
          onTap: () {}, // Add medication screen later
        ),
        QuickActionCard(
          icon: Icons.article_outlined,
          label: "Health Report",
          color: Colors.orange.shade50,
          iconColor: Colors.orange,
          onTap: () {}, // Add reports screen later
        ),
      ],
    );
  }

  Widget _buildHealthGraphSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.purple.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Health Trends",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Last 7 days",
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                "Heart Rate & Blood Pressure Chart",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodaysSchedule(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Schedule",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen())),
              child: const Text("View All"),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildScheduleItem(
                  context,
                  Icons.medication,
                  "Morning Medication",
                  "08:00 AM",
                  Colors.blue.shade100,
                  Colors.blue,
                ),
                const SizedBox(height: 12),
                _buildScheduleItem(
                  context,
                  Icons.monitor_heart,
                  "Blood Pressure Check",
                  "02:00 PM",
                  Colors.red.shade100,
                  Colors.red,
                ),
                const SizedBox(height: 12),
                _buildScheduleItem(
                  context,
                  Icons.fitness_center,
                  "Evening Walk",
                  "06:30 PM",
                  Colors.green.shade100,
                  Colors.green,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleItem(
    BuildContext context,
    IconData icon,
    String title,
    String time,
    Color bgColor,
    Color iconColor,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        time,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          "Pending",
          style: TextStyle(
            color: Colors.green.shade700,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyQuickAccess(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.emergency_outlined,
            color: Colors.red,
            size: 28,
          ),
        ),
        title: Text(
          "Emergency SOS",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          "Quick access to emergency contacts",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        trailing: FilledButton.tonal(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text("SOS"),
        ),
      ),
    );
  }

  String _getTimeOfDayGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}