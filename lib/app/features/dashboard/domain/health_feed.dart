import 'dart:async';

import '../../activity/domain/entities/activity.dart';
import '../../activity/domain/repositories/activity_repository.dart';
import '../../logging/domain/record_time.dart';
import '../../nutrition/domain/entities/meal.dart';
import '../../nutrition/domain/repositories/meal_repository.dart';
import '../../weight/domain/entities/weight_measurement.dart';
import '../../weight/domain/repositories/weight_repository.dart';
import 'health_records.dart';

class HealthFeed {
  const HealthFeed(this._meals, this._activities, this._weights);

  final MealRepository _meals;
  final ActivityRepository _activities;
  final WeightRepository _weights;

  Stream<HealthRecords> watchDay(DateTime day) => watchRange(RecordDateRange.day(day));

  Stream<HealthRecords> watchRange(RecordDateRange range, {RecordDateRange? weightRange}) => _watch(
    _meals.watchRange(range), _activities.watchRange(range), _weights.watchRange(weightRange ?? range),
  );

  Stream<HealthRecords> watchRecent() => _watch(
    _meals.watchHistory(limit: 2), _activities.watchHistory(limit: 2),
    _weights.watchHistory(limit: 7),
  );

  Future<void> delete(HealthEntry entry) => switch (entry.type) {
    HealthRecordType.meal => _meals.delete(entry.id),
    HealthRecordType.activity => _activities.delete(entry.id),
    HealthRecordType.weight => _weights.delete(entry.id),
  };

  Stream<HealthRecords> _watch(
    Stream<List<Meal>> meals,
    Stream<List<Activity>> activities,
    Stream<List<WeightMeasurement>> weights,
  ) {
    List<Meal>? mealRows;
    List<Activity>? activityRows;
    List<WeightMeasurement>? weightRows;
    final subscriptions = <StreamSubscription<Object?>>[];
    late final StreamController<HealthRecords> controller;

    void publish() {
      final m = mealRows;
      final a = activityRows;
      final w = weightRows;
      if (m != null && a != null && w != null) {
        controller.add(HealthRecords(meals: m, activities: a, weights: w));
      }
    }

    controller = StreamController(
      onListen: () {
        subscriptions.add(meals.listen((rows) {
          mealRows = rows;
          publish();
        }, onError: (Object error, StackTrace stack) {
          mealRows = null;
          controller.addError(error, stack);
        }));
        subscriptions.add(activities.listen((rows) {
          activityRows = rows;
          publish();
        }, onError: (Object error, StackTrace stack) {
          activityRows = null;
          controller.addError(error, stack);
        }));
        subscriptions.add(weights.listen((rows) {
          weightRows = rows;
          publish();
        }, onError: (Object error, StackTrace stack) {
          weightRows = null;
          controller.addError(error, stack);
        }));
      },
      onCancel: () async {
        await Future.wait(subscriptions.map((subscription) => subscription.cancel()));
      },
    );
    return controller.stream;
  }
}
