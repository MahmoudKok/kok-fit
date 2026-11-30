import 'package:drift/drift.dart';

import '../../../../../src/core/database/kok_database.dart';
import '../../../../../src/core/database/record_queries.dart';
import '../../../weight/domain/repositories/weight_repository.dart';
import '../../domain/entities/personal_profile.dart';
import '../../domain/repositories/profile_repository.dart';

final class DriftProfileRepository implements ProfileRepository {
  const DriftProfileRepository(this._db, this._weights);

  static const _profileId = 1;

  final KokDatabase _db;
  final WeightRepository _weights;

  @override
  Future<PersonalProfile?> read() => recordWrite(() async {
    final row = await _db.select(_db.personalProfiles).getSingleOrNull();
    return row == null ? null : _entity(row);
  });

  @override
  Future<void> create(PersonalProfile profile) => recordWrite(() async {
    final values = _values(profile).copyWith(id: const Value(_profileId));
    await _db.into(_db.personalProfiles).insert(values);
  });

  @override
  Future<void> update(PersonalProfile profile) => recordWrite(() async {
    final query = _db.update(_db.personalProfiles)
      ..where((table) => table.id.equals(_profileId));
    requireChanged(await query.write(_values(profile)));
  });

  @override
  Stream<PersonalProfile?> watch() => recordWatch(
    _db.select(_db.personalProfiles).watchSingleOrNull().map(
      (row) => row == null ? null : _entity(row),
    ),
  );

  @override
  Stream<int?> watchCurrentWeightGrams() =>
      _weights.watchLatest().map((measurement) => measurement?.draft.grams).distinct();

  PersonalProfilesCompanion _values(PersonalProfile profile) =>
      PersonalProfilesCompanion(
        name: Value(profile.name),
        dateOfBirth: Value(profile.dateOfBirth),
        heightMillimetres: Value(profile.heightMillimetres),
        initialWeightGrams: Value(profile.initialWeightGrams),
        journeyStartDate: Value(profile.journeyStartDate),
        biologicalSex: Value(profile.biologicalSex?.name),
        activityLevel: Value(profile.activityLevel?.name),
        preferredWeightUnit: Value(profile.preferredWeightUnit.name),
        preferredHeightUnit: Value(profile.preferredHeightUnit.name),
        preferredCurrency: Value(profile.preferredCurrency),
        localPictureReference: Value(profile.localPictureReference),
      );

  PersonalProfile _entity(PersonalProfileRow row) {
    final biologicalSex = row.biologicalSex;
    final activityLevel = row.activityLevel;
    return PersonalProfile(
      name: row.name,
      dateOfBirth: row.dateOfBirth,
      heightMillimetres: row.heightMillimetres,
      initialWeightGrams: row.initialWeightGrams,
      journeyStartDate: row.journeyStartDate,
      biologicalSex: biologicalSex == null ? null : BiologicalSex.values.byName(biologicalSex),
      activityLevel: activityLevel == null ? null : ProfileActivityLevel.values.byName(activityLevel),
      preferredWeightUnit: ProfileWeightUnit.values.byName(row.preferredWeightUnit),
      preferredHeightUnit: ProfileHeightUnit.values.byName(row.preferredHeightUnit),
      preferredCurrency: row.preferredCurrency,
      localPictureReference: row.localPictureReference,
    );
  }
}
