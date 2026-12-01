import 'package:equatable/equatable.dart';

enum ReminderCategory { weight, meal, activity, dailyReview, weeklyReview, custom }

class Reminder extends Equatable {
  const Reminder({
    this.id,
    required this.category,
    this.title,
    required this.minuteOfDay,
    required this.weekdayMask,
    this.enabled = false,
  }) : assert(minuteOfDay >= 0 && minuteOfDay < 1440),
       assert(weekdayMask > 0 && weekdayMask <= everyDay);

  static const everyDay = 127;

  final int? id;
  final ReminderCategory category;
  final String? title;
  final int minuteOfDay;
  final int weekdayMask;
  final bool enabled;

  int get hour => minuteOfDay ~/ 60;
  int get minute => minuteOfDay % 60;

  bool includes(int isoWeekday) => weekdayMask & (1 << (isoWeekday - 1)) != 0;

  // A daily rule needs only one pending request. Weekly rules use one per day.
  Iterable<int> get scheduleDays => weekdayMask == everyDay
      ? const [0]
      : Iterable<int>.generate(7, (index) => index + 1).where(includes);

  Reminder withEnabled(bool value) => Reminder(
    id: id,
    category: category,
    title: title,
    minuteOfDay: minuteOfDay,
    weekdayMask: weekdayMask,
    enabled: value,
  );

  @override
  List<Object?> get props => [id, category, title, minuteOfDay, weekdayMask, enabled];
}
