import 'package:drift/drift.dart';

@DataClassName('PersonalProfileRow')
class PersonalProfiles extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get dateOfBirth => text().nullable()();
  IntColumn get heightMillimetres => integer().nullable()();
  IntColumn get initialWeightGrams => integer().nullable()();
  TextColumn get journeyStartDate => text().nullable()();
  TextColumn get biologicalSex => text().nullable()();
  TextColumn get activityLevel => text().nullable()();
  TextColumn get preferredWeightUnit => text()();
  TextColumn get preferredHeightUnit => text()();
  TextColumn get preferredCurrency => text().withDefault(const Constant('SYP'))();
  TextColumn get localPictureReference => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (length(trim(name)) > 0)',
    "CHECK (height_millimetres IS NULL OR "
        "(typeof(height_millimetres) = 'integer' AND height_millimetres > 0))",
    "CHECK (initial_weight_grams IS NULL OR "
        "(typeof(initial_weight_grams) = 'integer' AND initial_weight_grams > 0))",
    "CHECK (date_of_birth GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' "
        "AND date_of_birth >= '0001-01-01' "
        "AND date(date_of_birth, '+0 days') IS date_of_birth)",
    "CHECK (journey_start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' "
        "AND journey_start_date >= '0001-01-01' "
        "AND date(journey_start_date, '+0 days') IS journey_start_date)",
    "CHECK (biological_sex IN ('female', 'male'))",
    "CHECK (activity_level IN ('sedentary', 'lightlyActive', 'moderatelyActive', "
        "'veryActive', 'extraActive'))",
    "CHECK (preferred_weight_unit IN ('kilograms', 'pounds'))",
    "CHECK (preferred_height_unit IN ('centimetres', 'feetAndInches'))",
    "CHECK (preferred_currency GLOB '[A-Z][A-Z][A-Z]')",
  ];
}
