import 'package:drift/drift.dart';

import '../../../app/features/logging/domain/record_time.dart';

Future<T> recordWrite<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on Exception catch (error) {
    if (error is RecordFailure) rethrow;
    throw RecordFailure(RecordIssue.storage, error);
  } on StateError catch (error) {
    throw RecordFailure(RecordIssue.storage, error);
  }
}

Stream<T> recordWatch<T>(Stream<T> stream) => stream.handleError(
  (Object error, StackTrace stack) {
    if (error is RecordFailure) Error.throwWithStackTrace(error, stack);
    Error.throwWithStackTrace(RecordFailure(RecordIssue.storage, error), stack);
  },
);

T requireRecord<T>(T? row) =>
    row ?? (throw const RecordFailure(RecordIssue.missing));

void requireChanged(int count) {
  if (count == 0) throw const RecordFailure(RecordIssue.missing);
}

void orderRecords<T extends Table, D>(
  SimpleSelectStatement<T, D> query,
  Expression<Object> Function(T) occurredAt,
  Expression<Object> Function(T) id,
) {
  query.orderBy([
    (row) => OrderingTerm.desc(occurredAt(row)),
    (row) => OrderingTerm.desc(id(row)),
  ]);
}
