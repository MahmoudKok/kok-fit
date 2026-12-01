import 'package:drift/drift.dart';

import 'weight_measurements.dart' show UtcTimestampConverter;

@TableIndex.sql('''
  CREATE INDEX IF NOT EXISTS goal_revisions_effective_date_idx
  ON goal_revisions (effective_date, created_at, id)
''')
@DataClassName('GoalRevisionRow')
class GoalRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get goalType => text().nullable().customConstraint(
    "CHECK (goal_type IN ('lose', 'maintain', 'gain'))",
  )();

  IntColumn get targetWeightGrams => integer().nullable().customConstraint(
    "CHECK (target_weight_grams IS NULL OR "
    "(typeof(target_weight_grams) = 'integer' AND target_weight_grams > 0))",
  )();

  IntColumn get baselineWeightGrams => integer().nullable().customConstraint(
    "CHECK (baseline_weight_grams IS NULL OR "
    "(typeof(baseline_weight_grams) = 'integer' AND baseline_weight_grams > 0))",
  )();

  TextColumn get targetDate => text().nullable().customConstraint(
    "CHECK (target_date IS NULL OR (target_date GLOB "
    "'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' "
    "AND date(target_date, '+0 days') IS target_date))",
  )();

  IntColumn get dailyCalorieTarget => integer().nullable().customConstraint(
    "CHECK (daily_calorie_target IS NULL OR "
    "(typeof(daily_calorie_target) = 'integer' AND daily_calorie_target > 0))",
  )();

  TextColumn get effectiveDate => text().customConstraint(
    'NOT NULL CHECK (effective_date GLOB '
    "'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' "
    "AND date(effective_date, '+0 days') IS effective_date)",
  )();

  IntColumn get createdAt => integer().map(const UtcTimestampConverter())();

  @override
  List<String> get customConstraints => [
    'CHECK (baseline_weight_grams IS NULL OR target_weight_grams IS NOT NULL)',
  ];
}
