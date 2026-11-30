import 'package:drift/drift.dart';

class HealthCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get label => text()();

  @override
  List<Set<Column>> get uniqueKeys => [{kind, label}];
}
