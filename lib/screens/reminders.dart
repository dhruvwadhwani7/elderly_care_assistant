import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/empty_state.dart';
import 'package:intl/intl.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: fs.remindersStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const EmptyState(title: "No Reminders", subtitle: "Tap + to create your first reminder.");
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data();
              final when = (d['scheduledAt'] as Timestamp?)?.toDate();
              final subtitle = when != null ? DateFormat('EEE, dd MMM • hh:mm a').format(when) : 'No time';
              return ListTile(
                leading: const Icon(Icons.alarm),
                title: Text(d['title'] ?? 'Reminder'),
                subtitle: Text(subtitle),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => fs.deleteReminder(docs[i].id),
                ),
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 1),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Add"),
        onPressed: () => _openNewReminderDialog(context),
      ),
    );
  }

  void _openNewReminderDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    DateTime? scheduledAt;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("New Reminder"),
          content: StatefulBuilder(
            builder: (ctx, setSt) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: "Title"),
                  ),
                  const SizedBox(height: 8),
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
                      scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                      setSt(() {});
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || scheduledAt == null) return;
                await FirestoreService().addReminder({
                  'title': titleCtrl.text.trim(),
                  'scheduledAt': scheduledAt,
                });
                // (Optional) schedule local notif here if you wired timezone init
                // await NotificationService().scheduleOnce(id: DateTime.now().millisecondsSinceEpoch % 100000, title: 'Reminder', body: titleCtrl.text.trim(), when: scheduledAt!);
                if (context.mounted) Navigator.pop(ctx);
              },
              child: const Text("Save"),
            )
          ],
        );
      },
    );
  }
}
