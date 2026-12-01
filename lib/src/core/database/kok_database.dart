import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/activity_records.dart';
import 'tables/goal_revisions.dart';
import 'tables/health_categories.dart';
import 'tables/local_reminders.dart';
import 'tables/meal_records.dart';
import 'tables/meal_templates.dart';
import 'tables/personal_profiles.dart';
import 'tables/weight_measurements.dart';

part 'kok_database.g.dart';

@DriftDatabase(tables: [
  WeightMeasurements,
  HealthCategories,
  MealRecords,
  ActivityRecords,
  PersonalProfiles,
  GoalRevisions,
  MealTemplates,
  LocalReminders,
])
class KokDatabase extends _$KokDatabase {
  KokDatabase(super.executor);

  KokDatabase.native() : this(driftDatabase(name: 'kok_fit'));

  @override
  int get schemaVersion => 7;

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
      if (from <= 4) await _upgradeTo5(migrator);
      if (from <= 5) await migrator.createTable(mealTemplates);
      if (from <= 6) await migrator.createTable(localReminders);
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

  Future<void> _upgradeTo5(Migrator migrator) async {
    await migrator.createTable(goalRevisions);
    await migrator.createIndex(goalRevisionsEffectiveDateIdx);
  }
}
