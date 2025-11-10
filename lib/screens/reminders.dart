// reminders.dart - Enhanced with categories and priorities
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../widgets/empty_state.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> with SingleTickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  late TabController _tabController;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
        title: const Text("Reminders"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Active"),
            Tab(text: "Completed"),
            Tab(text: "All"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRemindersList('active'),
          _buildRemindersList('completed'),
          _buildRemindersList('all'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewReminderDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRemindersList(String status) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            value: _selectedFilter,
            decoration: InputDecoration(
              labelText: "Filter by",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'all', child: Text("All Categories")),
              DropdownMenuItem(value: 'medication', child: Text("Medication")),
              DropdownMenuItem(value: 'appointment', child: Text("Appointment")),
              DropdownMenuItem(value: 'measurement', child: Text("Measurement")),
              DropdownMenuItem(value: 'other', child: Text("Other")),
            ],
            onChanged: (value) {
              setState(() {
                _selectedFilter = value!;
              });
            },
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.remindersStream(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              final filteredDocs = _filterReminders(docs, status);

              if (filteredDocs.isEmpty) {
                return EmptyState(
                  title: status == 'completed' ? "No Completed Reminders" : "No Active Reminders",
                  subtitle: status == 'completed' 
                      ? "Complete some reminders to see them here"
                      : "Tap + to create your first reminder",
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filteredDocs.length,
                itemBuilder: (_, i) {
                  final doc = filteredDocs[i];
                  final data = doc.data();
                  return _buildReminderCard(doc.id, data, context);
                },
                separatorBuilder: (_, __) => const SizedBox(height: 8),
              );
            },
          ),
        ),
      ],
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filterReminders(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, String status) {
    var filtered = docs.where((doc) {
      final data = doc.data();
      final isCompleted = data['isCompleted'] ?? false;
      
      if (status == 'active') return !isCompleted;
      if (status == 'completed') return isCompleted;
      return true;
    }).toList();

    if (_selectedFilter != 'all') {
      filtered = filtered.where((doc) {
        final data = doc.data();
        return data['category'] == _selectedFilter;
      }).toList();
    }

    return filtered;
  }

  Widget _buildReminderCard(String id, Map<String, dynamic> data, BuildContext context) {
    final when = (data['scheduledAt'] as Timestamp?)?.toDate();
    final isCompleted = data['isCompleted'] ?? false;
    final priority = data['priority'] ?? 'medium';
    final category = data['category'] ?? 'other';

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
            color: _getCategoryColor(category).withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getCategoryIcon(category),
            color: _getCategoryColor(category),
          ),
        ),
        title: Text(
          data['title'] ?? 'Reminder',
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (when != null) ...[
              Text(
                DateFormat('EEE, dd MMM • hh:mm a').format(when),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
            if (data['description'] != null) ...[
              const SizedBox(height: 4),
              Text(
                data['description']!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    priority.toUpperCase(),
                    style: TextStyle(
                      color: _getPriorityColor(priority),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      color: _getCategoryColor(category),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                isCompleted ? Icons.undo : Icons.check_circle,
                color: isCompleted ? Colors.orange : Colors.green,
              ),
              onPressed: () => _toggleReminderCompletion(id, !isCompleted),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _showDeleteDialog(id, context),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleReminderCompletion(String id, bool isCompleted) {
    _firestoreService.updateReminder(id, {'isCompleted': isCompleted});
  }

  void _showDeleteDialog(String id, BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Reminder"),
        content: const Text("Are you sure you want to delete this reminder?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              _firestoreService.deleteReminder(id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'medication':
        return Colors.blue;
      case 'appointment':
        return Colors.green;
      case 'measurement':
        return Colors.red;
      case 'other':
        return Colors.grey;
      default:
        return Colors.purple;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'medication':
        return Icons.medication_outlined;
      case 'appointment':
        return Icons.calendar_today_outlined;
      case 'measurement':
        return Icons.monitor_heart_outlined;
      case 'other':
        return Icons.notifications_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  void _openNewReminderDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    DateTime? scheduledAt;
    String selectedCategory = 'medication';
    String selectedPriority = 'medium';

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSt) {
            return AlertDialog(
              title: const Text("New Reminder"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: "Title",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionCtrl,
                      decoration: const InputDecoration(
                        labelText: "Description (Optional)",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: "Category",
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'medication', child: Text("Medication")),
                        DropdownMenuItem(value: 'appointment', child: Text("Appointment")),
                        DropdownMenuItem(value: 'measurement', child: Text("Measurement")),
                        DropdownMenuItem(value: 'other', child: Text("Other")),
                      ],
                      onChanged: (value) {
                        setSt(() {
                          selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedPriority,
                      decoration: const InputDecoration(
                        labelText: "Priority",
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'low', child: Text("Low")),
                        DropdownMenuItem(value: 'medium', child: Text("Medium")),
                        DropdownMenuItem(value: 'high', child: Text("High")),
                      ],
                      onChanged: (value) {
                        setSt(() {
                          selectedPriority = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: Text(scheduledAt == null
                          ? "Pick date & time"
                          : DateFormat('EEE, dd MMM yyyy • hh:mm a').format(scheduledAt!)),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: ctx,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          initialDate: DateTime.now(),
                        );
                        if (date == null) return;
                        final time = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time == null) return;
                        setSt(() {
                          scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        });
                      },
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
                    if (titleCtrl.text.trim().isEmpty || scheduledAt == null) return;
                    
                    await _firestoreService.addReminder({
                      'title': titleCtrl.text.trim(),
                      'description': descriptionCtrl.text.trim().isEmpty ? null : descriptionCtrl.text.trim(),
                      'scheduledAt': scheduledAt,
                      'category': selectedCategory,
                      'priority': selectedPriority,
                      'isCompleted': false,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                    
                    if (context.mounted) Navigator.pop(ctx);
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}