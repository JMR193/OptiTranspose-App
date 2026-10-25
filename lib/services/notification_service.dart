import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    _initialized = true;
  }

  /// Schedule the daily study task reminder
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String studentName,
    required int streakDays,
  }) async {
    await _plugin.cancelAll();

    final messages = [
      '⚡ Hi $studentName! Your daily transposition session awaits.',
      '🔬 Time to practice! A patient prescription is waiting for you.',
      '🎯 Keep that streak going, $studentName! Only a few minutes needed.',
      '📖 OptiBot has a new challenge ready for you today!',
      '🔥 Day ${streakDays + 1} streak — don\'t break it now, $studentName!',
    ];
    final msg = messages[DateTime.now().dayOfYear % messages.length];

    await _plugin.zonedSchedule(
      1,
      'OptiTranspose — Daily Challenge',
      msg,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Study Reminder',
          channelDescription: 'Daily transposition practice reminder',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Push an SRS review notification
  Future<void> scheduleReviewNotification({
    required String conceptTitle,
    required DateTime dueAt,
  }) async {
    await _plugin.zonedSchedule(
      2,
      'Review Due: $conceptTitle',
      '📚 Time to review "$conceptTitle" — strengthen your memory!',
      tz.TZDateTime.from(dueAt, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'srs_review',
          'Spaced Repetition Review',
          channelDescription: 'Scheduled concept review reminders',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Push an inactivity nudge
  Future<void> scheduleInactivityNudge({
    required String studentName,
    required int daysInactive,
  }) async {
    final msg = daysInactive >= 3
        ? '😟 We miss you, $studentName! Your streak is gone but your skills aren\'t. Come back and try a Comeback Challenge!'
        : '⚠️ Your streak is at risk, $studentName! Complete today\'s session before midnight.';

    await _plugin.show(
      3,
      'OptiTranspose',
      msg,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'inactivity',
          'Study Reminder',
          importance: Importance.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

extension _DateTimeExt on DateTime {
  int get dayOfYear => difference(DateTime(year, 1, 1)).inDays;
}
