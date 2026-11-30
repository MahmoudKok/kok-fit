import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/health_categories.dart';
import 'tables/meal_records.dart';
import 'tables/weight_measurements.dart';

part 'kok_database.g.dart';

@DriftDatabase(tables: [WeightMeasurements, HealthCategories, MealRecords])
class KokDatabase extends _$KokDatabase {
  KokDatabase(QueryExecutor executor) : super(executor);

  KokDatabase.native() : this(driftDatabase(name: 'kok_fit'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => transaction(migrator.createAll),
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from != 1 || to != 2) {
        throw UnsupportedError('Unsupported Kok Fit schema change: $from to $to');
      }
      await _upgradeTo2(migrator);
    }),
  );

  Future<void> _upgradeTo2(Migrator migrator) async {
    await migrator.createTable(healthCategories);
    await migrator.createTable(mealRecords);
    await migrator.createIndex(mealRecordsOccurredAtIdx);
    await migrator.createIndex(mealRecordsLocalDateIdx);
  }
}
