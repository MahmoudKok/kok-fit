import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/features/activity/data/repositories/drift_activity_repository.dart';
import 'package:kok_fit/app/features/activity/domain/entities/activity.dart';
import 'package:kok_fit/app/features/dashboard/domain/health_records.dart';
import 'package:kok_fit/app/features/logging/domain/record_amount.dart';
import 'package:kok_fit/app/features/logging/domain/record_category.dart';
import 'package:kok_fit/app/features/logging/domain/record_time.dart';
import 'package:kok_fit/app/features/nutrition/data/repositories/drift_meal_repository.dart';
import 'package:kok_fit/app/features/nutrition/data/repositories/drift_meal_template_repository.dart';
import 'package:kok_fit/app/features/nutrition/domain/entities/meal.dart';
import 'package:kok_fit/app/features/profile/data/repositories/drift_profile_repository.dart';
import 'package:kok_fit/app/features/profile/domain/entities/personal_profile.dart';
import 'package:kok_fit/app/features/weight/data/repositories/drift_weight_repository.dart';
import 'package:kok_fit/app/features/weight/domain/entities/weight_measurement.dart';
import 'package:kok_fit/src/core/database/kok_database.dart' show KokDatabase;

final _time = RecordTime(DateTime.utc(2026, 11, 29, 23), 120);
final _clock = DateTime.utc(2026, 12, 1);

void main() {
  for (final version in [1, 2, 3, 4, 5]) {
    test('upgrades v$version to v6 and retains its historical records', () async {
      final snapshot = jsonDecode(File('docs/database/drift_schema_v$version.json').readAsStringSync())
          as Map<String, dynamic>;
      final db = KokDatabase(NativeDatabase.memory(setup: (raw) {
        for (final entity in snapshot['fixed_sql'] as List) {
          for (final statement in entity['sql'] as List) {
            if (statement['dialect'] == 'sqlite') raw.execute(statement['sql'] as String);
          }
        }
        final instant = _time.utc.millisecondsSinceEpoch;
        raw.execute('''
          INSERT INTO weight_measurements
            (id, weight_grams, note, measured_at, local_date, utc_offset_minutes, created_at, updated_at)
          VALUES (7, 70453, 'historical', $instant, '2026-11-30', 120, $instant, $instant)
        ''');
        if (version >= 2) {
          raw.execute("INSERT INTO health_categories (kind, label) VALUES ('meal', 'Homemade')");
          raw.execute('''
            INSERT INTO meal_records
              (id, name, category_id, category_label, calories, occurred_at,
               local_date, utc_offset_minutes, created_at, updated_at)
            VALUES (9, 'Soup', 'lunch', 'Lunch', NULL, $instant, '2026-11-30', 120, $instant, $instant)
          ''');
        }
        if (version >= 3) {
          raw.execute('''
            INSERT INTO activity_records
              (id, name, category_id, category_label, duration_minutes, occurred_at,
               local_date, utc_offset_minutes, created_at, updated_at)
            VALUES (11, 'Walk', 'walking', 'Walking', 35, $instant,
                    '2026-11-30', 120, $instant, $instant)
          ''');
        }
        if (version >= 5) {
          raw.execute('''
            INSERT INTO goal_revisions (effective_date, created_at, daily_calorie_target)
            VALUES ('2026-11-30', $instant, 2100)
          ''');
        }
        raw.execute('PRAGMA user_version = $version');
      }));
      addTearDown(db.close);

      final weight = await DriftWeightRepository(db).read(7);
      expect(weight.draft.grams, 70453);
      expect(weight.draft.time, _time);
      expect(weight.localDate, '2026-11-30');
      expect(weight.createdAt, _time.utc);
      if (version >= 2) {
        final meals = DriftMealRepository(db);
        final meal = await meals.read(9);
        expect(meal.draft.category.label, 'Lunch');
        expect(meal.draft.calories, isNull);
        expect((await meals.categories.watch().first).single.label, 'Homemade');
      }
      final activities = DriftActivityRepository(db);
      if (version >= 3) {
        expect((await activities.read(11)).draft.durationMinutes, 35);
      }
      final profiles = DriftProfileRepository(db, DriftWeightRepository(db));
      expect(await profiles.read(), isNull);
      expect(await profiles.watchCurrentWeightGrams().first, 70453);
      final id = await activities.create(ActivityDraft(
        name: 'Walk', category: RecordCategory('walking', 'Walking'),
        durationMinutes: 20, caloriesBurned: 0, time: _time,
      ));
      expect((await activities.read(id)).draft.caloriesBurned, 0);
      expect(await DriftMealTemplateRepository(db).watch().first, isEmpty);
      if (version >= 5) {
        final row = await db.customSelect('SELECT daily_calorie_target FROM goal_revisions').getSingle();
        expect(row.read<int>('daily_calorie_target'), 2100);
      }
      final indexes = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      ).get();
      expect(indexes.map((row) => row.read<String>('name')), containsAll([
        'weight_measurements_local_date_idx', 'meal_records_local_date_idx',
        'activity_records_occurred_at_idx', 'activity_records_local_date_idx',
        'goal_revisions_effective_date_idx',
      ]));
    });
  }

  test('meal templates retain snapshot values and never rewrite logged meals', () async {
    final db = KokDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final meals = DriftMealRepository(db, clock: () => _clock);
    final templates = DriftMealTemplateRepository(db, clock: () => _clock);
    final category = await meals.categories.create('Home');
    final original = MealDraft(name: 'Soup', category: category, time: _time,
      proteinMilligrams: 0, priceMillis: 10000, currency: 'USD', note: 'warm');
    final mealId = await meals.create(original);
    final tplId = await templates.create((await meals.read(mealId)).draft, favorite: true);
    await meals.categories.rename(category.id, 'Renamed');
    final stored = await templates.read(tplId);
    expect(stored.favorite, isTrue);
    expect(stored.details.calories, isNull);
    expect(stored.details.proteinMilligrams, 0);
    expect(stored.details.category.label, 'Home');
    final copyId = await meals.create(MealDraft.fromDetails(stored.details,
      RecordTime(DateTime.utc(2026, 12, 1, 11), 120)), copiedCategory: stored.details.category);
    expect(copyId, isNot(mealId));
    expect((await meals.read(copyId)).draft.category.label, 'Home');
    expect((await meals.read(copyId)).draft.currency, 'USD');

    await templates.update(tplId, MealDetails(name: 'Salad', category: category));
    expect((await templates.read(tplId)).favorite, isTrue);
    await templates.setFavorite(tplId, false);
    await templates.delete(tplId);
    expect(await templates.watch().first, isEmpty);
    expect((await meals.read(mealId)).draft, original);
    expect((await meals.read(copyId)).draft.name, 'Soup');
  });

  test('profile changes preserve calendar dates and follow recorded weight', () async {
    final db = KokDatabase(NativeDatabase.memory());
    final weights = DriftWeightRepository(db);
    final repository = DriftProfileRepository(db, weights);
    final profiles = StreamIterator(repository.watch());
    final currentWeight = StreamIterator(repository.watchCurrentWeightGrams());
    addTearDown(() async {
      await profiles.cancel();
      await currentWeight.cancel();
      await db.close();
    });

    expect(await profiles.moveNext(), isTrue);
    expect(profiles.current, isNull);
    final initial = PersonalProfile(
      name: 'Sam',
      dateOfBirth: '2000-02-29',
      heightMillimetres: 1745,
      initialWeightGrams: 71234,
      journeyStartDate: '2026-11-30',
      biologicalSex: BiologicalSex.female,
      activityLevel: ProfileActivityLevel.lightlyActive,
      preferredWeightUnit: ProfileWeightUnit.kilograms,
      preferredHeightUnit: ProfileHeightUnit.centimetres,
      localPictureReference: 'profile/avatar.jpg',
    );
    await repository.create(initial);
    expect(await profiles.moveNext(), isTrue);
    expect(profiles.current, initial);
    expect(profiles.current?.preferredCurrency, 'SYP');
    expect(await currentWeight.moveNext(), isTrue);
    expect(currentWeight.current, isNull);

    final weightId = await weights.create(WeightDraft(grams: 70912, time: _time));
    expect(await currentWeight.moveNext(), isTrue);
    expect(currentWeight.current, 70912);

    final updated = PersonalProfile(
      name: initial.name,
      dateOfBirth: initial.dateOfBirth,
      heightMillimetres: initial.heightMillimetres,
      initialWeightGrams: initial.initialWeightGrams,
      journeyStartDate: initial.journeyStartDate,
      preferredWeightUnit: ProfileWeightUnit.pounds,
      preferredHeightUnit: ProfileHeightUnit.feetAndInches,
    );
    await expectLater(repository.create(updated), throwsA(isA<RecordFailure>()));
    expect(await repository.read(), initial);
    await repository.update(updated);
    expect(await profiles.moveNext(), isTrue);
    expect(profiles.current, updated);

    await weights.delete(weightId);
    expect(await currentWeight.moveNext(), isTrue);
    expect(currentWeight.current, isNull);
  });

  test('fresh database preserves null, zero and historical category labels', () async {
    final db = KokDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftMealRepository(db, clock: () => _clock);
    final category = await repository.categories.create('Homemade');
    final first = await repository.create(MealDraft(name: 'Soup', category: category, time: _time));
    await repository.categories.rename(category.id, 'From home');
    await repository.update(first, MealDraft(name: 'Soup', category: category, time: _time));
    final second = await repository.create(MealDraft(
      name: 'Tea', category: category, calories: 0, time: _time,
    ));
    final range = RecordDateRange.day(DateTime.utc(2026, 11, 30));
    final records = await repository.watchRange(range).first;
    expect(records.map((record) => record.id), [second, first]);
    expect(records.map((record) => record.draft.calories), [0, null]);
    expect(records.map((record) => record.draft.category.label), ['From home', 'Homemade']);
    expect(records.last.createdAt, _clock);
    await repository.delete(first);
    await expectLater(
      repository.read(first),
      throwsA(isA<RecordFailure>().having((error) => error.issue, 'issue', RecordIssue.missing)),
    );
  });

  test('weight edits preserve grams and audit creation time', () async {
    final db = KokDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var now = _clock;
    final repository = DriftWeightRepository(db, clock: () => now);
    final id = await repository.create(WeightDraft(grams: 70043, time: _time));
    now = now.add(const Duration(seconds: 1));
    await repository.update(id, WeightDraft(grams: 70043, time: _time, note: 'Home'));
    final latest = await repository.watchLatest().first;
    expect(latest?.draft.grams, 70043);
    expect(latest?.createdAt, _clock);
    expect(latest?.updatedAt, now);
  });

  test('fixed precision keeps localized zero distinct from blank', () {
    expect(parseRecordAmount(''), isNull);
    expect(parseRecordAmount('٠'), 0);
    expect(parseRecordAmount('١٢٫٣٤٥', decimalPlaces: 3), 12345);
    expect(() => parseRecordAmount('1.0001', decimalPlaces: 3), throwsA(isA<RecordFailure>()));
  });

  test('calorie coverage distinguishes a partial known zero from no records', () {
    expect(RecordedCalories.from([]).coverage, CalorieCoverage.noRecords);
    expect(RecordedCalories.from([null]).coverage, CalorieCoverage.unknown);
    final partial = RecordedCalories.from([0, null]);
    expect(partial.coverage, CalorieCoverage.partial);
    expect(partial.value, 0);
    final complete = RecordedCalories.from([0, 42]);
    expect(complete.coverage, CalorieCoverage.complete);
    expect(complete.value, 42);
  });
}
