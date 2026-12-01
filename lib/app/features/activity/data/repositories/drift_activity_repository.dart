import 'package:drift/drift.dart';

import '../../../../../src/core/database/drift_custom_categories.dart';
import '../../../../../src/core/database/kok_database.dart';
import '../../../../../src/core/database/record_queries.dart';
import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';
import '../../domain/entities/activity.dart';
import '../../domain/repositories/activity_repository.dart';

class DriftActivityRepository implements ActivityRepository {
  DriftActivityRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      categories = DriftCustomCategories(_db, 'activity');

  final KokDatabase _db;
  final DateTime Function() _clock;

  @override
  final DriftCustomCategories categories;

  @override
  Future<int> create(ActivityDraft draft, {RecordCategory? copiedCategory}) =>
      recordWrite(() => _db.transaction(() async {
    final category = await categories.snapshot(draft.category,
      existing: copiedCategory == draft.category ? copiedCategory : null);
    final now = _clock().toUtc();
    return _db.into(_db.activityRecords).insert(
      _values(draft, category, now).copyWith(createdAt: Value(now)),
    );
  }));

  @override
  Future<Activity> read(int id) => recordWrite(() async => _entity(await _read(id)));

  Future<ActivityRecord> _read(int id) async => requireRecord(
    await (_db.select(_db.activityRecords)..where((table) => table.id.equals(id))).getSingleOrNull(),
  );

  @override
  Future<void> update(int id, ActivityDraft draft) => recordWrite(() => _db.transaction(() async {
    final old = await _read(id);
    final category = await categories.snapshot(
      draft.category, existing: RecordCategory(old.categoryId, old.categoryLabel),
    );
    final query = _db.update(_db.activityRecords)..where((table) => table.id.equals(id));
    requireChanged(await query.write(_values(draft, category, _clock().toUtc())));
  }));

  @override
  Future<void> delete(int id) => recordWrite(() async {
    final query = _db.delete(_db.activityRecords)..where((table) => table.id.equals(id));
    requireChanged(await query.go());
  });

  @override
  Stream<List<Activity>> watchHistory({int? limit}) => _watch(limit: limit);

  @override
  Stream<List<Activity>> watchRange(RecordDateRange range) => _watch(range: range);

  Stream<List<Activity>> _watch({RecordDateRange? range, int? limit}) {
    final query = _db.select(_db.activityRecords);
    if (range != null) {
      query.where((table) => table.localDate.isBetweenValues(range.start, range.end));
    }
    orderRecords(query, (table) => table.occurredAt, (table) => table.id);
    if (limit != null) query.limit(limit);
    return recordWatch(query.watch().map((rows) => rows.map(_entity).toList()));
  }

  ActivityRecordsCompanion _values(ActivityDraft draft, RecordCategory category, DateTime now) =>
      ActivityRecordsCompanion(
        name: Value(draft.name),
        categoryId: Value(category.id),
        categoryLabel: Value(category.label),
        durationMinutes: Value(draft.durationMinutes),
        caloriesBurned: Value(draft.caloriesBurned),
        distanceMetres: Value(draft.distanceMetres),
        intensity: Value(draft.intensity?.name),
        note: Value(draft.note),
        occurredAt: Value(draft.time.utc),
        localDate: Value(draft.time.localDate),
        utcOffsetMinutes: Value(draft.time.utcOffsetMinutes),
        updatedAt: Value(now),
      );

  Activity _entity(ActivityRecord row) => Activity(
    id: row.id,
    draft: ActivityDraft(
      name: row.name,
      category: RecordCategory(row.categoryId, row.categoryLabel),
      durationMinutes: row.durationMinutes,
      caloriesBurned: row.caloriesBurned,
      distanceMetres: row.distanceMetres,
      intensity: row.intensity == null ? null : ActivityIntensity.values.byName(row.intensity!),
      note: row.note,
      time: RecordTime(row.occurredAt, row.utcOffsetMinutes),
    ),
    localDate: row.localDate,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
