import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';
import '../entities/meal.dart';

abstract interface class MealRepository {
  CustomCategories get categories;

  Future<int> create(MealDraft draft, {RecordCategory? copiedCategory});
  Future<Meal> read(int id);
  Future<void> update(int id, MealDraft draft);
  Future<void> delete(int id);

  Stream<List<Meal>> watchHistory({int? limit});
  Stream<List<Meal>> watchRange(RecordDateRange range);
}
