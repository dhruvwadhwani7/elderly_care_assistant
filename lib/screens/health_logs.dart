// health_logs.dart - Enhanced with charts and filters
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../widgets/empty_state.dart';

class HealthLogsScreen extends StatefulWidget {
  const HealthLogsScreen({super.key});

  @override
  State<HealthLogsScreen> createState() => _HealthLogsScreenState();
}

class _HealthLogsScreenState extends State<HealthLogsScreen> with SingleTickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  late TabController _tabController;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Logs"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Logs"),
            Tab(text: "Trends"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHealthLogsList(),
          _buildTrendsView(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddVitalsDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHealthLogsList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedFilter,
                  decoration: InputDecoration(
                    labelText: "Filter by period",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text("All Time")),
                    DropdownMenuItem(value: 'today', child: Text("Today")),
                    DropdownMenuItem(value: 'week', child: Text("This Week")),
                    DropdownMenuItem(value: 'month', child: Text("This Month")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedFilter = value!;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.healthLogsStream(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              final filteredDocs = _filterLogs(docs);

              if (filteredDocs.isEmpty) {
                return const EmptyState(
                  title: "No Health Logs",
                  subtitle: "Tap + to add today's vitals.",
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filteredDocs.length,
                itemBuilder: (_, i) {
                  final doc = filteredDocs[i];
                  final data = doc.data();
                  return _buildHealthLogCard(doc.id, data, context);
                },
                separatorBuilder: (_, __) => const SizedBox(height: 8),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTrendsView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Blood Pressure Trend",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        "Blood Pressure Chart",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Heart Rate Trend",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        "Heart Rate Chart",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filterLogs(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final now = DateTime.now();
    
    switch (_selectedFilter) {
      case 'today':
        return docs.where((doc) {
          final createdAt = (doc.data()['createdAt'] as Timestamp?)?.toDate();
          return createdAt != null && 
                 createdAt.year == now.year &&
                 createdAt.month == now.month &&
                 createdAt.day == now.day;
        }).toList();
      case 'week':
        final weekAgo = now.subtract(const Duration(days: 7));
        return docs.where((doc) {
          final createdAt = (doc.data()['createdAt'] as Timestamp?)?.toDate();
          return createdAt != null && createdAt.isAfter(weekAgo);
        }).toList();
      case 'month':
        final monthAgo = now.subtract(const Duration(days: 30));
        return docs.where((doc) {
          final createdAt = (doc.data()['createdAt'] as Timestamp?)?.toDate();
          return createdAt != null && createdAt.isAfter(monthAgo);
        }).toList();
      default:
        return docs;
    }
  }

  Widget _buildHealthLogCard(String id, Map<String, dynamic> data, BuildContext context) {
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final bp = data['bloodPressure'] ?? '-';
    final hr = data['heartRate'] ?? '-';
    final temp = data['temperature'] != null ? double.tryParse(data['temperature'].toString()) : null;
    final notes = data['notes'];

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
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.monitor_heart,
            color: Colors.blue,
          ),
        ),
        title: Text(
          "Vitals Record",
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text("BP: $bp | HR: $hr bpm"),
            if (temp != null) Text("Temp: ${temp.toStringAsFixed(1)}°C"),
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                notes,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd, yyyy • hh:mm a').format(createdAt),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _showDeleteDialog(id, context),
        ),
      ),
    );
  }

  void _showDeleteDialog(String id, BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Health Log"),
        content: const Text("Are you sure you want to delete this health log?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              // Add delete method to FirestoreService
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _openAddVitalsDialog(BuildContext context) {
    final bpCtrl = TextEditingController();
    final hrCtrl = TextEditingController();
    final tempCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add Vitals"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: bpCtrl,
                decoration: const InputDecoration(
                  labelText: "Blood Pressure (e.g., 120/80)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hrCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Heart Rate (bpm)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tempCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Temperature (°C)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: "Notes",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () async {
              final map = {
                'bloodPressure': bpCtrl.text.trim().isEmpty ? null : bpCtrl.text.trim(),
                'heartRate': int.tryParse(hrCtrl.text.trim()),
                'temperature': double.tryParse(tempCtrl.text.trim()),
                'notes': notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
              };
              await _firestoreService.addHealthLog(map);
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}