
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Inisialisasi notifikasi
  static Future<void> initialize() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: settings,
    );

    // Meminta izin notifikasi Android 13 ke atas
   
  }

  // Menampilkan notifikasi percobaan
  static Future<void> showTestNotification() async {
    if (kIsWeb) return;

    const androidDetails = AndroidNotificationDetails(
      'mytask_channel',
      'MyTask Pengingat',
      channelDescription: 'Notifikasi pengingat tugas kuliah',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      id: 0,
      title: 'MyTask',
      body: 'Notifikasi MyTask berhasil diaktifkan!',
      notificationDetails: details,
    );
  }

  // Menjadwalkan pengingat tugas
  static Future<void> scheduleReminder({
    required int id,
    required String title,
    required DateTime reminderTime,
  }) async {
    if (kIsWeb) return;

    final scheduledDate = tz.TZDateTime.from(
      reminderTime,
      tz.local,
    );

    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'mytask_channel',
      'MyTask Pengingat',
      channelDescription: 'Pengingat deadline tugas kuliah',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.zonedSchedule(
      id: id,
      title: 'Pengingat Deadline Tugas',
      body: 'Jangan lupa menyelesaikan tugas: $title',
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Membatalkan pengingat tugas
  static Future<void> cancelReminder(int id) async {
    await _notifications.cancel(id: id);
  }
}
