import 'reminder.dart';

enum ReminderDelivery { available, permissionNeeded, unsupported, limitReached, failed }

typedef ReminderNotificationCopy = ({
  String language,
  String title,
  String body,
  String channelName,
});

abstract interface class ReminderNotifications {
  Stream<ReminderCategory> get taps;

  Future<ReminderDelivery> reconcile(
    List<Reminder> reminders,
    ReminderNotificationCopy copy, {
    bool requestPermission = false,
  });

  Future<void> openSettings();
}
