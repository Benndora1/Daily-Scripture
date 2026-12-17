import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Manages daily devotional reminder notifications across Android 13+ and iOS.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const int _dailyReminderId = 1001;
  static const String _channelId = 'daily_devotional_reminder';
  static const String _channelName = 'Daily Devotional Reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (e) {
      debugPrint('ReminderService init note: $e');
    }
  }

  /// Requests Android 13+ (`POST_NOTIFICATIONS`) and iOS/macOS notification permissions.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    await initialize();
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidImpl != null) {
        final granted = await androidImpl.requestNotificationsPermission();
        return granted ?? true;
      }
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (iosImpl != null) {
        final granted = await iosImpl.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('ReminderService permission note: $e');
      return false;
    }
  }

  /// Schedules a daily reminder at [hour]:[minute] tailored to [dailyRhythm]
  /// (`'morning'` or `'evening'`).
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String dailyRhythm,
  }) async {
    if (kIsWeb) return;
    await initialize();
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final isEvening = dailyRhythm == 'evening';
      final title = isEvening
          ? 'Evening Stillness · Speak Life'
          : 'Morning Mercies · Speak Life';
      final body = isEvening
          ? 'Pause for your Evening Examen, night scripture, and peaceful stillness.'
          : 'Begin your day with today\'s scripture, reflection, and Speak Life declarations.';

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription:
              'Daily morning or evening reminders for Speak Life devotionals',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: _dailyReminderId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('ReminderService schedule note: $e');
    }
  }

  Future<void> cancelDailyReminder() async {
    if (kIsWeb) return;
    await initialize();
    try {
      await _plugin.cancel(id: _dailyReminderId);
    } catch (e) {
      debugPrint('ReminderService cancel note: $e');
    }
  }
}
