import 'package:equatable/equatable.dart';

import '../../activity/domain/entities/activity.dart';
import '../../logging/domain/record_time.dart';
import '../../nutrition/domain/entities/meal.dart';
import '../../weight/domain/entities/weight_measurement.dart';

enum HealthRecordType { meal, activity, weight }

sealed class HealthEntry extends Equatable {
  const HealthEntry();

  int get id;
  RecordTime get time;
  HealthRecordType get type;
}

final class MealEntry extends HealthEntry {
  const MealEntry(this.meal);

  final Meal meal;

  @override
  int get id => meal.id;
  @override
  RecordTime get time => meal.draft.time;
  @override
  HealthRecordType get type => HealthRecordType.meal;
  @override
  List<Object?> get props => [meal];
}

final class ActivityEntry extends HealthEntry {
  const ActivityEntry(this.activity);

  final Activity activity;

  @override
  int get id => activity.id;
  @override
  RecordTime get time => activity.draft.time;
  @override
  HealthRecordType get type => HealthRecordType.activity;
  @override
  List<Object?> get props => [activity];
}

final class WeightEntry extends HealthEntry {
  const WeightEntry(this.weight);

  final WeightMeasurement weight;

  @override
  int get id => weight.id;
  @override
  RecordTime get time => weight.draft.time;
  @override
  HealthRecordType get type => HealthRecordType.weight;
  @override
  List<Object?> get props => [weight];
}

class HealthRecords extends Equatable {
  HealthRecords({
    required List<Meal> meals,
    required List<Activity> activities,
    required List<WeightMeasurement> weights,
  }) : meals = List.unmodifiable(meals),
       activities = List.unmodifiable(activities),
       weights = List.unmodifiable(weights);

  final List<Meal> meals;
  final List<Activity> activities;
  final List<WeightMeasurement> weights;

  late final timeline = List<HealthEntry>.unmodifiable([
    ...meals.map(MealEntry.new), ...activities.map(ActivityEntry.new),
    ...weights.map(WeightEntry.new),
  ]..sort((a, b) {
    final byTime = b.time.utc.compareTo(a.time.utc);
    if (byTime != 0) return byTime;
    final byType = a.type.index.compareTo(b.type.index);
    return byType == 0 ? b.id.compareTo(a.id) : byType;
  }));

  late final intake = RecordedCalories.from(meals.map((meal) => meal.draft.calories));
  late final expenditure = RecordedCalories.from(
    activities.map((activity) => activity.draft.caloriesBurned),
  );
  late final int? activityMinutes = activities.isEmpty ? null
      : activities.fold<int>(0, (total, activity) => total + activity.draft.durationMinutes);

  @override
  List<Object?> get props => [meals, activities, weights];
}

enum CalorieCoverage { noRecords, unknown, partial, complete }

class RecordedCalories {
  const RecordedCalories(this.value, this.coverage);

  factory RecordedCalories.from(Iterable<int?> values) {
    var count = 0;
    var known = 0;
    var sum = 0;
    for (final value in values) {
      count++;
      if (value == null) continue;
      known++;
      sum += value;
    }
    return RecordedCalories(
      known == 0 ? null : sum,
      count == 0 ? CalorieCoverage.noRecords
          : known == 0 ? CalorieCoverage.unknown
          : known < count ? CalorieCoverage.partial : CalorieCoverage.complete,
    );
  }

  final int? value;
  final CalorieCoverage coverage;
}
