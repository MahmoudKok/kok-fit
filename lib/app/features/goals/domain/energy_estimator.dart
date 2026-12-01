import 'package:equatable/equatable.dart';

import '../../logging/domain/record_time.dart';
import '../../profile/domain/entities/personal_profile.dart';

/// Whether the user explicitly confirmed that automated estimates apply.
///
/// Eligibility is never assumed; the caller must supply [confirmed] after
/// confirming the person is an adult who is not pregnant or breastfeeding.
enum EnergyApplicability { confirmed, notConfirmed }

enum EnergyUnavailableReason {
  applicabilityNotConfirmed,
  referenceDateInvalid,
  dateOfBirthMissing,
  dateOfBirthInvalid,
  dateOfBirthAfterReferenceDate,
  minor,
  weightMissing,
  weightInvalid,
  heightMissing,
  heightInvalid,
  biologicalSexMissing,
  activityLevelMissing,
  activityLevelUnsupported,
  implausibleEstimate,
}

final class EnergyEstimateInput extends Equatable {
  const EnergyEstimateInput({
    required this.referenceDate,
    required this.applicability,
    this.weightGrams,
    this.heightMillimetres,
    this.dateOfBirth,
    this.biologicalSex,
    this.activityLevel,
  });

  /// The local calendar date used to calculate age.
  final String referenceDate;
  final EnergyApplicability applicability;

  /// The latest valid weight measurement, in grams.
  final int? weightGrams;
  final int? heightMillimetres;

  /// Calendar date of birth in YYYY-MM-DD form.
  final String? dateOfBirth;
  final BiologicalSex? biologicalSex;
  final ProfileActivityLevel? activityLevel;

  @override
  List<Object?> get props => [
    referenceDate,
    applicability,
    weightGrams,
    heightMillimetres,
    dateOfBirth,
    biologicalSex,
    activityLevel,
  ];
}

final class EnergyEstimate extends Equatable {
  const EnergyEstimate._({
    this.restingEnergyKcal,
    this.maintenanceEnergyKcal,
    this.ageYears,
    this.activityFactor,
    this.reason,
  });

  const EnergyEstimate.unavailable(EnergyUnavailableReason reason)
    : this._(reason: reason);

  const EnergyEstimate.available({
    required double restingEnergyKcal,
    required double maintenanceEnergyKcal,
    required int ageYears,
    required double activityFactor,
  }) : this._(
         restingEnergyKcal: restingEnergyKcal,
         maintenanceEnergyKcal: maintenanceEnergyKcal,
         ageYears: ageYears,
         activityFactor: activityFactor,
       );

  /// Mifflin–St Jeor resting energy expenditure in kilocalories.
  final double? restingEnergyKcal;

  /// Resting energy multiplied by an approximate activity factor.
  ///
  /// This is an estimation assumption, not part of the Mifflin–St Jeor
  /// equation. Keep the full precision and round only for presentation.
  final double? maintenanceEnergyKcal;

  final int? ageYears;
  final double? activityFactor;
  final EnergyUnavailableReason? reason;

  bool get isAvailable => reason == null;

  @override
  List<Object?> get props => [
    restingEnergyKcal,
    maintenanceEnergyKcal,
    ageYears,
    activityFactor,
    reason,
  ];
}

/// A pure, deterministic implementation of the Mifflin–St Jeor equation.
///
/// The service never prescribes a deficit, surplus, rate of change, or
/// deadline. It only estimates resting and maintenance energy.
final class EnergyEstimator {
  const EnergyEstimator();

  static const double maleSexConstant = 5;
  static const double femaleSexConstant = -161;

  /// Explicitly approximate activity multipliers.
  ///
  /// These factors are estimation assumptions and are not part of the
  /// Mifflin–St Jeor equation.
  static const double sedentaryFactor = 1.2;
  static const double lightFactor = 1.375;
  static const double moderateFactor = 1.55;
  static const double highFactor = 1.725;

  EnergyEstimate estimate(EnergyEstimateInput input) {
    final referenceDate = parseCalendarDate(input.referenceDate);
    if (referenceDate == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.referenceDateInvalid,
      );
    }

    final dateOfBirth = input.dateOfBirth;
    if (dateOfBirth == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.dateOfBirthMissing,
      );
    }
    final birthDate = parseCalendarDate(dateOfBirth);
    if (birthDate == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.dateOfBirthInvalid,
      );
    }
    if (birthDate.isAfter(referenceDate)) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.dateOfBirthAfterReferenceDate,
      );
    }

    final ageYears = _completedYears(birthDate, referenceDate);
    if (ageYears < 18) {
      return const EnergyEstimate.unavailable(EnergyUnavailableReason.minor);
    }

    if (input.applicability != EnergyApplicability.confirmed) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.applicabilityNotConfirmed,
      );
    }

    final weightGrams = input.weightGrams;
    if (weightGrams == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.weightMissing,
      );
    }
    if (weightGrams <= 0) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.weightInvalid,
      );
    }

    final heightMillimetres = input.heightMillimetres;
    if (heightMillimetres == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.heightMissing,
      );
    }
    if (heightMillimetres <= 0) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.heightInvalid,
      );
    }

    final biologicalSex = input.biologicalSex;
    if (biologicalSex == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.biologicalSexMissing,
      );
    }

    final activityLevel = input.activityLevel;
    if (activityLevel == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.activityLevelMissing,
      );
    }
    final activityFactor = _activityFactor(activityLevel);
    if (activityFactor == null) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.activityLevelUnsupported,
      );
    }

    final sexConstant = switch (biologicalSex) {
      BiologicalSex.male => maleSexConstant,
      BiologicalSex.female => femaleSexConstant,
    };
    final weightKg = weightGrams / 1000;
    final heightCm = heightMillimetres / 10;
    final restingEnergyKcal =
        10 * weightKg + 6.25 * heightCm - 5 * ageYears + sexConstant;
    if (!restingEnergyKcal.isFinite || restingEnergyKcal <= 0) {
      return const EnergyEstimate.unavailable(
        EnergyUnavailableReason.implausibleEstimate,
      );
    }

    return EnergyEstimate.available(
      restingEnergyKcal: restingEnergyKcal,
      maintenanceEnergyKcal: restingEnergyKcal * activityFactor,
      ageYears: ageYears,
      activityFactor: activityFactor,
    );
  }

  static double? _activityFactor(ProfileActivityLevel level) => switch (level) {
    ProfileActivityLevel.sedentary => sedentaryFactor,
    ProfileActivityLevel.lightlyActive => lightFactor,
    ProfileActivityLevel.moderatelyActive => moderateFactor,
    ProfileActivityLevel.veryActive => highFactor,
    ProfileActivityLevel.extraActive => null,
  };

  static int _completedYears(DateTime birthDate, DateTime referenceDate) {
    var age = referenceDate.year - birthDate.year;
    if (referenceDate.month < birthDate.month ||
        (referenceDate.month == birthDate.month &&
            referenceDate.day < birthDate.day)) {
      age--;
    }
    return age;
  }
}
