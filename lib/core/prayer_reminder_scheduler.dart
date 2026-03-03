import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'app_identity.dart';
import 'app_types.dart';

class ReminderPermissionSnapshot {
  const ReminderPermissionSnapshot({
    required this.supported,
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
    required this.detail,
  });

  final bool supported;
  final bool notificationsGranted;
  final bool exactAlarmsGranted;
  final String detail;

  bool get fullyGranted => notificationsGranted && exactAlarmsGranted;
}

abstract class PrayerReminderScheduler {
  bool get supported;
  Future<void> initialize({
    required Future<void> Function(NotificationResponse response) onResponse,
  });
  Future<ReminderPermissionSnapshot> getPermissionSnapshot();
  Future<ReminderPermissionSnapshot> requestPermissions();
  Future<void> cancelAll();
  Future<void> reschedule({
    required List<PrayerDayPlan> plans,
    required LocationSnapshot location,
    required AppSettings settings,
    required DateTime now,
  });
  Future<void> scheduleSnooze({
    required String prayerLabel,
    required DateTime scheduledFor,
    required String locationLabel,
    required String timeZoneId,
  });
}

class LocalPrayerReminderScheduler implements PrayerReminderScheduler {
  LocalPrayerReminderScheduler(this._notifications);

  static const AndroidNotificationChannel _prayerChannel = AndroidNotificationChannel(
    'prayer_reminders',
    'Prayer Reminders',
    description: 'Exact reminders for the five daily prayers.',
    importance: Importance.max,
    playSound: true,
  );
  static const String _darwinCategoryId = 'prayer_reminder';
  static const String _snoozeActionId = 'snooze';
  static const String _openActionId = 'open';

  final FlutterLocalNotificationsPlugin _notifications;
  bool _initialized = false;

  @override
  bool get supported => !kIsWeb && defaultTargetPlatform != TargetPlatform.linux;

  @override
  Future<void> initialize({
    required Future<void> Function(NotificationResponse response) onResponse,
  }) async {
    if (!supported || _initialized) {
      return;
    }

    final notificationCategories = <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        _darwinCategoryId,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(_openActionId, 'Open app'),
          DarwinNotificationAction.plain(_snoozeActionId, 'Snooze'),
        ],
      ),
    ];

    final initializationSettings = InitializationSettings(
      android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: notificationCategories,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: notificationCategories,
      ),
      windows: const WindowsInitializationSettings(
        appName: appBrandName,
        appUserModelId: 'Kerim.Manarah.App.1',
        guid: '6b9c2548-892d-4f21-91a7-e0b6d5c0dd71',
      ),
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onResponse,
      onDidReceiveBackgroundNotificationResponse: _backgroundReminderTap,
    );

    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_prayerChannel);

    _initialized = true;
  }

  @override
  Future<ReminderPermissionSnapshot> getPermissionSnapshot() async {
    if (!supported) {
      return const ReminderPermissionSnapshot(
        supported: false,
        notificationsGranted: false,
        exactAlarmsGranted: false,
        detail: 'This platform does not expose exact local prayer reminders.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final androidPlugin =
            _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        final notificationsGranted = await androidPlugin?.areNotificationsEnabled() ?? true;
        final exactGranted = await androidPlugin?.canScheduleExactNotifications() ?? true;
        return ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: notificationsGranted,
          exactAlarmsGranted: exactGranted,
          detail: notificationsGranted && exactGranted
              ? 'Notifications and exact alarms are available.'
              : !notificationsGranted
                  ? 'Android notifications are blocked.'
                  : 'Exact alarms are blocked for this app.',
        );
      case TargetPlatform.iOS:
        final iosPlugin =
            _notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        final options = await iosPlugin?.checkPermissions();
        return ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: options?.isEnabled ?? false,
          exactAlarmsGranted: true,
          detail: options?.isEnabled == true
              ? 'iPhone notifications are enabled.'
              : 'iPhone notifications are blocked.',
        );
      case TargetPlatform.macOS:
        final macosPlugin =
            _notifications.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
        final options = await macosPlugin?.checkPermissions();
        return ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: options?.isEnabled ?? false,
          exactAlarmsGranted: true,
          detail: options?.isEnabled == true
              ? 'macOS notifications are enabled.'
              : 'macOS notifications are blocked.',
        );
      case TargetPlatform.windows:
        return const ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: true,
          exactAlarmsGranted: true,
          detail: 'Windows local reminders are available.',
        );
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
        return const ReminderPermissionSnapshot(
          supported: false,
          notificationsGranted: false,
          exactAlarmsGranted: false,
          detail: 'This platform does not expose exact local prayer reminders.',
        );
    }
  }

  @override
  Future<ReminderPermissionSnapshot> requestPermissions() async {
    if (!supported) {
      return getPermissionSnapshot();
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final androidPlugin =
            _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        final notificationsGranted =
            await androidPlugin?.requestNotificationsPermission() ?? true;
        final exactAlarmsGranted =
            await androidPlugin?.requestExactAlarmsPermission() ?? true;
        return ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: notificationsGranted,
          exactAlarmsGranted: exactAlarmsGranted,
          detail: notificationsGranted && exactAlarmsGranted
              ? 'Android prayer reminders are ready.'
              : !notificationsGranted
                  ? 'Android notifications are blocked.'
                  : 'Exact alarms are blocked for this app.',
        );
      case TargetPlatform.iOS:
        final iosPlugin =
            _notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        final granted =
            await iosPlugin?.requestPermissions(alert: true, badge: false, sound: true) ?? false;
        return ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: granted,
          exactAlarmsGranted: true,
          detail: granted ? 'iPhone reminders are ready.' : 'iPhone notifications are blocked.',
        );
      case TargetPlatform.macOS:
        final macosPlugin =
            _notifications.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
        final granted =
            await macosPlugin?.requestPermissions(alert: true, badge: false, sound: true) ?? false;
        return ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: granted,
          exactAlarmsGranted: true,
          detail: granted ? 'macOS reminders are ready.' : 'macOS notifications are blocked.',
        );
      case TargetPlatform.windows:
        return const ReminderPermissionSnapshot(
          supported: true,
          notificationsGranted: true,
          exactAlarmsGranted: true,
          detail: 'Windows local reminders are available.',
        );
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
        return getPermissionSnapshot();
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_initialized) {
      return;
    }
    await _notifications.cancelAll();
  }

  @override
  Future<void> reschedule({
    required List<PrayerDayPlan> plans,
    required LocationSnapshot location,
    required AppSettings settings,
    required DateTime now,
  }) async {
    if (!_initialized || !settings.notificationsEnabled) {
      return;
    }

    await cancelAll();

    var id = 4000;
    final zone = tz.getLocation(location.timeZoneId);
    for (final plan in plans) {
      for (final prayer in plan.obligatoryPrayers) {
        final config = settings.perPrayerReminderConfig[prayer.key] ?? PrayerReminderConfig.defaults;
        if (!config.enabled) {
          continue;
        }
        final scheduledAt = prayer.time.subtract(Duration(minutes: config.offsetMinutes));
        if (!scheduledAt.isAfter(now)) {
          continue;
        }
        await _notifications.zonedSchedule(
          id: id,
          title: prayer.label,
          body: config.offsetMinutes == 0
              ? 'It is time for ${prayer.label} in ${location.label}.'
              : '${prayer.label} begins in ${config.offsetMinutes} min in ${location.label}.',
          scheduledDate: tz.TZDateTime(
            zone,
            scheduledAt.year,
            scheduledAt.month,
            scheduledAt.day,
            scheduledAt.hour,
            scheduledAt.minute,
          ),
          notificationDetails: _details(),
          payload: jsonEncode(
            <String, Object>{
              'prayerLabel': prayer.label,
              'locationLabel': location.label,
              'timeZoneId': location.timeZoneId,
            },
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
        id += 1;
      }
    }
  }

  @override
  Future<void> scheduleSnooze({
    required String prayerLabel,
    required DateTime scheduledFor,
    required String locationLabel,
    required String timeZoneId,
  }) async {
    if (!_initialized) {
      return;
    }

    final zone = tz.getLocation(timeZoneId);
    await _notifications.zonedSchedule(
      id: scheduledFor.millisecondsSinceEpoch.remainder(2147483647),
      title: '$prayerLabel reminder',
      body: '$prayerLabel reminder from $locationLabel.',
      scheduledDate: tz.TZDateTime(
        zone,
        scheduledFor.year,
        scheduledFor.month,
        scheduledFor.day,
        scheduledFor.hour,
        scheduledFor.minute,
      ),
      notificationDetails: _details(),
      payload: jsonEncode(
        <String, Object>{
          'prayerLabel': prayerLabel,
          'locationLabel': locationLabel,
          'timeZoneId': timeZoneId,
        },
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_reminders',
        'Prayer Reminders',
        channelDescription: 'Exact reminders for the five daily prayers.',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(_openActionId, 'Open app', showsUserInterface: true),
          AndroidNotificationAction(_snoozeActionId, 'Snooze'),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        categoryIdentifier: _darwinCategoryId,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        categoryIdentifier: _darwinCategoryId,
      ),
      windows: WindowsNotificationDetails(),
    );
  }
}

@pragma('vm:entry-point')
void _backgroundReminderTap(NotificationResponse response) {}
