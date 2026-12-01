import 'package:drift/drift.dart';

import '../../../../../src/core/database/kok_database.dart';
import '../../../../../src/core/database/record_queries.dart';
import '../../../logging/domain/record_time.dart';
import '../../../weight/domain/repositories/weight_repository.dart';
import '../../domain/entities/goal_revision.dart';
import '../../domain/repositories/goal_repository.dart';

final class DriftGoalRepository implements GoalRepository {
  DriftGoalRepository(
    this._db,
    this._weights, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final KokDatabase _db;
  final WeightRepository _weights;
  final DateTime Function() _clock;

  @override
  Future<GoalRevision> save(GoalDraft draft) => recordWrite(
    () => _db.transaction(() async {
      final now = _clock();
      final effectiveDate = calendarDate(now);
      final current = await _resolve(effectiveDate);
      final latestWeightGrams = (await _weights.watchLatest().first)?.draft.grams;
      final plan = GoalRevisionPlan.create(
        draft: draft,
        current: current,
        latestWeightGrams: latestWeightGrams,
        now: now,
      );
      final id = await _db.into(_db.goalRevisions).insert(_values(plan));
      return GoalRevision.fromPlan(id, plan);
    }),
  );

  @override
  Stream<GoalRevision?> watchCurrent() {
    final query = _db.select(_db.goalRevisions);
    return recordWatch(
      query.watch().map((rows) {
        final today = calendarDate(_clock());
        GoalRevisionRow? latest;
        for (final row in rows) {
          if (row.effectiveDate.compareTo(today) > 0) continue;
          if (latest == null || _isNewer(row, latest)) latest = row;
        }
        return latest == null ? null : _entity(latest);
      }),
    );
  }

  @override
  Stream<GoalRevision?> watchEffectiveOn(String localDate) {
    if (parseCalendarDate(localDate) == null) {
      return Stream<GoalRevision?>.error(
        const RecordFailure(RecordIssue.invalid),
      );
    }
    final query = _db.select(_db.goalRevisions)
      ..where((table) => table.effectiveDate.isSmallerOrEqualValue(localDate))
      ..orderBy([
        (table) => OrderingTerm.desc(table.effectiveDate),
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.id),
      ])
      ..limit(1);
    return recordWatch(
      query.watchSingleOrNull().map((row) => row == null ? null : _entity(row)),
    );
  }

  @override
  Stream<List<GoalRevision>> watchHistory() {
    final query = _db.select(_db.goalRevisions)
      ..orderBy([
        (table) => OrderingTerm.desc(table.effectiveDate),
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    return recordWatch(
      query.watch().map((rows) => [for (final row in rows) _entity(row)]),
    );
  }

  @override
  Stream<List<GoalRevision>> watchRange(RecordDateRange range) {
    final table = _db.goalRevisions;
    final previous = _db.selectOnly(table)
      ..addColumns([table.id])
      ..where(table.effectiveDate.isSmallerThanValue(range.start))
      ..orderBy([
        OrderingTerm.desc(table.effectiveDate),
        OrderingTerm.desc(table.createdAt),
        OrderingTerm.desc(table.id),
      ])
      ..limit(1);
    final query = _db.select(table)..where((row) =>
      row.effectiveDate.isBetweenValues(range.start, range.end) |
      row.id.isInQuery(previous));
    return recordWatch(query.watch().map((rows) => rows.map(_entity).toList()));
  }

  @override
  Future<GoalRevision?> resolveEffectiveOn(String localDate) =>
      recordWrite(() async {
        if (parseCalendarDate(localDate) == null) {
          throw const RecordFailure(RecordIssue.invalid);
        }
        return _resolve(localDate);
      });

  Future<GoalRevision?> _resolve(String localDate) async {
    final query = _db.select(_db.goalRevisions)
      ..where((table) => table.effectiveDate.isSmallerOrEqualValue(localDate))
      ..orderBy([
        (table) => OrderingTerm.desc(table.effectiveDate),
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.id),
      ])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : _entity(row);
  }

  bool _isNewer(GoalRevisionRow candidate, GoalRevisionRow current) {
    final effective = candidate.effectiveDate.compareTo(current.effectiveDate);
    if (effective != 0) return effective > 0;
    final created = candidate.createdAt.compareTo(current.createdAt);
    if (created != 0) return created > 0;
    return candidate.id > current.id;
  }

  GoalRevisionsCompanion _values(GoalRevisionPlan plan) =>
      GoalRevisionsCompanion(
        goalType: Value(plan.type?.name),
        targetWeightGrams: Value(plan.targetWeightGrams),
        baselineWeightGrams: Value(plan.baselineWeightGrams),
        targetDate: Value(plan.targetDate),
        dailyCalorieTarget: Value(plan.dailyCalorieTarget),
        effectiveDate: Value(plan.effectiveDate),
        createdAt: Value(plan.createdAt),
      );

  GoalRevision _entity(GoalRevisionRow row) => GoalRevision(
    id: row.id,
    type: row.goalType == null ? null : GoalType.values.byName(row.goalType!),
    targetWeightGrams: row.targetWeightGrams,
    baselineWeightGrams: row.baselineWeightGrams,
    targetDate: row.targetDate,
    dailyCalorieTarget: row.dailyCalorieTarget,
    effectiveDate: row.effectiveDate,
    createdAt: row.createdAt,
  );
}
