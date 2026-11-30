import 'package:drift/drift.dart';

import '../../../app/features/logging/domain/record_category.dart';
import '../../../app/features/logging/domain/record_time.dart';
import 'kok_database.dart';
import 'record_queries.dart';

class DriftCustomCategories implements CustomCategories {
  DriftCustomCategories(this._db, this._kind);

  final KokDatabase _db;
  final String _kind;

  @override
  Stream<List<RecordCategory>> watch() {
    final query = _db.select(_db.healthCategories)
      ..where((table) => table.kind.equals(_kind))
      ..orderBy([(table) => OrderingTerm.asc(table.id)]);
    return recordWatch(query.watch().map((rows) => [
      for (final row in rows) RecordCategory(RecordCategory.customId(row.id), row.label),
    ]));
  }

  @override
  Future<RecordCategory> create(String label) => recordWrite(() async {
    final name = requiredRecordText(label);
    final table = _db.healthCategories;
    return _db.transaction(() async {
      await _db.into(table).insert(
        HealthCategoriesCompanion.insert(kind: _kind, label: name),
        mode: InsertMode.insertOrIgnore,
      );
      final row = await (_db.select(table)
        ..where((t) => t.kind.equals(_kind) & t.label.equals(name))).getSingle();
      return RecordCategory(RecordCategory.customId(row.id), row.label);
    });
  });

  @override
  Future<void> rename(String id, String label) => recordWrite(() async {
    final name = requiredRecordText(label);
    final category = RecordCategory(id, name);
    final key = category.customKey;
    if (key == null) throw const RecordFailure(RecordIssue.invalid);
    await _db.transaction(() async {
      final table = _db.healthCategories;
      final match = await (_db.select(table)..where((t) =>
        t.kind.equals(_kind) & t.label.equals(name) & t.id.equals(key).not(),
      )).getSingleOrNull();
      if (match != null) throw const RecordFailure(RecordIssue.invalid);
      final query = _db.update(table)
        ..where((t) => t.kind.equals(_kind) & t.id.equals(key));
      requireChanged(await query.write(HealthCategoriesCompanion(label: Value(name))));
    });
  });

  Future<RecordCategory> snapshot(RecordCategory selected, {RecordCategory? existing}) async {
    if (selected.id == existing?.id) return existing!;
    final key = selected.customKey;
    if (key == null) return selected;
    final query = _db.select(_db.healthCategories)
      ..where((table) => table.kind.equals(_kind) & table.id.equals(key));
    final row = requireRecord(await query.getSingleOrNull());
    return RecordCategory(RecordCategory.customId(row.id), row.label);
  }
}
