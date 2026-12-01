import 'package:drift/drift.dart';

import '../../../../src/core/database/kok_database.dart';
import '../domain/reminder.dart';
import '../domain/reminder_repository.dart';

class DriftReminderRepository implements ReminderRepository {
  DriftReminderRepository(this._database);

  final KokDatabase _database;

  @override
  Future<List<Reminder>> readAll() async {
    final query = _database.select(_database.localReminders)
      ..orderBy([(row) => OrderingTerm.asc(row.minuteOfDay), (row) => OrderingTerm.asc(row.id)]);
    return List.unmodifiable((await query.get()).map((row) => Reminder(
      id: row.id,
      category: ReminderCategory.values.byName(row.category),
      title: row.title,
      minuteOfDay: row.minuteOfDay,
      weekdayMask: row.weekdayMask,
      enabled: row.enabled,
    )));
  }

  @override
  Future<void> save(Reminder reminder) async {
    final values = LocalRemindersCompanion.insert(
      category: reminder.category.name,
      title: Value(reminder.title),
      minuteOfDay: reminder.minuteOfDay,
      weekdayMask: reminder.weekdayMask,
      enabled: Value(reminder.enabled),
    );
    final id = reminder.id;
    if (id == null) {
      await _database.into(_database.localReminders).insert(values);
    } else {
      await (_database.update(_database.localReminders)..where((row) => row.id.equals(id)))
          .write(values);
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_database.delete(_database.localReminders)..where((row) => row.id.equals(id))).go();
  }
}
