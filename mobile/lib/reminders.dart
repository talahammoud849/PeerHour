/*
Reminders one hour before a session. The phone displays them by itself, even
if the application is closed.
We use 2 packages: flutter_local_notifications and timezone
*/
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'api.dart';
import 'user.dart';

final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

// the part of the package that is only for Android
AndroidFlutterLocalNotificationsPlugin? _getAndroid() {
  return _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
}

// called once, when the application starts
Future<void> setupReminders() async {
  try {
    await _notifications.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('ic_reminder')));
  }
  catch (e) {
    debugPrint('$e');
  }
}

// asks the user to allow notifications. Returns true if they are allowed
Future<bool> askForNotifications() async {
  try {
    bool? allowed = await _getAndroid()?.requestNotificationsPermission();
    return allowed ?? true;
  }
  catch (e) {
    return false;
  }
}

/*
gets the list of reminders from the API and schedules them on the phone.
We call it when a panel opens and after each change, so the phone always has
the latest list
*/
Future<void> updateReminders() async {
  final answer = await sendRequest('reminders.php', {});
  if (!answer['ok'] || currentUser == null) {
    return;
  }
  try {
    await _notifications.cancelAllPendingNotifications(); // remove the old list
    bool? exact = await _getAndroid()?.canScheduleExactNotifications();
    for (var row in answer['reminders']) {
      // remind_ts is the time of the reminder in seconds
      tz.TZDateTime time = tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, toInt(row['remind_ts']) * 1000);
      if (time.isBefore(DateTime.now())) {
        continue; // it is too late for this reminder
      }
      await _notifications.zonedSchedule(
          id: toInt(row['id']),
          title: row['title'],
          body: row['body'],
          scheduledDate: time,
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails('reminders', 'Session reminders',
                  importance: Importance.high, priority: Priority.high)),
          androidScheduleMode: exact == true
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }
  catch (e) {
    debugPrint('$e');
  }
}

// called when the user logs out
Future<void> clearReminders() async {
  try {
    await _notifications.cancelAll();
  }
  catch (e) {
    debugPrint('$e');
  }
}
