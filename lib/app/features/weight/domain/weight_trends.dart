import 'package:equatable/equatable.dart';

import '../../analytics/domain/analytics_period.dart';
import '../../goals/domain/entities/goal_revision.dart';
import '../../logging/domain/record_time.dart';
import 'entities/weight_measurement.dart';

enum WeightGoalStatus { unconfigured, unknown, lose, maintain, gain, reached, exceeded }

final class WeightGoalProgress extends Equatable {
  const WeightGoalProgress(this.status, {this.baseline, this.target, this.remaining, this.fraction});

  final WeightGoalStatus status;
  final int? baseline;
  final int? target;
  final int? remaining;
  final double? fraction;

  @override
  List<Object?> get props => [status, baseline, target, remaining, fraction];
}

final class DailyWeight extends Equatable {
  const DailyWeight(this.date, this.measurement, this.averageGrams, this.contributingDays);
  final String date;
  final WeightMeasurement measurement;
  final double averageGrams;
  final int contributingDays;
  int get grams => measurement.draft.grams;

  @override
  List<Object> get props => [date, measurement, averageGrams, contributingDays];
}

final class WeightTrends extends Equatable {
  WeightTrends(List<DailyWeight> days, this.lowest, this.highest, this.goal)
    : days = List.unmodifiable(days);

  final List<DailyWeight> days;
  final int? lowest;
  final int? highest;
  final WeightGoalProgress goal;

  int? get latest => days.isEmpty ? null : days.last.grams;
  int? get starting => days.isEmpty ? null : days.first.grams;
  int? get change => days.length < 2 ? null : latest! - starting!;
  int? get absoluteChange => change?.abs();
  double? get percentChange => change == null ? null : change! / starting! * 100;
  double? get gramsPerWeek {
    final delta = change;
    if (delta == null) return null;
    final elapsed = days.last.measurement.draft.time.utc
        .difference(days.first.measurement.draft.time.utc).inMilliseconds;
    if (elapsed <= 0) return null;
    return delta * Duration.millisecondsPerDay * 7 / elapsed;
  }

  @override
  List<Object?> get props => [days, lowest, highest, goal];
}

final class WeightTrendCalculator {
  const WeightTrendCalculator();

  static const _windowDays = 7;

  RecordDateRange inputRange(AnalyticsPeriod period) {
    final start = period.start.subtract(const Duration(days: _windowDays - 1));
    return RecordDateRange(start.year < 1 ? DateTime.utc(1) : start, period.end);
  }

  WeightTrends calculate(
    AnalyticsPeriod period, Iterable<WeightMeasurement> measurements, GoalRevision? goal,
  ) {
    final latestByDay = <String, WeightMeasurement>{};
    final input = inputRange(period);
    int? lowest;
    int? highest;
    for (final row in measurements) {
      final date = row.localDate;
      if (date.compareTo(input.start) < 0 || date.compareTo(input.end) > 0) continue;
      final previous = latestByDay[date];
      if (previous == null || _isLater(row, previous)) latestByDay[date] = row;
      if (period.contains(date)) {
        final grams = row.draft.grams;
        if (lowest == null || grams < lowest) lowest = grams;
        if (highest == null || grams > highest) highest = grams;
      }
    }

    final dates = latestByDay.keys.toList()..sort();
    final daily = <DailyWeight>[];
    var first = 0;
    var rollingGrams = 0;
    for (var index = 0; index < dates.length; index++) {
      final date = dates[index];
      final measurement = latestByDay[date]!;
      rollingGrams += measurement.draft.grams;
      final day = parseCalendarDate(date)!;
      final cutoff = calendarDate(day.subtract(const Duration(days: _windowDays - 1)));
      while (first < index && dates[first].compareTo(cutoff) < 0) {
        rollingGrams -= latestByDay[dates[first++]]!.draft.grams;
      }
      if (!period.contains(date)) continue;
      final count = index - first + 1;
      daily.add(DailyWeight(date, measurement, rollingGrams / count, count));
    }
    return WeightTrends(daily, lowest, highest,
      _goalProgress(goal, daily.isEmpty ? null : daily.last.grams));
  }

  bool _isLater(WeightMeasurement current, WeightMeasurement previous) {
    final time = current.draft.time.utc.compareTo(previous.draft.time.utc);
    return time > 0 || (time == 0 && current.id > previous.id);
  }

  WeightGoalProgress _goalProgress(GoalRevision? goal, int? current) {
    final target = goal?.targetWeightGrams;
    if (target == null) return const WeightGoalProgress(WeightGoalStatus.unconfigured);
    final baseline = goal?.baselineWeightGrams;
    if (current == null) {
      return WeightGoalProgress(WeightGoalStatus.unknown, baseline: baseline, target: target);
    }
    final type = goal?.type;
    final difference = target - current;
    final status = difference == 0 ? WeightGoalStatus.reached : switch (type) {
      GoalType.lose => difference > 0 ? WeightGoalStatus.exceeded : WeightGoalStatus.lose,
      GoalType.gain => difference < 0 ? WeightGoalStatus.exceeded : WeightGoalStatus.gain,
      GoalType.maintain => WeightGoalStatus.maintain,
      null => WeightGoalStatus.unknown,
    };
    final achieved = status == WeightGoalStatus.exceeded || status == WeightGoalStatus.reached;
    final fraction = achieved ? 1.0
        : baseline == null || baseline == target
            ? null
            : ((current - baseline) / (target - baseline)).clamp(0, 1).toDouble();
    return WeightGoalProgress(status, baseline: baseline, target: target,
      remaining: achieved ? 0 : difference.abs(), fraction: fraction);
  }
}
