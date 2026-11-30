import '../../domain/entities/personal_profile.dart';

enum ProfileSection { personal, height, baseline, activity, preferences, currency }

typedef PersonalDetails = ({String name, String? birth, BiologicalSex? sex});
typedef JourneyBaseline = ({int? grams, String? date});
typedef ProfileUnits = ({ProfileWeightUnit weight, ProfileHeightUnit height});

final class ProfileForm {
  const ProfileForm({
    this.personal = (name: '', birth: null, sex: null),
    this.baseline = (grams: null, date: null),
    this.units = (weight: ProfileWeightUnit.kilograms, height: ProfileHeightUnit.centimetres),
    this.height,
    this.activity,
    this.currency = 'SYP',
  });

  ProfileForm.fromProfile(PersonalProfile profile) : this(
    personal: (name: profile.name, birth: profile.dateOfBirth, sex: profile.biologicalSex),
    baseline: (grams: profile.initialWeightGrams, date: profile.journeyStartDate),
    units: (weight: profile.preferredWeightUnit, height: profile.preferredHeightUnit),
    height: profile.heightMillimetres,
    activity: profile.activityLevel,
    currency: profile.preferredCurrency,
  );

  final PersonalDetails personal;
  final JourneyBaseline baseline;
  final ProfileUnits units;
  final int? height;
  final ProfileActivityLevel? activity;
  final String currency;

  Object get values => (personal, baseline, units, height, activity, currency);

  ProfileForm copyWith({
    PersonalDetails? personal,
    JourneyBaseline? baseline,
    ProfileUnits? units,
    int? Function()? height,
    ProfileActivityLevel? Function()? activity,
    String? currency,
  }) => ProfileForm(
    personal: personal ?? this.personal,
    baseline: baseline ?? this.baseline,
    units: units ?? this.units,
    height: height == null ? this.height : height(),
    activity: activity == null ? this.activity : activity(),
    currency: currency ?? this.currency,
  );

  PersonalProfile toProfile({ProfileSection? section, PersonalProfile? previous}) {
    final other = previous == null ? this : ProfileForm.fromProfile(previous);
    final details = section == null || section == ProfileSection.personal ? personal : other.personal;
    final journey = section == null || section == ProfileSection.baseline ? baseline : other.baseline;
    final allUnits = section == null || section == ProfileSection.preferences;
    return PersonalProfile(
      name: details.name,
      dateOfBirth: details.birth,
      biologicalSex: details.sex,
      heightMillimetres: section == null || section == ProfileSection.height ? height : other.height,
      initialWeightGrams: journey.grams,
      journeyStartDate: journey.date,
      activityLevel: section == null || section == ProfileSection.activity ? activity : other.activity,
      preferredWeightUnit: allUnits || section == ProfileSection.baseline ? units.weight : other.units.weight,
      preferredHeightUnit: allUnits || section == ProfileSection.height ? units.height : other.units.height,
      preferredCurrency: section == null || section == ProfileSection.currency ? currency : other.currency,
      localPictureReference: previous?.localPictureReference,
    );
  }
}
