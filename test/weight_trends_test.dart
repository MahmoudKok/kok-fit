import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/features/analytics/domain/analytics_period.dart';
import 'package:kok_fit/app/features/goals/domain/entities/goal_revision.dart';
import 'package:kok_fit/app/features/logging/domain/record_time.dart';
import 'package:kok_fit/app/features/weight/domain/entities/weight_measurement.dart';
import 'package:kok_fit/app/features/weight/domain/weight_trends.dart';

WeightMeasurement _weight(int id, int day, int grams, {int hour = 8}) {
  final time = RecordTime(DateTime.utc(2024, 3, day, hour), 180);
  return WeightMeasurement(id: id, draft: WeightDraft(grams: grams, time: time),
    localDate: time.localDate, createdAt: time.utc, updatedAt: time.utc);
}

GoalRevision _goal(GoalType type, {int target = 75000, int? baseline = 83000}) => GoalRevision(
  id: 1, effectiveDate: '2024-03-01', createdAt: DateTime.utc(2024, 3, 1),
  type: type, targetWeightGrams: target, baselineWeightGrams: baseline,
);

void main() {
  const calculator = WeightTrendCalculator();
  final period = AnalyticsPeriod.custom(DateTime(2024, 3, 10), DateTime(2024, 3, 31),
    firstWeekday: 1);

  test('daily latest uses the recorded date and stable tie breaker', () {
    final result = calculator.calculate(period, [
      _weight(2, 10, 80000, hour: 10), _weight(3, 10, 81000, hour: 10),
      _weight(5, 15, 79000), _weight(1, 10, 83000),
      _weight(6, 9, 84000, hour: 23),
    ], _goal(GoalType.lose));
    expect(result.days.map((row) => row.measurement.id), [3, 5]);
    expect(result.starting, 81000);
    expect(result.latest, 79000);
    expect(result.lowest, 79000);
    expect(result.highest, 84000);
    expect(result.change, -2000);
    expect(result.absoluteChange, 2000);
    expect(result.percentChange, closeTo(-2.469, 0.001));
    const elapsedHours = 5 * 24 - 2; // March 10 at 10:00 to March 15 at 08:00 UTC.
    expect(result.gramsPerWeek, closeTo(-2000 * 168 / elapsedHours, 0.01));
    expect(result.goal.remaining, 4000);
    expect(result.goal.fraction, .5);
  });

  test('moving averages include sparse leading dates and reset after long gaps', () {
    final result = calculator.calculate(period, [
      _weight(1, 3, 92000), _weight(2, 4, 85000), _weight(3, 10, 81000),
      _weight(4, 11, 79000), _weight(5, 28, 77000),
    ], null);
    expect(calculator.inputRange(period).start, '2024-03-04');
    expect(result.days.map((day) => day.averageGrams), [83000, 80000, 77000]);
    expect(result.days.map((day) => day.contributingDays), [2, 2, 1]);
  });

  test('goal direction and missing data remain distinct', () {
    WeightTrends one(int grams, GoalRevision? goal) =>
        calculator.calculate(period, [_weight(1, 11, grams)], goal);
    expect(one(74000, _goal(GoalType.lose)).goal.status, WeightGoalStatus.exceeded);
    expect(one(75000, _goal(GoalType.lose)).goal.status, WeightGoalStatus.reached);
    expect(one(76000, _goal(GoalType.gain, baseline: 70000)).goal.status, WeightGoalStatus.exceeded);
    expect(one(73000, _goal(GoalType.gain, baseline: 70000)).goal.status, WeightGoalStatus.gain);
    expect(one(76000, _goal(GoalType.maintain)).goal.status, WeightGoalStatus.maintain);
    expect(one(76000, _goal(GoalType.maintain)).goal.remaining, 1000);
    expect(one(76000, _goal(GoalType.lose, baseline: null)).goal.fraction, isNull);
    expect(one(77000, null).gramsPerWeek, isNull);
    final empty = calculator.calculate(period, [], _goal(GoalType.lose));
    expect(empty.latest, isNull);
    expect(empty.goal.status, WeightGoalStatus.unknown);
  });
}
