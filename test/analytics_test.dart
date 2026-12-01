import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/features/activity/domain/entities/activity.dart';
import 'package:kok_fit/app/features/analytics/domain/analytics_period.dart';
import 'package:kok_fit/app/features/analytics/domain/health_analytics.dart';
import 'package:kok_fit/app/features/dashboard/domain/health_records.dart';
import 'package:kok_fit/app/features/goals/domain/entities/goal_revision.dart';
import 'package:kok_fit/app/features/logging/domain/record_category.dart';
import 'package:kok_fit/app/features/logging/domain/record_time.dart';
import 'package:kok_fit/app/features/nutrition/domain/entities/meal.dart';

final _category = RecordCategory('lunch', 'Lunch');

Meal _meal(int id, int day, {int? energy, int? protein, int? price, String? currency}) {
  final time = RecordTime(DateTime.utc(2024, 3, day - 1, 23), 180);
  return Meal(id: id,
    draft: MealDraft(name: 'Soup', category: _category, time: time, calories: energy,
      proteinMilligrams: protein, priceMillis: price, currency: currency),
    localDate: time.localDate, createdAt: time.utc, updatedAt: time.utc);
}

HealthRecords _records(List<Meal> meals, [List<Activity> activities = const []]) =>
    HealthRecords(meals: meals, activities: activities, weights: []);

void main() {
  const calculator = AnalyticsCalculator();
  final period = AnalyticsPeriod.custom(DateTime(2024, 3, 10), DateTime(2024, 3, 15),
    firstWeekday: DateTime.monday);

  test('calendar boundaries are inclusive and week starts follow locale', () {
    final day = DateTime(2024, 3, 10, 23);
    final week = AnalyticsPeriod.containing(AnalyticsPeriodKind.week, day, firstWeekday: 1);
    expect(week.range.start, '2024-03-04');
    expect(week.range.end, '2024-03-10');
    expect(week.move(1).range.start, '2024-03-11');
    final month = AnalyticsPeriod.containing(AnalyticsPeriodKind.month, DateTime(2024, 2, 1),
      firstWeekday: 1);
    expect(month.days, 29);
    expect(month.move(1).range.end, '2024-03-31');
    expect(period.days, 6);
    expect(period.contains('2024-03-15'), isTrue);
    expect(period.contains('2024-03-16'), isFalse);
  });

  test('empty days and unknown quantities stay distinct from logged zero', () {
    final empty = calculator.calculate(period, _records([]), []);
    expect(empty.nutrition.calories.value, isNull);
    expect(empty.nutrition.averageKnownDailyIntake, isNull);
    expect(empty.expenses, isEmpty);
    final result = calculator.calculate(period, _records([
      _meal(1, 9, energy: 500), _meal(2, 10, energy: 100, protein: 500),
      _meal(3, 10), _meal(4, 13), _meal(5, 15, energy: 0),
    ]), []);
    expect(result.nutrition.calories, const KnownTotal(100, 2, 4));
    expect(result.nutrition.protein, const KnownTotal(500, 1, 4));
    expect(result.nutrition.carbohydrates.value, isNull);
    expect(result.nutrition.recordedDays, 3);
    expect(result.nutrition.calorieDays, 2);
    expect(result.nutrition.averageKnownDailyIntake, 50);
    expect(result.nutrition.days.first.calories.partial, isTrue);
  });

  test('goal comparison uses effective date, same-day ordering, and clears', () {
    GoalRevision goal(int id, int day, int? target) => GoalRevision(
      id: id, effectiveDate: calendarDate(DateTime(2024, 3, day)),
      createdAt: DateTime.utc(2024, 3, day), dailyCalorieTarget: target);
    final result = calculator.calculate(period, _records([
      _meal(1, 10, energy: 100), _meal(2, 11, energy: 200), _meal(3, 12, energy: 300),
    ]), [goal(2, 11, 350), goal(3, 11, 400), goal(1, 2, 500), goal(4, 12, null)]);
    expect(result.nutrition.days.map((day) => day.target), [500, 400, null]);
    expect(result.nutrition.days.map((day) => day.recordedDifference), [-400, -200, null]);
  });

  test('spending uses currency-specific recorded days and activity stays independent', () {
    final time = RecordTime(DateTime.utc(2024, 3, 11, 17), 180);
    final result = calculator.calculate(period, _records([
      _meal(1, 10, price: 250000, currency: 'SYP'),
      _meal(2, 10, price: 1000, currency: 'USD'),
      _meal(3, 10, price: 2000, currency: 'USD'),
      _meal(4, 15, price: 0, currency: 'SYP'),
      _meal(5, 15),
    ], [Activity(id: 1, draft: ActivityDraft(name: 'Walk', category: _category,
      durationMinutes: 45, time: time, caloriesBurned: 200),
      localDate: time.localDate, createdAt: time.utc, updatedAt: time.utc)]), []);
    expect(result.expenses.map((value) => value.currency), ['SYP', 'USD']);
    expect(result.expenses.map((value) => value.totalMillis), [250000, 3000]);
    expect(result.expenses.map((value) => value.averageRecordedDailyMillis), [125000, 3000]);
    expect(result.activity.total.minutes, 45);
    expect(result.activity.weeks.single.date, '2024-03-11');
    expect(result.activity.total.expenditure.value, 200);
    expect(result.nutrition.calories.value, isNull);
  });
}
