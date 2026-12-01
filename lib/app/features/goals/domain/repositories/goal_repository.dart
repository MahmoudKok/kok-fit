import '../../../logging/domain/record_time.dart';
import '../entities/goal_revision.dart';

abstract interface class GoalRepository {
  /// Watches the revision effective on the current local calendar date.
  Stream<GoalRevision?> watchCurrent();

  /// Watches the revision effective on [localDate].
  Stream<GoalRevision?> watchEffectiveOn(String localDate);

  /// Watches every revision, newest first.
  Stream<List<GoalRevision>> watchHistory();

  /// Watches revisions in the range and the last revision effective before it.
  Stream<List<GoalRevision>> watchRange(RecordDateRange range);

  /// Resolves the latest revision effective on [localDate].
  ///
  /// Same-day revisions are ordered by creation time and then identifier.
  Future<GoalRevision?> resolveEffectiveOn(String localDate);

  /// Saves a new revision that applies from the current local calendar date.
  ///
  /// The baseline weight is captured from the latest valid measurement when a
  /// weight goal is activated or changed. An unchanged weight goal keeps its
  /// existing baseline.
  Future<GoalRevision> save(GoalDraft draft);
}
