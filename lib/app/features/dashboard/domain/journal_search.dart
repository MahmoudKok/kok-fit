import '../../logging/domain/record_category.dart';
import '../../logging/domain/record_search.dart';
import '../../logging/domain/record_time.dart';
import 'health_records.dart';

RecordCategory? journalCategory(HealthEntry entry) => switch (entry) {
  MealEntry(:final meal) => meal.draft.category,
  ActivityEntry(:final activity) => activity.draft.category,
  WeightEntry() => null,
};

Iterable<HealthEntry> filterJournalEntries(
  Iterable<HealthEntry> entries, {
  required String query,
  HealthRecordType? type,
  String? categoryId,
  RecordDateRange? range,
  Iterable<String> Function(HealthEntry)? localizedCategoryLabels,
}) sync* {
  final terms = recordSearchTerms(query);
  for (final entry in entries) {
    if (type != null && entry.type != type) continue;
    final category = journalCategory(entry);
    if (categoryId != null && categoryId != category?.id) continue;
    final (date, name, note) = switch (entry) {
      MealEntry(:final meal) => (meal.localDate, meal.draft.name, meal.draft.note),
      ActivityEntry(:final activity) => (activity.localDate, activity.draft.name, activity.draft.note),
      WeightEntry(:final weight) => (weight.localDate, null, weight.draft.note),
    };
    if (range != null && (date.compareTo(range.start) < 0 || date.compareTo(range.end) > 0)) continue;
    if (terms.isEmpty || matchesRecordSearch(terms, [
      name, note, category?.label, category?.id,
      if (localizedCategoryLabels != null) ...localizedCategoryLabels(entry),
    ])) {
      yield entry;
    }
  }
}
