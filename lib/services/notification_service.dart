import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidInit, iOS: iOSInit);
    await _fln.initialize(initSettings);
    if (Platform.isAndroid) {
      final android = _fln
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    }
  }

  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required dynamic tz,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders', 'Reminders',
        importance: Importance.max, priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _fln.zonedSchedule(
      id,
      title,
      body,
      // simple: use local time (no timezone conversions for now)
      tz.TZDateTime.from(when, tz.local),
      details,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
    );
  }
}

// NOTE: add at top of file or in a separate bootstrap:
//   import 'package:timezone/data/latest_all.dart' as tz;
//   import 'package:timezone/timezone.dart' as tz;
//
//   Call once (e.g., in main before runApp):
//     tz.initializeTimeZones();
