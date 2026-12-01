import 'package:drift/drift.dart';

import 'weight_measurements.dart' show UtcTimestampConverter;

@DataClassName('MealTemplateRow')
class MealTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get categoryId => text()();
  TextColumn get categoryLabel => text()();
  IntColumn get calories => integer().nullable()();
  IntColumn get proteinMilligrams => integer().nullable()();
  IntColumn get carbohydrateMilligrams => integer().nullable()();
  IntColumn get fatMilligrams => integer().nullable()();
  IntColumn get quantityMillis => integer().nullable()();
  TextColumn get quantityUnit => text().nullable()();
  IntColumn get priceMillis => integer().nullable()();
  TextColumn get currency => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer().map(const UtcTimestampConverter())();
  IntColumn get updatedAt => integer().map(const UtcTimestampConverter())();

  @override
  List<String> get customConstraints => [
    "CHECK (length(trim(name)) > 0 AND length(trim(category_label)) > 0)",
    'CHECK (calories BETWEEN 0 AND 1000000 AND protein_milligrams >= 0 '
        'AND carbohydrate_milligrams >= 0 AND fat_milligrams >= 0)',
    'CHECK (quantity_millis > 0 AND (quantity_millis IS NULL) = (quantity_unit IS NULL))',
    'CHECK (price_millis >= 0 AND (price_millis IS NULL) = (currency IS NULL))',
    "CHECK (currency IS NULL OR currency GLOB '[A-Z][A-Z][A-Z]')",
  ];
}
