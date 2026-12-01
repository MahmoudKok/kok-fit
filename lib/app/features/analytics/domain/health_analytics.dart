import 'package:equatable/equatable.dart';

import '../../activity/domain/entities/activity.dart';
import '../../dashboard/domain/health_records.dart';
import '../../goals/domain/entities/goal_revision.dart';
import '../../logging/domain/record_category.dart';
import '../../logging/domain/record_time.dart';
import '../../nutrition/domain/entities/meal.dart';
import 'analytics_period.dart';

/// A nullable sum paired with coverage. Measured zero remains a known value.
final class KnownTotal extends Equatable {
  const KnownTotal(this.value, this.knownRecords, this.records);

  factory KnownTotal.from(Iterable<int?> values) {
    var count = 0;
    var known = 0;
    var total = 0;
    for (final value in values) {
      count++;
      if (value == null) continue;
      known++;
      total += value;
    }
    return KnownTotal(known == 0 ? null : total, known, count);
  }

  final int? value;
  final int knownRecords;
  final int records;
  bool get partial => knownRecords > 0 && knownRecords < records;

  @override
  List<Object?> get props => [value, knownRecords, records];
}

final class CategoryTotal extends Equatable {
  const CategoryTotal(this.category, this.value);
  final RecordCategory category;
  final int value;

  @override
  List<Object> get props => [category, value];
}

final class NutritionDay extends Equatable {
  const NutritionDay(this.date, this.calories, this.target);
  final String date;
  final KnownTotal calories;
  final int? target;
  int? get recordedDifference => calories.value == null || target == null
      ? null : calories.value! - target!;

  @override
  List<Object?> get props => [date, calories, target];
}

final class NutritionAnalytics extends Equatable {
  NutritionAnalytics({
    required this.calories, required this.protein, required this.carbohydrates,
    required this.fat, required List<NutritionDay> days,
    required List<CategoryTotal> mealTypes,
  }) : days = List.unmodifiable(days), mealTypes = List.unmodifiable(mealTypes);

  final KnownTotal calories;
  final KnownTotal protein;
  final KnownTotal carbohydrates;
  final KnownTotal fat;
  final List<NutritionDay> days;
  final List<CategoryTotal> mealTypes;
  int get mealCount => calories.records;
  int get recordedDays => days.length;
  int get calorieDays => days.where((day) => day.calories.value != null).length;
  double? get averageKnownDailyIntake => calories.value == null ? null : calories.value! / calorieDays;

  @override
  List<Object> get props => [calories, protein, carbohydrates, fat, days, mealTypes];
}

final class ActivityBucket extends Equatable {
  const ActivityBucket(this.date, this.minutes, this.count, this.expenditure);
  final String date;
  final int minutes;
  final int count;
  final KnownTotal expenditure;

  @override
  List<Object> get props => [date, minutes, count, expenditure];
}

final class ActivityAnalytics extends Equatable {
  ActivityAnalytics({
    required this.total, required List<ActivityBucket> days,
    required List<ActivityBucket> weeks, required List<CategoryTotal> types,
  }) : days = List.unmodifiable(days), weeks = List.unmodifiable(weeks),
       types = List.unmodifiable(types);

  final ActivityBucket total;
  final List<ActivityBucket> days;
  final List<ActivityBucket> weeks;
  final List<CategoryTotal> types;
  int get activeDays => days.length;

  @override
  List<Object> get props => [total, days, weeks, types];
}

final class ExpenseAnalytics extends Equatable {
  ExpenseAnalytics({
    required this.currency, required this.totalMillis, required this.recordCount,
    required Map<String, int> dailyMillis, required List<CategoryTotal> categories,
  }) : dailyMillis = Map.unmodifiable(dailyMillis), categories = List.unmodifiable(categories);

  final String currency;
  final int totalMillis;
  final int recordCount;
  final Map<String, int> dailyMillis;
  final List<CategoryTotal> categories;
  double get averageRecordedDailyMillis => totalMillis / dailyMillis.length;

  @override
  List<Object> get props => [currency, totalMillis, recordCount, dailyMillis, categories];
}

final class HealthAnalytics extends Equatable {
  HealthAnalytics(this.nutrition, this.activity, List<ExpenseAnalytics> expenses)
    : expenses = List.unmodifiable(expenses);

  final NutritionAnalytics nutrition;
  final ActivityAnalytics activity;
  final List<ExpenseAnalytics> expenses;

  @override
  List<Object> get props => [nutrition, activity, expenses];
}

int _compareGoals(GoalRevision left, GoalRevision right) {
  final date = left.effectiveDate.compareTo(right.effectiveDate);
  if (date != 0) return date;
  final time = left.createdAt.compareTo(right.createdAt);
  return time == 0 ? left.id.compareTo(right.id) : time;
}

GoalRevision? effectiveGoal(Iterable<GoalRevision> revisions, String date) {
  GoalRevision? effective;
  for (final revision in revisions) {
    if (revision.effectiveDate.compareTo(date) <= 0 &&
        (effective == null || _compareGoals(revision, effective) > 0)) {
      effective = revision;
    }
  }
  return effective;
}

final class AnalyticsCalculator {
  const AnalyticsCalculator();

  HealthAnalytics calculate(
    AnalyticsPeriod period,
    HealthRecords records,
    List<GoalRevision> goals,
  ) {
    final meals = records.meals.where((meal) => period.contains(meal.localDate)).toList()
      ..sort((a, b) => _compareRows(a.draft.time, a.id, b.draft.time, b.id));
    final activities = records.activities.where((activity) => period.contains(activity.localDate)).toList()
      ..sort((a, b) => _compareRows(a.draft.time, a.id, b.draft.time, b.id));
    final mealDays = _group(meals, (meal) => meal.localDate);
    final activityDays = _group(activities, (activity) => activity.localDate);
    final activityWeeks = _group(activities, (activity) {
      final day = parseCalendarDate(activity.localDate)!;
      return AnalyticsPeriod.containing(AnalyticsPeriodKind.week, day,
        firstWeekday: period.firstWeekday).range.start;
    });
    final paid = _group(meals.where((meal) => meal.draft.currency != null),
      (meal) => meal.draft.currency!);
    final currencies = paid.keys.toList()
      ..sort((a, b) => a == b ? 0 : a == 'SYP' ? -1 : b == 'SYP' ? 1 : a.compareTo(b));
    final orderedGoals = goals.toList()..sort(_compareGoals);
    var nextGoal = 0;
    GoalRevision? active;
    final nutritionDays = <NutritionDay>[];
    for (final date in _sortedKeys(mealDays)) {
      while (nextGoal < orderedGoals.length &&
          orderedGoals[nextGoal].effectiveDate.compareTo(date) <= 0) {
        active = orderedGoals[nextGoal++];
      }
      nutritionDays.add(NutritionDay(
        date, KnownTotal.from(mealDays[date]!.map((meal) => meal.draft.calories)),
        active?.dailyCalorieTarget,
      ));
    }
    return HealthAnalytics(
      NutritionAnalytics(
        calories: KnownTotal.from(meals.map((meal) => meal.draft.calories)),
        protein: KnownTotal.from(meals.map((meal) => meal.draft.proteinMilligrams)),
        carbohydrates: KnownTotal.from(meals.map((meal) => meal.draft.carbohydrateMilligrams)),
        fat: KnownTotal.from(meals.map((meal) => meal.draft.fatMilligrams)),
        days: nutritionDays, mealTypes: _totals(meals, (meal) => meal.draft.category, (_) => 1),
      ),
      ActivityAnalytics(
        total: _activity(period.range.start, activities),
        days: [for (final date in _sortedKeys(activityDays)) _activity(date, activityDays[date]!)],
        weeks: [for (final date in _sortedKeys(activityWeeks)) _activity(date, activityWeeks[date]!)],
        types: _totals(activities, (activity) => activity.draft.category, (_) => 1),
      ),
      [for (final currency in currencies) _expense(currency, paid[currency]!)],
    );
  }

  int _compareRows(RecordTime a, int aId, RecordTime b, int bId) {
    final time = a.utc.compareTo(b.utc);
    return time == 0 ? aId.compareTo(bId) : time;
  }

  Map<String, List<T>> _group<T>(Iterable<T> rows, String Function(T) keyOf) {
    final groups = <String, List<T>>{};
    for (final row in rows) {
      (groups[keyOf(row)] ??= []).add(row);
    }
    return groups;
  }

  List<String> _sortedKeys(Map<String, Object> groups) => groups.keys.toList()..sort();

  List<CategoryTotal> _totals<T>(
    Iterable<T> rows, RecordCategory Function(T) categoryOf, int Function(T) amountOf,
  ) {
    final totals = <String, CategoryTotal>{};
    for (final row in rows) {
      final category = categoryOf(row);
      final total = totals[category.id]?.value ?? 0;
      totals[category.id] = CategoryTotal(category, total + amountOf(row));
    }
    return totals.values.toList()..sort((a, b) {
      final value = b.value.compareTo(a.value);
      return value == 0 ? a.category.id.compareTo(b.category.id) : value;
    });
  }

  ActivityBucket _activity(String date, List<Activity> rows) => ActivityBucket(
    date, rows.fold(0, (total, row) => total + row.draft.durationMinutes),
    rows.length, KnownTotal.from(rows.map((row) => row.draft.caloriesBurned)),
  );

  ExpenseAnalytics _expense(String currency, List<Meal> rows) {
    final days = _group(rows, (meal) => meal.localDate);
    return ExpenseAnalytics(
      currency: currency,
      totalMillis: rows.fold(0, (total, meal) => total + meal.draft.priceMillis!),
      recordCount: rows.length,
      dailyMillis: {
        for (final date in _sortedKeys(days))
          date: days[date]!.fold(0, (total, meal) => total + meal.draft.priceMillis!),
      },
      categories: _totals(rows, (meal) => meal.draft.category, (meal) => meal.draft.priceMillis!),
    );
  }
}
