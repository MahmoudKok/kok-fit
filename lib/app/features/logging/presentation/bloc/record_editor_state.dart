import 'package:equatable/equatable.dart';

import '../../domain/record_time.dart';

class RecordEditorState<R> extends Equatable {
  const RecordEditorState({
    this.record,
    this.loading = false,
    this.saving = false,
    this.complete = false,
    this.issue,
  });

  final R? record;
  final bool loading;
  final bool saving;
  final bool complete;
  final RecordIssue? issue;

  RecordEditorState<R> copyWith({
    R? record,
    bool? loading,
    bool? saving,
    bool? complete,
    RecordIssue? issue,
  }) => RecordEditorState(
    record: record ?? this.record,
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
    complete: complete ?? this.complete,
    issue: issue,
  );

  @override
  List<Object?> get props => [record, loading, saving, complete, issue];
}
