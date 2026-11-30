import 'package:drift/drift.dart';

@TableIndex.sql('''
  CREATE INDEX IF NOT EXISTS weight_measurements_measured_at_idx
  ON weight_measurements (measured_at)
''')
@TableIndex.sql('''
  CREATE INDEX IF NOT EXISTS weight_measurements_local_date_idx
  ON weight_measurements (local_date)
''')
class WeightMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get weightGrams => integer().customConstraint(
    "NOT NULL CHECK (typeof(weight_grams) = 'integer' AND weight_grams > 0)",
  )();

  Column<DateTime> get measuredAt =>
      integer().map(const UtcTimestampConverter())();

  TextColumn get localDate => text().customConstraint(
    'NOT NULL CHECK ('
    "local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' "
    "AND date(local_date, '+0 days') IS local_date)",
  )();

  IntColumn get utcOffsetMinutes => integer()();

  TextColumn get note => text().nullable()();

  Column<DateTime> get createdAt =>
      integer().map(const UtcTimestampConverter())();

  Column<DateTime> get updatedAt =>
      integer().map(const UtcTimestampConverter())();
}

class UtcTimestampConverter extends TypeConverter<DateTime, int> {
  const UtcTimestampConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}
