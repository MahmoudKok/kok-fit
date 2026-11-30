import '../../domain/record_category.dart';

sealed class CategoryEvent {
  const CategoryEvent();
}

final class CategoriesWatched extends CategoryEvent {
  const CategoriesWatched();
}

final class CategoryChosen extends CategoryEvent {
  const CategoryChosen(this.category);

  final RecordCategory category;
}

final class CategoryNamed extends CategoryEvent {
  const CategoryNamed(this.label, {this.id});

  final String label;
  final String? id;
}
