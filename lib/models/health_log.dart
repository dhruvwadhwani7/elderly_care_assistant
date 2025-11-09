import 'package:cloud_firestore/cloud_firestore.dart';

class HealthLog {
  final String? bloodPressure; // e.g., "120/80"
  final int? heartRate;        // bpm
  final double? temperature;   // °C
  final String? notes;
  final DateTime? timestamp;

  HealthLog({this.bloodPressure, this.heartRate, this.temperature, this.notes, this.timestamp});

  Map<String, dynamic> toMap() => {
    'bloodPressure': bloodPressure,
    'heartRate': heartRate,
    'temperature': temperature,
    'notes': notes,
    'timestamp': timestamp,
  };

  factory HealthLog.fromMap(Map<String, dynamic> m) => HealthLog(
    bloodPressure: m['bloodPressure'] as String?,
    heartRate: (m['heartRate'] as num?)?.toInt(),
    temperature: (m['temperature'] as num?)?.toDouble(),
    notes: m['notes'] as String?,
    timestamp: (m['timestamp'] as Timestamp?)?.toDate(),
  );
}
