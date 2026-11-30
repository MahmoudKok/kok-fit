import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';

class MealDraft extends Equatable {
  MealDraft({
    required String name,
    required this.category,
    required this.time,
    this.calories,
    this.proteinMilligrams,
    this.carbohydrateMilligrams,
    this.fatMilligrams,
    this.quantityMillis,
    String? quantityUnit,
    this.priceMillis,
    String? currency,
    String? note,
  }) : name = requiredRecordText(name),
       quantityUnit = optionalRecordText(quantityUnit),
       currency = optionalRecordText(currency)?.toUpperCase(),
       note = optionalRecordText(note) {
    validateOptionalAmount(calories, maximum: 1000000);
    validateOptionalAmount(proteinMilligrams);
    validateOptionalAmount(carbohydrateMilligrams);
    validateOptionalAmount(fatMilligrams);
    validateOptionalAmount(quantityMillis, minimum: 1);
    validateOptionalAmount(priceMillis);
    if ((quantityMillis == null) != (this.quantityUnit == null) ||
        (priceMillis == null) != (this.currency == null) ||
        (this.currency != null && !RegExp(r'^[A-Z]{3}$').hasMatch(this.currency!))) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  final String name;
  final RecordCategory category;
  final RecordTime time;
  final int? calories;
  final int? proteinMilligrams;
  final int? carbohydrateMilligrams;
  final int? fatMilligrams;
  final int? quantityMillis;
  final String? quantityUnit;
  final int? priceMillis;
  final String? currency;
  final String? note;

  @override
  List<Object?> get props => [
    name, category, time, calories, proteinMilligrams, carbohydrateMilligrams,
    fatMilligrams, quantityMillis, quantityUnit, priceMillis, currency, note,
  ];
}

class Meal extends Equatable {
  const Meal({
    required this.id,
    required this.draft,
    required this.localDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final MealDraft draft;
  final String localDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, draft, localDate, createdAt, updatedAt];
}
