import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_time.dart';

class WeightDraft extends Equatable {
  WeightDraft({
    required this.grams,
    required this.time,
    String? note,
  }) : note = note == null || note.trim().isEmpty ? null : note.trim() {
    if (grams <= 0) throw const RecordFailure(RecordIssue.invalid);
  }

  final int grams;
  final RecordTime time;
  final String? note;

  @override
  List<Object?> get props => [grams, time, note];
}

class WeightMeasurement extends Equatable {
  const WeightMeasurement({
    required this.id,
    required this.draft,
    required this.localDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final WeightDraft draft;
  final String localDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, draft, localDate, createdAt, updatedAt];
}
