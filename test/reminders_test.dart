import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/features/reminders/data/drift_reminder_repository.dart';
import 'package:kok_fit/app/features/reminders/domain/reminder.dart';
import 'package:kok_fit/src/core/database/kok_database.dart';

void main() {
  test('recurrence maps Monday through Sunday and compacts a daily rule', () {
    const daily = Reminder(
      category: ReminderCategory.dailyReview,
      minuteOfDay: 20 * 60,
      weekdayMask: Reminder.everyDay,
    );
    const selected = Reminder(
      category: ReminderCategory.weight,
      minuteOfDay: 8 * 60 + 15,
      weekdayMask: 0b1000101,
    );

    expect(daily.scheduleDays, [0]);
    expect(selected.scheduleDays, [1, 3, 7]);
    expect(selected.hour, 8);
    expect(selected.minute, 15);
  });

  test('reminders in the same category can be changed independently', () async {
    final database = KokDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final reminders = DriftReminderRepository(database);
    const morning = Reminder(
      category: ReminderCategory.meal,
      minuteOfDay: 8 * 60,
      weekdayMask: Reminder.everyDay,
    );
    const evening = Reminder(
      category: ReminderCategory.meal,
      minuteOfDay: 18 * 60,
      weekdayMask: Reminder.everyDay,
    );
    await reminders.save(morning);
    await reminders.save(evening);

    final original = await reminders.readAll();
    expect(original, hasLength(2));
    expect(original.every((reminder) => !reminder.enabled), isTrue);
    expect(original.first.id, isNot(original.last.id));

    final changed = Reminder(
      id: original.first.id,
      category: ReminderCategory.custom,
      minuteOfDay: 8 * 60 + 30,
      weekdayMask: 0b0010101,
      title: 'Quiet morning',
      enabled: true,
    );
    await reminders.save(changed);
    expect(await reminders.readAll(), [changed, original.last]);

    await reminders.save(changed.withEnabled(false));
    await reminders.delete(original.last.id!);
    expect(await reminders.readAll(), [changed.withEnabled(false)]);
  });
}
