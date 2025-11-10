// emergency.dart - Enhanced with more contacts and features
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

  Future<void> _sendSMS(String number) async {
    final uri = Uri.parse('sms:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Emergency SOS Card
        _buildEmergencySOSCard(context),
        const SizedBox(height: 20),
        
        // Emergency Contacts
        _buildEmergencyContacts(),
        const SizedBox(height: 20),
        
        // Medical Services
        _buildMedicalServices(),
        const SizedBox(height: 20),
        
        // Quick Actions
        _buildQuickActions(),
      ],
    );
  }

  Widget _buildEmergencySOSCard(BuildContext context) {
    return Card(
      elevation: 4,
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emergency_outlined,
                size: 40,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Emergency SOS",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Immediate assistance when you need it most",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _call('112'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.phone),
                    label: const Text("CALL EMERGENCY"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Emergency Contacts",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            _buildContactCard(
              "Primary Doctor",
              "Dr. Sarah Johnson",
              "+1 (555) 123-4567",
              Icons.medical_services_outlined,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildContactCard(
              "Emergency Contact",
              "John Smith",
              "+1 (555) 987-6543",
              Icons.person_outline,
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildContactCard(
              "Pharmacy",
              "City Pharmacy",
              "+1 (555) 456-7890",
              Icons.local_pharmacy_outlined,
              Colors.orange,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMedicalServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Medical Services",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildServiceCard(
              "Nearest Hospital",
              "Call emergency services",
              Icons.local_hospital_outlined,
              Colors.red,
                  () => _call('108'),
            ),
            _buildServiceCard(
              "Poison Control",
              "24/7 assistance",
              Icons.warning_outlined,
              Colors.orange,
                  () => _call('1-800-222-1222'),
            ),
            _buildServiceCard(
              "Mental Health",
              "Crisis support",
              Icons.psychology_outlined,
              Colors.purple,
                  () => _call('988'),
            ),
            _buildServiceCard(
              "Ambulance",
              "Emergency transport",
              Icons.airport_shuttle_outlined,
              Colors.blue,
                  () => _call('911'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Quick Actions",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.medical_information_outlined, color: Colors.blue),
                  title: Text("Medical Information"),
                  subtitle: Text("View and share medical details"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.contact_emergency_outlined, color: Colors.green),
                  title: Text("Emergency Profile"),
                  subtitle: Text("Set up emergency contacts"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.location_on_outlined, color: Colors.red),
                  title: Text("Share Location"),
                  subtitle: Text("Share your current location"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactCard(String type, String name, String number, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(type),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.phone, color: Colors.green),
              onPressed: () => _call(number),
            ),
            IconButton(
              icon: Icon(Icons.sms, color: Colors.blue),
              onPressed: () => _sendSMS(number),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}