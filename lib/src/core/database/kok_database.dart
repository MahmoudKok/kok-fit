import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/activity_records.dart';
import 'tables/health_categories.dart';
import 'tables/meal_records.dart';
import 'tables/personal_profiles.dart';
import 'tables/weight_measurements.dart';

part 'kok_database.g.dart';

@DriftDatabase(tables: [
  WeightMeasurements,
  HealthCategories,
  MealRecords,
  ActivityRecords,
  PersonalProfiles,
])
class KokDatabase extends _$KokDatabase {
  KokDatabase(QueryExecutor executor) : super(executor);

  KokDatabase.native() : this(driftDatabase(name: 'kok_fit'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => transaction(migrator.createAll),
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from < 1 || from >= to || to != schemaVersion) {
        throw UnsupportedError('Unsupported Kok Fit schema change: $from to $to');
      }
      if (from == 1) await _upgradeTo2(migrator);
      if (from <= 2) await _upgradeTo3(migrator);
      if (from <= 3) await migrator.createTable(personalProfiles);
    }),
  );

  Future<void> _upgradeTo2(Migrator migrator) async {
    await migrator.createTable(healthCategories);
    await migrator.createTable(mealRecords);
    await migrator.createIndex(mealRecordsOccurredAtIdx);
    await migrator.createIndex(mealRecordsLocalDateIdx);
  }

  Future<void> _upgradeTo3(Migrator migrator) async {
    await migrator.createTable(activityRecords);
    await migrator.createIndex(activityRecordsOccurredAtIdx);
    await migrator.createIndex(activityRecordsLocalDateIdx);
  }
}
