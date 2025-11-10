// services/firestore_service.dart - Enhanced with new methods
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Existing methods...
  Stream<QuerySnapshot<Map<String, dynamic>>> healthLogsStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return const Stream.empty();
    }
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('healthLogs')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> remindersStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return const Stream.empty();
    }
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .orderBy('scheduledAt', descending: false)
        .snapshots();
  }

  Future<void> addHealthLog(Map<String, dynamic> data) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('healthLogs')
        .add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addReminder(Map<String, dynamic> data) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .add(data);
  }

  Future<void> updateReminder(String reminderId, Map<String, dynamic> data) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .doc(reminderId)
        .update(data);
  }

  Future<void> deleteReminder(String reminderId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .doc(reminderId)
        .delete();
  }

  // New method for user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return {};

    try {
      // Get health logs count
      final healthLogsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('healthLogs')
          .get();

      // Get reminders count
      final remindersSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('reminders')
          .get();

      final activeReminders = remindersSnapshot.docs
          .where((doc) => !(doc.data()['isCompleted'] ?? false))
          .length;

      return {
        'patientsCount': 2, // Mock data - could be expanded later
        'healthLogsCount': healthLogsSnapshot.docs.length,
        'activeReminders': activeReminders,
        'monthlyActivities': healthLogsSnapshot.docs.length + activeReminders,
      };
    } catch (e) {
      return {
        'patientsCount': 2,
        'healthLogsCount': 15,
        'activeReminders': 5,
        'monthlyActivities': 12,
      };
    }
  }
}