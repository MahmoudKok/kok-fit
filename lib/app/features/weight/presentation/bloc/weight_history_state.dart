import 'package:equatable/equatable.dart';

import '../../domain/entities/weight_measurement.dart';

class WeightHistoryState extends Equatable {
  const WeightHistoryState({this.records = const [], this.loading = true, this.failed = false});

  final List<WeightMeasurement> records;
  final bool loading;
  final bool failed;

  WeightHistoryState copyWith({
    List<WeightMeasurement>? records,
    bool? loading,
    bool? failed,
  }) => WeightHistoryState(
    records: records == null ? this.records : List.unmodifiable(records),
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
  );

  @override
  List<Object?> get props => [records, loading, failed];
}
