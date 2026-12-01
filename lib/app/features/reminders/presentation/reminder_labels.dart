import 'package:easy_localization/easy_localization.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../domain/reminder.dart';

extension ReminderCategoryLabels on ReminderCategory {
  String get label => switch (this) {
    ReminderCategory.weight => LocaleKeys.reminders_weight,
    ReminderCategory.meal => LocaleKeys.reminders_meal,
    ReminderCategory.activity => LocaleKeys.reminders_activity,
    ReminderCategory.dailyReview => LocaleKeys.reminders_daily_review,
    ReminderCategory.weeklyReview => LocaleKeys.reminders_weekly_review,
    ReminderCategory.custom => LocaleKeys.reminders_custom,
  };

  KokIconRole get icon => switch (this) {
    ReminderCategory.weight => KokIconRole.weight,
    ReminderCategory.meal => KokIconRole.nutrition,
    ReminderCategory.activity => KokIconRole.activity,
    ReminderCategory.dailyReview => KokIconRole.journal,
    ReminderCategory.weeklyReview => KokIconRole.progress,
    ReminderCategory.custom => KokIconRole.reminders,
  };

  KokTone get tone => switch (this) {
    ReminderCategory.weight => KokTone.weight,
    ReminderCategory.meal => KokTone.nutrition,
    ReminderCategory.activity => KokTone.activity,
    _ => KokTone.information,
  };
}

// 1 January 2024 was Monday. Use a fixed UTC week to format weekday names.
DateTime reminderWeekday(int isoWeekday) => DateTime.utc(2024, 1, isoWeekday);

String reminderTimeLabel(int minuteOfDay, String locale) {
  final digits = NumberFormat('00', locale);
  return '${digits.format(minuteOfDay ~/ 60)}:${digits.format(minuteOfDay % 60)}';
}
