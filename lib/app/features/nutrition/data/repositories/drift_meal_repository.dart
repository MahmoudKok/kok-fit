import 'package:drift/drift.dart';

import '../../../../../src/core/database/drift_custom_categories.dart';
import '../../../../../src/core/database/kok_database.dart';
import '../../../../../src/core/database/record_queries.dart';
import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';

class DriftMealRepository implements MealRepository {
  DriftMealRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      categories = DriftCustomCategories(_db, 'meal');

  final KokDatabase _db;
  final DateTime Function() _clock;

  @override
  final DriftCustomCategories categories;

  @override
  Future<int> create(MealDraft draft, {RecordCategory? copiedCategory}) =>
      recordWrite(() => _db.transaction(() async {
    final category = await categories.snapshot(draft.category,
      existing: copiedCategory == draft.category ? copiedCategory : null);
    final now = _clock().toUtc();
    return _db.into(_db.mealRecords).insert(
      _values(draft, category, now).copyWith(createdAt: Value(now)),
    );
  }));

  @override
  Future<Meal> read(int id) => recordWrite(() async => _entity(await _read(id)));

  Future<MealRecord> _read(int id) async => requireRecord(
    await (_db.select(_db.mealRecords)..where((table) => table.id.equals(id))).getSingleOrNull(),
  );

  @override
  Future<void> update(int id, MealDraft draft) => recordWrite(() => _db.transaction(() async {
    final old = await _read(id);
    final category = await categories.snapshot(
      draft.category, existing: RecordCategory(old.categoryId, old.categoryLabel),
    );
    final query = _db.update(_db.mealRecords)..where((table) => table.id.equals(id));
    requireChanged(await query.write(_values(draft, category, _clock().toUtc())));
  }));

  @override
  Future<void> delete(int id) => recordWrite(() async {
    final query = _db.delete(_db.mealRecords)..where((table) => table.id.equals(id));
    requireChanged(await query.go());
  });

  @override
  Stream<List<Meal>> watchHistory({int? limit}) => _watch(limit: limit);

  @override
  Stream<List<Meal>> watchRange(RecordDateRange range) => _watch(range: range);

  Stream<List<Meal>> _watch({RecordDateRange? range, int? limit}) {
    final query = _db.select(_db.mealRecords);
    if (range != null) {
      query.where((table) => table.localDate.isBetweenValues(range.start, range.end));
    }
    orderRecords(query, (table) => table.occurredAt, (table) => table.id);
    if (limit != null) query.limit(limit);
    return recordWatch(query.watch().map((rows) => rows.map(_entity).toList()));
  }

  MealRecordsCompanion _values(MealDraft draft, RecordCategory category, DateTime now) =>
      MealRecordsCompanion(
        name: Value(draft.name),
        categoryId: Value(category.id),
        categoryLabel: Value(category.label),
        calories: Value(draft.calories),
        proteinMilligrams: Value(draft.proteinMilligrams),
        carbohydrateMilligrams: Value(draft.carbohydrateMilligrams),
        fatMilligrams: Value(draft.fatMilligrams),
        quantityMillis: Value(draft.quantityMillis),
        quantityUnit: Value(draft.quantityUnit),
        priceMillis: Value(draft.priceMillis),
        currency: Value(draft.currency),
        note: Value(draft.note),
        occurredAt: Value(draft.time.utc),
        localDate: Value(draft.time.localDate),
        utcOffsetMinutes: Value(draft.time.utcOffsetMinutes),
        updatedAt: Value(now),
      );

  Meal _entity(MealRecord row) => Meal(
    id: row.id,
    draft: MealDraft(
      name: row.name,
      category: RecordCategory(row.categoryId, row.categoryLabel),
      calories: row.calories,
      proteinMilligrams: row.proteinMilligrams,
      carbohydrateMilligrams: row.carbohydrateMilligrams,
      fatMilligrams: row.fatMilligrams,
      quantityMillis: row.quantityMillis,
      quantityUnit: row.quantityUnit,
      priceMillis: row.priceMillis,
      currency: row.currency,
      note: row.note,
      time: RecordTime(row.occurredAt, row.utcOffsetMinutes),
    ),
    localDate: row.localDate,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
