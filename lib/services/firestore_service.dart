import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  // USER PROFILE
  Future<void> upsertUserProfile(Map<String, dynamic> data) {
    return _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userProfileStream() {
    return _db.collection('users').doc(uid).snapshots();
  }

  // HEALTH LOGS
  Future<void> addHealthLog(Map<String, dynamic> log) async {
    log['timestamp'] = FieldValue.serverTimestamp();
    await _db.collection('users').doc(uid).collection('healthLogs').add(log);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> healthLogsStream() {
    return _db.collection('users')
      .doc(uid)
      .collection('healthLogs')
      .orderBy('timestamp', descending: true)
      .snapshots();
  }

  // REMINDERS
  Future<void> addReminder(Map<String, dynamic> reminder) async {
    reminder['createdAt'] = FieldValue.serverTimestamp();
    await _db.collection('users').doc(uid).collection('reminders').add(reminder);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> remindersStream() {
    return _db.collection('users')
      .doc(uid)
      .collection('reminders')
      .orderBy('scheduledAt')
      .snapshots();
  }

  Future<void> deleteReminder(String id) {
    return _db.collection('users').doc(uid).collection('reminders').doc(id).delete();
  }
}
