import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_scheduler.dart';

/// Android and iOS daily reminder. Constructing it does not touch the
/// platform; the plugin is opened on the first schedule or cancel.
PracticeReminderScheduler createReminderScheduler() =>
    LocalNotificationScheduler();

final class LocalNotificationScheduler implements PracticeReminderScheduler {
  LocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const notificationId = 410;
  static const channelId = 'soz_practice_reminder';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;
  bool _zonesReady = false;

  /// A missing or stuck platform channel must not freeze delete-all or the
  /// reminder switch. Widget tests have no notification plugin.
  static const _pluginLimit = Duration(seconds: 3);

  Future<T> _bounded<T>(Future<T> future) => future.timeout(_pluginLimit);

  @override
  Future<ReminderPermission> ensurePermission() async {
    if (!_supported) return ReminderPermission.unsupported;
    try {
      await _bounded(_ensureReady());
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        final allowed = await _bounded(
          android.requestNotificationsPermission(),
        );
        if (allowed == false) return ReminderPermission.denied;
        return ReminderPermission.granted;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        final allowed = await _bounded(
          ios.requestPermissions(alert: true, sound: true, badge: false),
        );
        return allowed == false
            ? ReminderPermission.denied
            : ReminderPermission.granted;
      }
    } catch (_) {
      return ReminderPermission.denied;
    }
    return ReminderPermission.unsupported;
  }

  @override
  Future<void> scheduleDaily({
    required int minutesFromMidnight,
    required String title,
    required String body,
  }) async {
    if (!_supported) {
      throw UnsupportedError('Local notifications are not available here.');
    }
    await _bounded(_ensureReady());
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    var exact = false;
    if (android != null) {
      await _bounded(android.requestExactAlarmsPermission());
      exact = await _bounded(android.canScheduleExactNotifications()) ?? false;
    }
    await _bounded(_plugin.cancel(id: notificationId));
    await _bounded(
      _plugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: _next(minutesFromMidnight),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            'söz.',
            channelDescription: body,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
            presentBadge: false,
          ),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      ),
    );
  }

  @override
  Future<void> cancel() async {
    if (!_supported) return;
    try {
      await _bounded(_ensureReady());
      await _bounded(_plugin.cancel(id: notificationId));
    } catch (_) {
      // A missing plugin during teardown should not block erasing data.
    }
  }

  bool get _supported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> _ensureReady() async {
    if (!_zonesReady) {
      tzdata.initializeTimeZones();
      try {
        final info = await _bounded(FlutterTimezone.getLocalTimezone());
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
      _zonesReady = true;
    }
    if (_ready) return;
    await _bounded(
      _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      ),
    );
    _ready = true;
  }

  tz.TZDateTime _next(int minutesFromMidnight) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minutesFromMidnight ~/ 60,
      minutesFromMidnight % 60,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
