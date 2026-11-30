import '../entities/personal_profile.dart';

abstract interface class ProfileRepository {
  Future<PersonalProfile?> read();
  Future<void> create(PersonalProfile profile);
  Future<void> update(PersonalProfile profile);
  Stream<PersonalProfile?> watch();

  /// Emits the latest measurement in grams, or null when none exists.
  Stream<int?> watchCurrentWeightGrams();
}
