import 'package:drift/drift.dart';

import 'weight_measurements.dart' show UtcTimestampConverter;

@TableIndex.sql('''
  CREATE INDEX meal_records_occurred_at_idx ON meal_records (occurred_at, id)
''')
@TableIndex.sql('''
  CREATE INDEX meal_records_local_date_idx ON meal_records (local_date, occurred_at, id)
''')
class MealRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get categoryId => text()();
  TextColumn get categoryLabel => text()();
  IntColumn get calories => integer().nullable()();
  IntColumn get proteinMilligrams => integer().nullable()();
  IntColumn get carbohydrateMilligrams => integer().nullable()();
  IntColumn get fatMilligrams => integer().nullable()();
  IntColumn get quantityMillis => integer().nullable()();
  TextColumn get quantityUnit => text().nullable()();
  IntColumn get priceMillis => integer().nullable()();
  TextColumn get currency => text().nullable()();
  TextColumn get note => text().nullable()();
  Column<DateTime> get occurredAt => integer().map(const UtcTimestampConverter())();
  TextColumn get localDate => text()();
  IntColumn get utcOffsetMinutes => integer()();
  Column<DateTime> get createdAt => integer().map(const UtcTimestampConverter())();
  Column<DateTime> get updatedAt => integer().map(const UtcTimestampConverter())();

  @override
  List<String> get customConstraints => [
    "CHECK (length(trim(name)) > 0 AND length(trim(category_label)) > 0)",
    'CHECK (calories >= 0 AND protein_milligrams >= 0 '
        'AND carbohydrate_milligrams >= 0 AND fat_milligrams >= 0)',
    'CHECK (quantity_millis > 0 AND (quantity_millis IS NULL) = (quantity_unit IS NULL))',
    'CHECK (price_millis >= 0 AND (price_millis IS NULL) = (currency IS NULL))',
    "CHECK (currency IS NULL OR currency GLOB '[A-Z][A-Z][A-Z]')",
    "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' "
        "AND date(local_date, '+0 days') IS local_date)",
  ];
}
