import 'package:drift/drift.dart';

import '../../../../../src/core/database/kok_database.dart';
import '../../../../../src/core/database/record_queries.dart';
import '../../../logging/domain/record_category.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_template.dart';
import '../../domain/repositories/meal_template_repository.dart';

final class DriftMealTemplateRepository implements MealTemplateRepository {
  DriftMealTemplateRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final KokDatabase _db;
  final DateTime Function() _clock;

  @override
  Stream<List<MealTemplate>> watch({bool favoritesOnly = false, int? limit}) {
    final query = _db.select(_db.mealTemplates)..orderBy([
      (row) => OrderingTerm.desc(row.favorite),
      (row) => OrderingTerm.desc(row.updatedAt),
      (row) => OrderingTerm.desc(row.id),
    ]);
    if (favoritesOnly) query.where((row) => row.favorite.equals(true));
    if (limit != null) query.limit(limit);
    return recordWatch(query.watch().map((rows) => rows.map(_entity).toList()));
  }

  @override
  Future<MealTemplate> read(int id) => recordWrite(() async {
    final query = _db.select(_db.mealTemplates)..where((row) => row.id.equals(id));
    return _entity(requireRecord(await query.getSingleOrNull()));
  });

  @override
  Future<int> create(MealDetails details, {bool favorite = false}) => recordWrite(() async {
    final now = _clock().toUtc();
    return _db.into(_db.mealTemplates).insert(_values(details, now).copyWith(
      createdAt: Value(now), favorite: Value(favorite),
    ));
  });

  @override
  Future<void> update(int id, MealDetails details) => recordWrite(() async {
    final query = _db.update(_db.mealTemplates)..where((row) => row.id.equals(id));
    requireChanged(await query.write(_values(details, _clock().toUtc())));
  });

  @override
  Future<void> setFavorite(int id, bool favorite) => recordWrite(() async {
    final query = _db.update(_db.mealTemplates)..where((row) => row.id.equals(id));
    requireChanged(await query.write(MealTemplatesCompanion(
      favorite: Value(favorite), updatedAt: Value(_clock().toUtc()),
    )));
  });

  @override
  Future<void> delete(int id) => recordWrite(() async {
    final query = _db.delete(_db.mealTemplates)..where((row) => row.id.equals(id));
    requireChanged(await query.go());
  });

  MealTemplatesCompanion _values(MealDetails details, DateTime now) => MealTemplatesCompanion(
    name: Value(details.name), categoryId: Value(details.category.id),
    categoryLabel: Value(details.category.label), calories: Value(details.calories),
    proteinMilligrams: Value(details.proteinMilligrams),
    carbohydrateMilligrams: Value(details.carbohydrateMilligrams), fatMilligrams: Value(details.fatMilligrams),
    quantityMillis: Value(details.quantityMillis), quantityUnit: Value(details.quantityUnit),
    priceMillis: Value(details.priceMillis), currency: Value(details.currency), note: Value(details.note),
    updatedAt: Value(now),
  );

  MealTemplate _entity(MealTemplateRow row) => MealTemplate(
    id: row.id, favorite: row.favorite, createdAt: row.createdAt, updatedAt: row.updatedAt,
    details: MealDetails(
      name: row.name, category: RecordCategory(row.categoryId, row.categoryLabel),
      calories: row.calories, proteinMilligrams: row.proteinMilligrams,
      carbohydrateMilligrams: row.carbohydrateMilligrams, fatMilligrams: row.fatMilligrams,
      quantityMillis: row.quantityMillis, quantityUnit: row.quantityUnit,
      priceMillis: row.priceMillis, currency: row.currency, note: row.note,
    ),
  );
}
