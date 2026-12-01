import 'package:drift/drift.dart';

import '../../../../../src/core/database/kok_database.dart';
import '../../../../../src/core/database/record_queries.dart';
import '../../../logging/domain/record_time.dart';
import '../../domain/entities/weight_measurement.dart' as domain;
import '../../domain/repositories/weight_repository.dart';

class DriftWeightRepository implements WeightRepository {
  DriftWeightRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final KokDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<int> create(domain.WeightDraft draft) => recordWrite(() {
    final now = _clock().toUtc();
    return _db.into(_db.weightMeasurements).insert(
      _values(draft, now).copyWith(createdAt: Value(now)),
    );
  });

  @override
  Future<domain.WeightMeasurement> read(int id) => recordWrite(() async {
    return _entity(await _read(id));
  });

  Future<WeightMeasurement> _read(int id) async => requireRecord(
    await (_db.select(_db.weightMeasurements)
      ..where((table) => table.id.equals(id))).getSingleOrNull(),
  );

  @override
  Future<void> update(int id, domain.WeightDraft draft) => recordWrite(() => _db.transaction(() async {
    final old = await _read(id);
    final unchangedTime = old.measuredAt == draft.time.utc &&
        old.utcOffsetMinutes == draft.time.utcOffsetMinutes;
    final query = _db.update(_db.weightMeasurements)
      ..where((table) => table.id.equals(id));
    final values = _values(draft, _clock().toUtc());
    requireChanged(await query.write(
      unchangedTime ? values.copyWith(localDate: const Value.absent()) : values,
    ));
  }));

  @override
  Future<void> delete(int id) => recordWrite(() async {
    final query = _db.delete(_db.weightMeasurements)
      ..where((table) => table.id.equals(id));
    requireChanged(await query.go());
  });

  @override
  Stream<domain.WeightMeasurement?> watchLatest() =>
      watchHistory(limit: 1).map((rows) => rows.firstOrNull);

  @override
  Stream<domain.WeightMeasurement?> watchPreviousAt(DateTime instant, {int? beforeId}) {
    final milliseconds = instant.millisecondsSinceEpoch;
    final query = _db.select(_db.weightMeasurements);
    query.where((row) {
      if (beforeId == null) return row.measuredAt.isSmallerOrEqualValue(milliseconds);
      return row.id.isNotValue(beforeId) &
          (row.measuredAt.isSmallerThanValue(milliseconds) |
            (row.measuredAt.equals(milliseconds) & row.id.isSmallerThanValue(beforeId)));
    });
    orderRecords(query, (row) => row.measuredAt, (row) => row.id);
    query.limit(1);
    return recordWatch(query.watchSingleOrNull().map((row) => row == null ? null : _entity(row)));
  }

  @override
  Stream<List<domain.WeightMeasurement>> watchHistory({int? limit}) =>
      _watch(limit: limit);

  @override
  Stream<List<domain.WeightMeasurement>> watchRange(RecordDateRange range) =>
      _watch(range: range);

  Stream<List<domain.WeightMeasurement>> _watch({
    RecordDateRange? range,
    int? limit,
  }) {
    final query = _db.select(_db.weightMeasurements);
    if (range != null) {
      query.where((table) => table.localDate.isBetweenValues(range.start, range.end));
    }
    orderRecords(query, (table) => table.measuredAt, (table) => table.id);
    if (limit != null) query.limit(limit);
    return recordWatch(query.watch().map((rows) => rows.map(_entity).toList()));
  }

  WeightMeasurementsCompanion _values(domain.WeightDraft draft, DateTime now) =>
      WeightMeasurementsCompanion(
        weightGrams: Value(draft.grams),
        measuredAt: Value(draft.time.utc),
        localDate: Value(draft.time.localDate),
        utcOffsetMinutes: Value(draft.time.utcOffsetMinutes),
        note: Value(draft.note),
        updatedAt: Value(now),
      );

  domain.WeightMeasurement _entity(WeightMeasurement row) =>
      domain.WeightMeasurement(
        id: row.id,
        draft: domain.WeightDraft(
          grams: row.weightGrams,
          time: RecordTime(row.measuredAt, row.utcOffsetMinutes),
          note: row.note,
        ),
        localDate: row.localDate,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
}
