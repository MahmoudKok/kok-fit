import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';

/// Persisted goal kinds. Enum names are stable storage identifiers.
enum GoalType { lose, maintain, gain }

/// The complete goal configuration requested for a new revision.
///
/// A null field means that goal is not configured, or is being cleared. Weight
/// and calorie goals are independent.
final class GoalDraft extends Equatable {
  GoalDraft({
    this.type,
    this.targetWeightGrams,
    this.targetDate,
    this.dailyCalorieTarget,
  }) {
    validateOptionalAmount(targetWeightGrams, minimum: 1);
    validateOptionalAmount(dailyCalorieTarget, minimum: 1);
    if (targetDate != null && parseCalendarDate(targetDate!) == null) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  final GoalType? type;
  final int? targetWeightGrams;

  /// Target calendar date in YYYY-MM-DD form.
  final String? targetDate;

  /// The user-entered daily calorie target, independent of estimated energy.
  final int? dailyCalorieTarget;

  @override
  List<Object?> get props => [
    type,
    targetWeightGrams,
    targetDate,
    dailyCalorieTarget,
  ];
}

/// An immutable goal configuration that applies from a local calendar date.
final class GoalRevision extends Equatable {
  GoalRevision({
    required this.id,
    required this.effectiveDate,
    required DateTime createdAt,
    this.type,
    this.targetWeightGrams,
    this.baselineWeightGrams,
    this.targetDate,
    this.dailyCalorieTarget,
  }) : createdAt = DateTime.fromMillisecondsSinceEpoch(
         createdAt.millisecondsSinceEpoch,
         isUtc: true,
       ) {
    if (id <= 0 || parseCalendarDate(effectiveDate) == null) {
      throw const RecordFailure(RecordIssue.invalid);
    }
    validateOptionalAmount(targetWeightGrams, minimum: 1);
    validateOptionalAmount(baselineWeightGrams, minimum: 1);
    validateOptionalAmount(dailyCalorieTarget, minimum: 1);
    if ((targetDate != null && parseCalendarDate(targetDate!) == null) ||
        (baselineWeightGrams != null && targetWeightGrams == null)) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  factory GoalRevision.fromPlan(int id, GoalRevisionPlan plan) => GoalRevision(
    id: id,
    type: plan.type,
    targetWeightGrams: plan.targetWeightGrams,
    baselineWeightGrams: plan.baselineWeightGrams,
    targetDate: plan.targetDate,
    dailyCalorieTarget: plan.dailyCalorieTarget,
    effectiveDate: plan.effectiveDate,
    createdAt: plan.createdAt,
  );

  /// The stable, auto-incrementing revision identifier.
  final int id;

  final GoalType? type;
  final int? targetWeightGrams;

  /// The latest valid weight when the weight goal was activated or changed.
  final int? baselineWeightGrams;

  /// Target calendar date in YYYY-MM-DD form.
  final String? targetDate;

  /// The user-entered daily calorie target, independent of estimated energy.
  final int? dailyCalorieTarget;

  /// The first local calendar date on which this revision applies.
  final String effectiveDate;

  /// Creation time in UTC.
  final DateTime createdAt;

  bool get hasWeightGoal => targetWeightGrams != null;

  bool get hasCalorieGoal => dailyCalorieTarget != null;

  bool get isCleared =>
      type == null && !hasWeightGoal && targetDate == null && !hasCalorieGoal;

  @override
  List<Object?> get props => [
    id,
    type,
    targetWeightGrams,
    baselineWeightGrams,
    targetDate,
    dailyCalorieTarget,
    effectiveDate,
    createdAt,
  ];
}

/// A validated revision before it receives its persistence identifier.
final class GoalRevisionPlan extends Equatable {
  const GoalRevisionPlan._({
    required this.effectiveDate,
    required this.createdAt,
    this.type,
    this.targetWeightGrams,
    this.baselineWeightGrams,
    this.targetDate,
    this.dailyCalorieTarget,
  });

  /// Builds the revision that applies from [now]'s local calendar date.
  ///
  /// The existing revision and latest recorded weight only decide whether an
  /// existing baseline can be preserved. A weight goal that is unchanged keeps
  /// its original baseline, including when only the calorie target changes.
  factory GoalRevisionPlan.create({
    required GoalDraft draft,
    required GoalRevision? current,
    required int? latestWeightGrams,
    required DateTime now,
  }) {
    validateOptionalAmount(latestWeightGrams, minimum: 1);
    final preservesBaseline =
        current != null &&
        current.type == draft.type &&
        current.targetWeightGrams == draft.targetWeightGrams &&
        current.targetDate == draft.targetDate;

    final target = draft.targetWeightGrams;
    if (!preservesBaseline) {
      if ((draft.type == null) != (target == null) ||
          (target == null && draft.targetDate != null)) {
        throw const RecordFailure(RecordIssue.invalid);
      }
      if (target != null && latestWeightGrams != null) {
        final matchesDirection = switch (draft.type) {
          GoalType.lose => target < latestWeightGrams,
          GoalType.gain => target > latestWeightGrams,
          GoalType.maintain => target == latestWeightGrams,
          null => false,
        };
        if (!matchesDirection) throw const RecordFailure(RecordIssue.invalid);
      }
    }

    int? baselineWeightGrams;
    if (target != null) {
      baselineWeightGrams = preservesBaseline
          ? current.baselineWeightGrams
          : latestWeightGrams;
    }

    return GoalRevisionPlan._(
      type: draft.type,
      targetWeightGrams: target,
      baselineWeightGrams: baselineWeightGrams,
      targetDate: draft.targetDate,
      dailyCalorieTarget: draft.dailyCalorieTarget,
      effectiveDate: calendarDate(now),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        now.millisecondsSinceEpoch,
        isUtc: true,
      ),
    );
  }

  final GoalType? type;
  final int? targetWeightGrams;
  final int? baselineWeightGrams;
  final String? targetDate;
  final int? dailyCalorieTarget;
  final String effectiveDate;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    type,
    targetWeightGrams,
    baselineWeightGrams,
    targetDate,
    dailyCalorieTarget,
    effectiveDate,
    createdAt,
  ];
}
