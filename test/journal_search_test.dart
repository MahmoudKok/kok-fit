import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/features/activity/domain/entities/activity.dart';
import 'package:kok_fit/app/features/dashboard/domain/health_records.dart';
import 'package:kok_fit/app/features/dashboard/domain/journal_search.dart';
import 'package:kok_fit/app/features/logging/domain/record_category.dart';
import 'package:kok_fit/app/features/logging/domain/record_time.dart';
import 'package:kok_fit/app/features/logging/presentation/logging_request.dart';
import 'package:kok_fit/app/features/nutrition/domain/entities/meal.dart';
import 'package:kok_fit/app/features/weight/domain/entities/weight_measurement.dart';

void main() {
  final time = RecordTime(DateTime.utc(2026, 11, 30, 23), 180);
  final meal = MealEntry(Meal(id: 1, draft: MealDraft(
    name: 'إِفْطَار', category: RecordCategory('breakfast', 'Breakfast'),
    time: time, note: 'With COFFEE',
  ), localDate: time.localDate, createdAt: time.utc, updatedAt: time.utc));
  final activity = ActivityEntry(Activity(id: 1, draft: ActivityDraft(
    name: 'Morning Walk', category: RecordCategory('walking', 'Walking'),
    time: time, durationMinutes: 45, note: 'في الحديقة',
  ), localDate: time.localDate, createdAt: time.utc, updatedAt: time.utc));
  final weight = WeightEntry(WeightMeasurement(id: 1, draft: WeightDraft(
    grams: 80000, time: time, note: 'Morning',
  ), localDate: time.localDate, createdAt: time.utc, updatedAt: time.utc));
  final entries = [meal, activity, weight];

  test('matches normalized Arabic and English across names, categories and notes', () {
    expect(filterJournalEntries(entries, query: 'افطار coffee'), [meal]);
    expect(filterJournalEntries(entries, query: 'mORNING الحديقة'), [activity]);
    expect(filterJournalEntries(entries, query: 'فطور',
      localizedCategoryLabels: (_) => ['فطور'], type: HealthRecordType.meal), [meal]);
    expect(meal.meal.draft.name, 'إِفْطَار');
  });

  test('date range, type, category and text all apply together', () {
    final day = RecordDateRange.day(DateTime(2026, 12, 1));
    expect(filterJournalEntries(entries, query: 'WALK', type: HealthRecordType.activity,
      categoryId: 'walking', range: day), [activity]);
    expect(filterJournalEntries(entries, query: 'WALK', type: HealthRecordType.meal,
      categoryId: 'walking', range: day), isEmpty);
    expect(filterJournalEntries(entries, query: 'WALK', type: HealthRecordType.activity,
      range: RecordDateRange.day(DateTime(2026, 11, 30))), isEmpty);
    expect(filterJournalEntries(entries, query: 'morning', type: HealthRecordType.weight), [weight]);
  });

  test('repeat starts with a new identifier and current clock on the selected date', () {
    final selected = DateTime.utc(2026, 12, 1);
    final now = DateTime(2026, 12, 4, 17, 26, 13);
    final request = LoggingRequest(date: selected, activitySeed: activity.activity.draft);
    final repeatedTime = request.initialTime(now: now);
    expect(request.id, isNull);
    expect(repeatedTime.localDate, '2026-12-01');
    expect(repeatedTime.wallTime.hour, 17);
    expect(repeatedTime.wallTime.minute, 26);
    expect(repeatedTime.wallTime.second, 13);
    expect(request.activitySeed?.time, time);
  });
}
