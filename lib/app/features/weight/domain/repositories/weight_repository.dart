import '../../../logging/domain/record_time.dart';
import '../entities/weight_measurement.dart';

abstract interface class WeightRepository {
  Future<int> create(WeightDraft draft);
  Future<WeightMeasurement> read(int id);
  Future<void> update(int id, WeightDraft draft);
  Future<void> delete(int id);

  Stream<WeightMeasurement?> watchLatest();
  Stream<WeightMeasurement?> watchPreviousAt(DateTime instant, {int? beforeId});
  Stream<List<WeightMeasurement>> watchHistory({int? limit});
  Stream<List<WeightMeasurement>> watchRange(RecordDateRange range);
}
