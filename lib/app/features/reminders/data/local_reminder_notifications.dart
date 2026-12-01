import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder.dart';
import '../domain/reminder_notifications.dart';

class LocalReminderNotifications implements ReminderNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<ReminderCategory>.broadcast();
  Future<void>? _initialization;

  static const _prefix = 'kok-fit-reminder|';
  static const _channelId = 'kok_fit_reminders';
  static const _platform = MethodChannel('kok_fit/reminders');
  static const _iosPendingLimit = 64;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  @override
  Stream<ReminderCategory> get taps => _taps.stream;

  void _onTap(NotificationResponse response) {
    if (response.notificationResponseType == NotificationResponseType.selectedNotification) {
      _publishTap(response.payload);
    }
  }

  void _publishTap(String? payload) {
    if (payload == null || !payload.startsWith(_prefix)) return;
    final name = payload.substring(_prefix.length).split('|').first;
    for (final category in ReminderCategory.values) {
      if (category.name == name) {
        _taps.add(category);
        return;
      }
    }
  }

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_reminder'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          defaultPresentBadge: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onTap,
    );
    if (initialized == false) throw StateError('Notification initialization failed');
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final scenePayload = _ios == null
        ? null
        : await _platform.invokeMethod<String>('takeLaunchPayload');
    final response = launch?.notificationResponse;
    if (launch?.didNotificationLaunchApp == true && response != null) {
      _onTap(response);
    } else {
      _publishTap(scenePayload);
    }
  }

  Future<bool> _permission({required bool request}) async {
    final android = _android;
    if (android != null) {
      if (request && await android.areNotificationsEnabled() != true) {
        await android.requestNotificationsPermission();
      }
      if (await android.areNotificationsEnabled() != true) return false;
      final channels = await android.getNotificationChannels();
      return channels?.every((channel) =>
        channel.id != _channelId || channel.importance != Importance.none) ?? true;
    }
    final ios = _ios!;
    if (request && !await _iosPermission(ios)) {
      await ios.requestPermissions(alert: true, sound: true);
    }
    return _iosPermission(ios);
  }

  Future<bool> _iosPermission(IOSFlutterLocalNotificationsPlugin ios) async {
    final options = await ios.checkPermissions();
    return options != null &&
        (options.isProvisionalEnabled || (options.isEnabled && options.isAlertEnabled));
  }

  @override
  Future<void> openSettings() async {
    if (await _platform.invokeMethod<bool>('openSettings') != true) {
      throw StateError('Notification settings unavailable');
    }
  }

  @override
  Future<ReminderDelivery> reconcile(
    List<Reminder> reminders,
    ReminderNotificationCopy copy, {
    bool requestPermission = false,
  }) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS)) {
      return ReminderDelivery.unsupported;
    }

    try {
      await (_initialization ??= _initialize());
    } catch (_) {
      _initialization = null;
      rethrow;
    }

    final enabled = reminders.where((reminder) => reminder.enabled).toList()
      ..sort((a, b) => a.id!.compareTo(b.id!));
    final allowed = await _permission(request: requestPermission && enabled.isNotEmpty);
    final pending = await _plugin.pendingNotificationRequests();
    final owned = {for (final item in pending)
      if (item.payload?.startsWith(_prefix) ?? false) item.id: item};
    if (!allowed || enabled.isEmpty) {
      for (final id in owned.keys) {
        await _plugin.cancel(id: id);
      }
      return allowed ? ReminderDelivery.available : ReminderDelivery.permissionNeeded;
    }

    final zoneName = await _platform.invokeMethod<String>('timeZone');
    if (zoneName == null) throw StateError('Device time zone unavailable');
    final zone = tz.getLocation(zoneName);
    final desired = <int, ({Reminder reminder, int weekday, String payload})>{};
    final otherRequests = pending.length - owned.length;
    var limitReached = false;
    for (final reminder in enabled) {
      final days = reminder.scheduleDays.toList();
      if (_ios != null && otherRequests + desired.length + days.length > _iosPendingLimit) {
        limitReached = true;
        continue;
      }
      for (final weekday in days) {
        final id = reminder.id! * 8 + weekday;
        if (id > 0x7fffffff) throw StateError('Reminder ID exceeds notification range');
        final payload = '$_prefix${reminder.category.name}|${reminder.minuteOfDay}|'
            '$weekday|${zone.name}|${copy.language}';
        desired[id] = (reminder: reminder, weekday: weekday, payload: payload);
      }
    }

    // Replace changed rules before adding requests, leaving matching schedules intact.
    for (final entry in owned.entries.toList()) {
      if (desired[entry.key]?.payload != entry.value.payload ||
          entry.value.title != copy.title || entry.value.body != copy.body) {
        await _plugin.cancel(id: entry.key);
        owned.remove(entry.key);
      }
    }
    await _android?.createNotificationChannel(AndroidNotificationChannel(
      _channelId, copy.channelName,
    ));
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      copy.channelName,
      visibility: NotificationVisibility.private,
    );
    for (final entry in desired.entries) {
      if (owned.containsKey(entry.key)) continue;
      final rule = entry.value;
      await _plugin.zonedSchedule(
        id: entry.key,
        title: copy.title,
        body: copy.body,
        payload: rule.payload,
        scheduledDate: _nextOccurrence(tz.TZDateTime.now(zone), rule.reminder, rule.weekday),
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(presentBadge: false),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: rule.weekday == 0
            ? DateTimeComponents.time
            : DateTimeComponents.dayOfWeekAndTime,
      );
    }

    return limitReached ? ReminderDelivery.limitReached : ReminderDelivery.available;
  }

  tz.TZDateTime _nextOccurrence(tz.TZDateTime now, Reminder reminder, int weekday) {
    // Use a UTC calendar for weekday arithmetic. The requested hour stays a
    // wall-clock time when the local day is shorter or longer than 24 hours.
    var date = DateTime.utc(now.year, now.month, now.day);
    if (weekday != 0) date = date.add(Duration(days: (weekday - date.weekday) % 7));
    final interval = Duration(days: weekday == 0 ? 1 : 7);
    while (true) {
      final time = tz.TZDateTime(
        now.location, date.year, date.month, date.day, reminder.hour, reminder.minute,
      );
      // A DST gap can normalize the requested time. Do not anchor the
      // repeating rule to that normalized hour or to a different weekday.
      if (time.isAfter(now) && time.day == date.day &&
          time.hour == reminder.hour && time.minute == reminder.minute) {
        return time;
      }
      date = date.add(interval);
    }
  }

  Future<void> dispose() => _taps.close();
}
