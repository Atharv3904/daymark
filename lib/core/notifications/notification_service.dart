import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum NotificationReconcileStatus {
  scheduled,
  cancelled,
  permissionDenied,
  failed,
}

class NotificationReconcileResult {
  final NotificationReconcileStatus status;
  final String? message;

  const NotificationReconcileResult._(this.status, [this.message]);

  const NotificationReconcileResult.scheduled()
    : this._(NotificationReconcileStatus.scheduled);

  const NotificationReconcileResult.cancelled()
    : this._(NotificationReconcileStatus.cancelled);

  const NotificationReconcileResult.permissionDenied([
    String message = 'Notifications are disabled in system settings. Enable notification permissions to receive daily reminders.',
  ]) : this._(NotificationReconcileStatus.permissionDenied, message);

  const NotificationReconcileResult.failed([
    String message = 'Unable to schedule daily reminder. Please check your device notification settings.',
  ]) : this._(NotificationReconcileStatus.failed, message);

  bool get hasWarning =>
      status == NotificationReconcileStatus.permissionDenied ||
      status == NotificationReconcileStatus.failed;
}

abstract class NotificationService {
  Future<void> initialize();

  Future<NotificationReconcileResult> reconcileDailyReminder({
    required bool globalEnabled,
    required bool dailyEnabled,
    required String? timeHHmm,
    required String timezone,
  });

  Future<void> cancelAll();
}

class LocalNotificationServiceImpl implements NotificationService {
  static const int dailyReminderId = 1001;
  static const String _channelId = 'daymark_daily_reminders';
  static const String _channelName = 'Daily Reminders';
  static const String _channelDescription =
      'Daily reminders to review and complete your DayMark tasks.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _timezonesInitialized = false;

  LocalNotificationServiceImpl([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize() async {
    if (!_timezonesInitialized) {
      tz_data.initializeTimeZones();
      _timezonesInitialized = true;
    }
    if (_initialized) return;

    const InitializationSettings settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  @override
  Future<NotificationReconcileResult> reconcileDailyReminder({
    required bool globalEnabled,
    required bool dailyEnabled,
    required String? timeHHmm,
    required String timezone,
  }) async {
    try {
      if (!globalEnabled || !dailyEnabled) {
        await _plugin.cancel(id: dailyReminderId);
        return const NotificationReconcileResult.cancelled();
      }

      await initialize();

      final bool granted = await _requestPermission();
      if (!granted) {
        return const NotificationReconcileResult.permissionDenied();
      }

      final (int hour, int minute) = parseTimeHHmm(timeHHmm);
      final tz.Location location = resolveLocation(timezone);
      final tz.TZDateTime scheduledDate = nextDailyOccurrence(
        hour: hour,
        minute: minute,
        location: location,
      );

      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      try {
        await _plugin.zonedSchedule(
          id: dailyReminderId,
          title: 'DayMark Daily Reminder',
          body: 'Plan and review your tasks for today.',
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {
        await _plugin.zonedSchedule(
          id: dailyReminderId,
          title: 'DayMark Daily Reminder',
          body: 'Plan and review your tasks for today.',
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }

      return const NotificationReconcileResult.scheduled();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to reconcile daily reminder',
        name: 'DayMark.NotificationService',
        error: error,
        stackTrace: stackTrace,
      );
      return const NotificationReconcileResult.failed();
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to cancel notifications',
        name: 'DayMark.NotificationService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<bool> _requestPermission() async {
    if (kIsWeb) return true;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final bool? granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final IOSFlutterLocalNotificationsPlugin? ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final bool? granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }
    return true;
  }

  @visibleForTesting
  static (int, int) parseTimeHHmm(String? timeHHmm) {
    final String raw = (timeHHmm ?? '').trim();
    if (raw.isEmpty) return (9, 0);
    final List<String> parts = raw.split(':');
    if (parts.length != 2) return (9, 0);
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return (9, 0);
    }
    return (hour, minute);
  }

  @visibleForTesting
  static tz.Location resolveLocation(String timezone) {
    final String trimmed = timezone.trim();
    if (trimmed.isNotEmpty) {
      try {
        return tz.getLocation(trimmed);
      } catch (_) {
        // Fallback below if timezone identifier is unknown.
      }
    }
    try {
      return tz.local;
    } catch (_) {
      return tz.UTC;
    }
  }

  @visibleForTesting
  static tz.TZDateTime nextDailyOccurrence({
    required int hour,
    required int minute,
    required tz.Location location,
    tz.TZDateTime? now,
  }) {
    final tz.TZDateTime current = now ?? tz.TZDateTime.now(location);
    tz.TZDateTime scheduled = tz.TZDateTime(
      location,
      current.year,
      current.month,
      current.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
