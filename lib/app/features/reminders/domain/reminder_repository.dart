import 'reminder.dart';

abstract interface class ReminderRepository {
  Future<List<Reminder>> readAll();
  Future<void> save(Reminder reminder);
  Future<void> delete(int id);
}
