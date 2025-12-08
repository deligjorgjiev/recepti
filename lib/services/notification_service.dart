import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Function()? onNotificationSelectedCallback;

  static Future<void> init() async {

    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        _onNotificationTap();
      },
    );

    const channel = AndroidNotificationChannel(
      'daily_channel',
      'Daily Random Recipe',
      description: 'Daily reminder to view the random recipe of the day',
      importance: Importance.high,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> handleForegroundMessages() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification != null) {
        _plugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_channel',
              'Daily Random Recipe',
              importance: Importance.high,
            ),
          ),
        );
      }
    });
  }

  static Future<void> scheduleDailyNotification(int hour, int minute) async {
    final scheduledDate = _nextInstanceOfTime(hour, minute);

    await _plugin.zonedSchedule(
      1000,
      "Време е за нов рецепт!",
      "Отвори ја апликацијата и погледни го рандом рецептот на денот.",
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_channel',
          'Daily Random Recipe',
          importance: Importance.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    final scheduledToday =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledToday.isBefore(now)) {
      return scheduledToday.add(const Duration(days: 1));
    }

    return scheduledToday;
  }

  static void setOnNotificationSelect(Function() callback) {
    onNotificationSelectedCallback = callback;
  }

  static void _onNotificationTap() {
    onNotificationSelectedCallback?.call();
  }
}