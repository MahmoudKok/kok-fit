import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';

// Enum names are persisted as stable identifiers.
enum BiologicalSex { female, male }

enum ProfileActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
  extraActive,
}

enum ProfileWeightUnit { kilograms, pounds }

enum ProfileHeightUnit { centimetres, feetAndInches }

final class PersonalProfile extends Equatable {
  PersonalProfile({
    required String name,
    required this.preferredWeightUnit,
    required this.preferredHeightUnit,
    this.dateOfBirth,
    this.heightMillimetres,
    this.initialWeightGrams,
    this.journeyStartDate,
    this.biologicalSex,
    this.activityLevel,
    String preferredCurrency = 'SYP',
    String? localPictureReference,
  }) : name = requiredRecordText(name),
       preferredCurrency = preferredCurrency.trim().toUpperCase(),
       localPictureReference = optionalRecordText(localPictureReference) {
    _validateCalendarDate(dateOfBirth);
    _validateCalendarDate(journeyStartDate);
    if ((heightMillimetres != null && heightMillimetres! <= 0) ||
        (initialWeightGrams != null && initialWeightGrams! <= 0) ||
        !_currencyPattern.hasMatch(this.preferredCurrency)) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  static final _datePattern = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');
  static final _currencyPattern = RegExp(r'^[A-Z]{3}$');

  final String name;

  /// Calendar date in YYYY-MM-DD form.
  final String? dateOfBirth;

  final int? heightMillimetres;
  final int? initialWeightGrams;

  /// Calendar date in YYYY-MM-DD form.
  final String? journeyStartDate;

  final BiologicalSex? biologicalSex;
  final ProfileActivityLevel? activityLevel;
  final ProfileWeightUnit preferredWeightUnit;
  final ProfileHeightUnit preferredHeightUnit;
  final String preferredCurrency;

  /// An opaque reference to an app-managed local picture.
  final String? localPictureReference;

  static void _validateCalendarDate(String? value) {
    if (value == null) return;
    final parsed = _datePattern.hasMatch(value)
        ? DateTime.tryParse('${value}T00:00:00Z')
        : null;
    if (parsed == null || parsed.year < 1 || calendarDate(parsed) != value) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  @override
  List<Object?> get props => [
    name,
    dateOfBirth,
    heightMillimetres,
    initialWeightGrams,
    journeyStartDate,
    biologicalSex,
    activityLevel,
    preferredWeightUnit,
    preferredHeightUnit,
    preferredCurrency,
    localPictureReference,
  ];
}
