import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);
    tz.initializeTimeZones();

    // Pure Dart timezone detection fallback
    try {
      final now = DateTime.now();
      final offset = now.timeZoneOffset.inHours;
      // Map common offsets to locations
      String guessedLocation = 'UTC';
      if (offset == 5 && now.timeZoneOffset.inMinutes % 60 == 30) {
        guessedLocation = 'Asia/Kolkata';
      } else {
        // Find first location with matching offset (simplified)
        for (var entry in tz.timeZoneDatabase.locations.entries) {
          if (entry.value.currentTimeZone.offset ==
              now.timeZoneOffset.inMilliseconds) {
            guessedLocation = entry.key;
            break;
          }
        }
      }
      tz.setLocalLocation(tz.getLocation(guessedLocation));
    } catch (e) {
      // Fallback to Asia/Kolkata if anything fails
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }
  }

  static Future<bool> requestPermission() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    // Android < 13 does not require runtime notification permission and
    // some devices return null here. Treat null as granted.
    final bool? granted = await androidImplementation
        ?.requestNotificationsPermission();
    return granted ?? true;
  }

  static Future<void> scheduleDailyReminder(int hour, int minute) async {
    await _notificationsPlugin.zonedSchedule(
      0,
      'TrackIt Reminder',
      'Don\'t forget to log your expenses for today!',
      _nextInstanceOf(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminders',
          channelDescription: 'Daily reminder to track expenses',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }

  static tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
