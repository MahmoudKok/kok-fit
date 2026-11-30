import 'package:equatable/equatable.dart';

import '../../domain/record_category.dart';
import '../../domain/record_time.dart';

class CategoryState extends Equatable {
  const CategoryState({
    this.categories = const [],
    this.selected,
    this.saving = false,
    this.watchFailed = false,
    this.issue,
  });

  final List<RecordCategory> categories;
  final RecordCategory? selected;
  final bool saving;
  final bool watchFailed;
  final RecordIssue? issue;

  CategoryState copyWith({
    List<RecordCategory>? categories,
    RecordCategory? selected,
    bool? saving,
    bool? watchFailed,
    RecordIssue? issue,
  }) => CategoryState(
    categories: categories == null ? this.categories : List.unmodifiable(categories),
    selected: selected ?? this.selected,
    saving: saving ?? this.saving,
    watchFailed: watchFailed ?? this.watchFailed,
    issue: issue,
  );

  @override
  List<Object?> get props => [categories, selected, saving, watchFailed, issue];
}
