import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';

enum ActivityIntensity { light, moderate, vigorous }

class ActivityDraft extends Equatable {
  ActivityDraft({
    required String name,
    required this.category,
    required this.durationMinutes,
    required this.time,
    this.caloriesBurned,
    this.distanceMetres,
    this.intensity,
    String? note,
  }) : name = requiredRecordText(name), note = optionalRecordText(note) {
    validateOptionalAmount(durationMinutes, minimum: 1, maximum: 1000000);
    validateOptionalAmount(caloriesBurned, maximum: 1000000);
    validateOptionalAmount(distanceMetres);
  }

  final String name;
  final RecordCategory category;
  final int durationMinutes;
  final RecordTime time;
  final int? caloriesBurned;
  final int? distanceMetres;
  final ActivityIntensity? intensity;
  final String? note;

  @override
  List<Object?> get props => [
    name, category, durationMinutes, time, caloriesBurned, distanceMetres, intensity, note,
  ];
}

class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.draft,
    required this.localDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final ActivityDraft draft;
  final String localDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, draft, localDate, createdAt, updatedAt];
}
