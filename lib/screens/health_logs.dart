import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/empty_state.dart';

class HealthLogsScreen extends StatelessWidget {
  const HealthLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: fs.healthLogsStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const EmptyState(
              title: "No Health Logs",
              subtitle: "Tap + to add today’s vitals.",
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data();
              return ListTile(
                leading: const Icon(Icons.monitor_heart),
                title: Text("BP: ${d['bloodPressure'] ?? '-'} | HR: ${d['heartRate'] ?? '-'} bpm"),
                subtitle: Text("Temp: ${d['temperature']?.toStringAsFixed(1) ?? '-'} °C • ${d['notes'] ?? ''}"),
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 1),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Add"),
        onPressed: () => _openAddVitalsDialog(context),
      ),
    );
  }

  void _openAddVitalsDialog(BuildContext context) {
    final bp = TextEditingController();
    final hr = TextEditingController();
    final temp = TextEditingController();
    final notes = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add Vitals"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: bp, decoration: const InputDecoration(labelText: "Blood Pressure (e.g., 120/80)")),
              TextField(controller: hr, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Heart Rate (bpm)")),
              TextField(controller: temp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Temperature (°C)")),
              TextField(controller: notes, decoration: const InputDecoration(labelText: "Notes")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final map = {
                'bloodPressure': bp.text.trim().isEmpty ? null : bp.text.trim(),
                'heartRate': int.tryParse(hr.text.trim()),
                'temperature': double.tryParse(temp.text.trim()),
                'notes': notes.text.trim().isEmpty ? null : notes.text.trim(),
              };
              await FirestoreService().addHealthLog(map);
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
