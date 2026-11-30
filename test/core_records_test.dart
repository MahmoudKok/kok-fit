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
import 'package:kok_fit/app/features/nutrition/domain/entities/meal.dart';
import 'package:kok_fit/app/features/weight/data/repositories/drift_weight_repository.dart';
import 'package:kok_fit/app/features/weight/domain/entities/weight_measurement.dart';
import 'package:kok_fit/src/core/database/kok_database.dart' show KokDatabase;

final _time = RecordTime(DateTime.utc(2026, 11, 29, 23), 120);
final _clock = DateTime.utc(2026, 12, 1);

void main() {
  for (final version in [1, 2]) {
    test('upgrades v$version to v3 and retains its historical records', () async {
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
        if (version == 2) {
          raw.execute('''
            INSERT INTO meal_records
              (id, name, category_id, category_label, calories, occurred_at,
               local_date, utc_offset_minutes, created_at, updated_at)
            VALUES (9, 'Soup', 'lunch', 'Lunch', NULL, $instant, '2026-11-30', 120, $instant, $instant)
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
      if (version == 2) {
        final meal = await DriftMealRepository(db).read(9);
        expect(meal.draft.category.label, 'Lunch');
        expect(meal.draft.calories, isNull);
      }
      final activities = DriftActivityRepository(db);
      final id = await activities.create(ActivityDraft(
        name: 'Walk', category: RecordCategory('walking', 'Walking'),
        durationMinutes: 20, caloriesBurned: 0, time: _time,
      ));
      expect((await activities.read(id)).draft.caloriesBurned, 0);
      final indexes = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      ).get();
      expect(indexes.map((row) => row.read<String>('name')), containsAll([
        'weight_measurements_local_date_idx', 'meal_records_local_date_idx',
        'activity_records_occurred_at_idx', 'activity_records_local_date_idx',
      ]));
    });
  }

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
