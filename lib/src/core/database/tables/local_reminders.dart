import 'package:drift/drift.dart';

class LocalReminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()();
  TextColumn get title => text().nullable()();
  IntColumn get minuteOfDay => integer().check(minuteOfDay.isBetweenValues(0, 1439))();
  IntColumn get weekdayMask => integer().check(weekdayMask.isBetweenValues(1, 127))();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
}
