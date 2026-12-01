import '../entities/meal.dart';
import '../entities/meal_template.dart';

abstract interface class MealTemplateRepository {
  Stream<List<MealTemplate>> watch({bool favoritesOnly = false, int? limit});
  Future<MealTemplate> read(int id);
  Future<int> create(MealDetails details, {bool favorite = false});
  Future<void> update(int id, MealDetails details);
  Future<void> setFavorite(int id, bool favorite);
  Future<void> delete(int id);
}
