class Reminder {
  final String title;
  final DateTime scheduledAt;
  final String? notes;

  Reminder({required this.title, required this.scheduledAt, this.notes});

  Map<String, dynamic> toMap() => {
    'title': title,
    'scheduledAt': scheduledAt,
    'notes': notes,
  };
}
