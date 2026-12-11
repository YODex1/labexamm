import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants/app_constants.dart';
import '../models/task.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  ValueChanged<int>? onTaskSelected;
  int? _pendingLaunchTaskId;

  bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (!isSupported || _initialized) return;

    tz_data.initializeTimeZones();
    try {
      final TimezoneInfo localZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localZone.identifier));
    } catch (_) {
      // Fall back to the default location if the platform lookup fails.
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@drawable/ic_stat_taskmate');
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      final bool? initialized = await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onResponse,
      );
      _initialized = initialized ?? false;

      final NotificationAppLaunchDetails? launchDetails =
          await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        _pendingLaunchTaskId = _parsePayload(
          launchDetails?.notificationResponse?.payload,
        );
      }
    } catch (_) {
      _initialized = false;
    }
  }

  int? consumeLaunchTaskId() {
    final int? value = _pendingLaunchTaskId;
    _pendingLaunchTaskId = null;
    return value;
  }

  void _onResponse(NotificationResponse response) {
    final int? taskId = _parsePayload(response.payload);
    if (taskId != null) {
      onTaskSelected?.call(taskId);
    }
  }

  int? _parsePayload(String? payload) {
    if (payload == null) return null;
    return int.tryParse(payload);
  }

  Future<bool> requestPermissions() async {
    if (!_initialized) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<bool> areNotificationsEnabled() async {
    if (!_initialized) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.areNotificationsEnabled() ??
            false;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

  Future<void> scheduleTaskReminder(Task task) async {
    if (!_initialized || !isSupported) return;
    final int? id = task.id;
    final DateTime? reminderAt = task.reminderAt;
    if (id == null || reminderAt == null) return;

    await cancel(id);
    if (task.isCompleted) return;
    if (reminderAt.isBefore(DateTime.now().add(const Duration(seconds: 5)))) {
      return;
    }

    final String body = task.description.trim().isNotEmpty
        ? task.description.trim()
        : 'Your task is due now. Take a moment to check it off.';

    final NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        icon: '@drawable/ic_stat_taskmate',
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: task.title,
        ),
        ticker: task.title,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    AndroidScheduleMode scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    try {
      final bool? canExact = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.canScheduleExactNotifications();
      if (canExact ?? false) {
        scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    } catch (_) {
      // Inexact delivery is a safe fallback on every Android version.
    }

    try {
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.from(reminderAt, tz.local),
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        title: 'Time for "${task.title}"',
        body: body,
        payload: id.toString(),
      );
    } catch (_) {
      // Notifications must never block saving a task.
    }
  }

  Future<void> cancel(int id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {
      // Ignore platform cancellation failures.
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Ignore platform cancellation failures.
    }
  }

  Future<void> showTestNotification() async {
    if (!_initialized) return;
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_stat_taskmate',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    await _plugin.show(
      id: 9001,
      title: 'Reminders are ready',
      body: 'TaskMate will nudge you right on time.',
      notificationDetails: details,
    );
  }
}
