import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/weight_measurements.dart';

part 'kok_database.g.dart';

@DriftDatabase(tables: [WeightMeasurements])
class KokDatabase extends _$KokDatabase {
  KokDatabase(QueryExecutor executor) : super(executor);

  KokDatabase.native() : this(driftDatabase(name: 'kok_fit'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => transaction(migrator.createAll),
    onUpgrade: (_, from, to) async {
      throw UnsupportedError('Unsupported Kok Fit schema change: $from to $to');
    },
  );
}
