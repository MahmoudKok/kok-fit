import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/features/goals/data/repositories/drift_goal_repository.dart';
import 'package:kok_fit/app/features/goals/domain/energy_estimator.dart';
import 'package:kok_fit/app/features/goals/domain/entities/goal_revision.dart';
import 'package:kok_fit/app/features/logging/domain/record_time.dart';
import 'package:kok_fit/app/features/profile/domain/entities/personal_profile.dart';
import 'package:kok_fit/app/features/weight/data/repositories/drift_weight_repository.dart';
import 'package:kok_fit/app/features/weight/domain/entities/weight_measurement.dart';
import 'package:kok_fit/src/core/database/kok_database.dart' show KokDatabase;

void main() {
  group('goal revisions', () {
    late KokDatabase db;
    late DriftWeightRepository weights;
    late DateTime now;
    late DriftGoalRepository goals;

    setUp(() {
      db = KokDatabase(NativeDatabase.memory());
      weights = DriftWeightRepository(db);
      now = DateTime(2026, 11, 30, 9);
      goals = DriftGoalRepository(db, weights, clock: () => now);
    });

    tearDown(() => db.close());

    test('saves from the current local date and preserves history', () async {
      await weights.create(
        WeightDraft(
          grams: 80000,
          time: RecordTime(now, now.timeZoneOffset.inMinutes),
        ),
      );
      final first = await goals.save(
        GoalDraft(
          type: GoalType.lose,
          targetWeightGrams: 72000,
          targetDate: '2027-03-01',
          dailyCalorieTarget: 2000,
        ),
      );
      expect(first.effectiveDate, '2026-11-30');
      expect(first.baselineWeightGrams, 80000);
      expect(first.createdAt.isUtc, isTrue);

      now = DateTime(2026, 11, 30, 10);
      final second = await goals.save(
        GoalDraft(
          type: GoalType.lose,
          targetWeightGrams: 72000,
          targetDate: '2027-03-01',
          dailyCalorieTarget: 1900,
        ),
      );
      expect(second.baselineWeightGrams, 80000);

      now = DateTime(2026, 12, 1, 8);
      await weights.create(
        WeightDraft(
          grams: 79000,
          time: RecordTime(now, now.timeZoneOffset.inMinutes),
        ),
      );
      final third = await goals.save(
        GoalDraft(
          type: GoalType.lose,
          targetWeightGrams: 70000,
          dailyCalorieTarget: 1900,
        ),
      );
      expect(third.effectiveDate, '2026-12-01');
      expect(third.baselineWeightGrams, 79000);

      expect(await goals.resolveEffectiveOn('2026-11-29'), isNull);
      expect(await goals.resolveEffectiveOn('2026-11-30'), second);
      expect(await goals.resolveEffectiveOn('2026-12-01'), third);

      final history = await goals.watchHistory().first;
      expect(history.map((revision) => revision.id), [
        third.id,
        second.id,
        first.id,
      ]);
      expect(
        (await goals.resolveEffectiveOn('2026-12-01'))?.baselineWeightGrams,
        79000,
      );
    });

    test('clearing appends a revision without deleting history', () async {
      final first = await goals.save(
        GoalDraft(
          type: GoalType.maintain,
          targetWeightGrams: 75000,
          dailyCalorieTarget: 2200,
        ),
      );
      final cleared = await goals.save(GoalDraft());

      expect(cleared.isCleared, isTrue);
      expect(cleared.baselineWeightGrams, isNull);
      expect(await goals.resolveEffectiveOn('2026-11-30'), cleared);
      expect((await goals.watchHistory().first).map((revision) => revision.id), [
        cleared.id,
        first.id,
      ]);
    });

    test('rejects incomplete or wrong-direction goals without writing history', () async {
      await weights.create(WeightDraft(grams: 80453, time: RecordTime.local(now)));
      for (final makeDraft in <GoalDraft Function()>[
        () => GoalDraft(type: GoalType.lose),
        () => GoalDraft(targetWeightGrams: 75000),
        () => GoalDraft(targetDate: '2027-01-01'),
        () => GoalDraft(type: GoalType.lose, targetWeightGrams: 81000),
        () => GoalDraft(type: GoalType.lose, targetWeightGrams: 80453),
        () => GoalDraft(type: GoalType.gain, targetWeightGrams: 80000),
        () => GoalDraft(type: GoalType.maintain, targetWeightGrams: 80500),
      ]) {
        await expectLater(
          Future.sync(() => goals.save(makeDraft())),
          throwsA(isA<RecordFailure>().having((error) => error.issue, 'issue', RecordIssue.invalid)),
        );
      }
      expect(await goals.watchHistory().first, isEmpty);
      final valid = await goals.save(
        GoalDraft(type: GoalType.maintain, targetWeightGrams: 80453),
      );
      expect(valid.baselineWeightGrams, 80453);
    });

    test('a calorie-only revision keeps the original baseline after passing the target', () async {
      await weights.create(WeightDraft(grams: 80000, time: RecordTime.local(now)));
      final draft = GoalDraft(type: GoalType.lose, targetWeightGrams: 75000);
      final first = await goals.save(draft);
      now = now.add(const Duration(hours: 1));
      await weights.create(WeightDraft(grams: 74000, time: RecordTime.local(now)));

      final second = await goals.save(GoalDraft(
        type: draft.type, targetWeightGrams: draft.targetWeightGrams, dailyCalorieTarget: 2100,
      ));
      expect(second.baselineWeightGrams, first.baselineWeightGrams);
      expect(await goals.watchHistory().first, [second, first]);
    });

    test('same-day revisions resolve by creation time and identifier', () async {
      final first = await goals.save(GoalDraft(dailyCalorieTarget: 2000));
      final second = await goals.save(GoalDraft(dailyCalorieTarget: 2100));

      expect(second.createdAt, first.createdAt);
      expect(await goals.resolveEffectiveOn('2026-11-30'), second);
    });

    test('current and history streams react to new revisions', () async {
      final current = StreamIterator(goals.watchCurrent());
      final history = StreamIterator(goals.watchHistory());
      addTearDown(() async {
        await current.cancel();
        await history.cancel();
      });

      expect(await current.moveNext(), isTrue);
      expect(current.current, isNull);
      expect(await history.moveNext(), isTrue);
      expect(history.current, isEmpty);

      final saved = await goals.save(GoalDraft(dailyCalorieTarget: 2000));
      expect(await current.moveNext(), isTrue);
      expect(current.current, saved);
      expect(await history.moveNext(), isTrue);
      expect(history.current, [saved]);
    });

    test('watchEffectiveOn follows the requested historical date', () async {
      final first = await goals.save(GoalDraft(dailyCalorieTarget: 2000));
      now = DateTime(2026, 12, 2);
      final second = await goals.save(GoalDraft(dailyCalorieTarget: 2100));

      expect(await goals.watchEffectiveOn('2026-12-01').first, first);
      expect(await goals.watchEffectiveOn('2026-12-02').first, second);
    });
  });

  group('goal schema migrations', () {
    test('upgrades v4 through goal and template schemas and retains existing records', () async {
      final snapshot =
          jsonDecode(
                File(
                  'docs/database/drift_schema_v4.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final db = KokDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            for (final entity in snapshot['fixed_sql'] as List) {
              for (final statement in entity['sql'] as List) {
                if (statement['dialect'] == 'sqlite') {
                  raw.execute(statement['sql'] as String);
                }
              }
            }
            final instant = DateTime.utc(
              2026,
              11,
              30,
              10,
            ).millisecondsSinceEpoch;
            raw.execute('''
              INSERT INTO weight_measurements
                (id, weight_grams, note, measured_at, local_date, utc_offset_minutes, created_at, updated_at)
              VALUES (7, 70453, 'historical', $instant, '2026-11-30', 120, $instant, $instant)
            ''');
            raw.execute('PRAGMA user_version = 4');
          },
        ),
      );
      addTearDown(db.close);

      final weights = DriftWeightRepository(db);
      final goals = DriftGoalRepository(
        db,
        weights,
        clock: () => DateTime(2026, 11, 30, 12),
      );
      final revision = await goals.save(
        GoalDraft(type: GoalType.lose, targetWeightGrams: 70000),
      );

      expect(revision.baselineWeightGrams, 70453);
      expect((await weights.read(7)).draft.grams, 70453);
      final version = await db
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 6);
    });

    test('creates goal revisions on a clean install', () async {
      final db = KokDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final goals = DriftGoalRepository(
        db,
        DriftWeightRepository(db),
        clock: () => DateTime(2026, 11, 30),
      );

      expect(await goals.resolveEffectiveOn('2026-11-30'), isNull);
      expect(await goals.watchHistory().first, isEmpty);
    });
  });

  group('energy estimator', () {
    const estimator = EnergyEstimator();

    EnergyEstimateInput request({
      EnergyApplicability applicability = EnergyApplicability.confirmed,
      String referenceDate = '2026-11-30',
      String? dateOfBirth = '1996-11-30',
      int? weightGrams = 80000,
      int? heightMillimetres = 1800,
      BiologicalSex? biologicalSex = BiologicalSex.male,
      ProfileActivityLevel? activityLevel = ProfileActivityLevel.moderatelyActive,
    }) => EnergyEstimateInput(
      referenceDate: referenceDate,
      applicability: applicability,
      weightGrams: weightGrams,
      heightMillimetres: heightMillimetres,
      dateOfBirth: dateOfBirth,
      biologicalSex: biologicalSex,
      activityLevel: activityLevel,
    );

    test('uses Mifflin–St Jeor for male resting energy', () {
      final result = estimator.estimate(request());

      expect(result.isAvailable, isTrue);
      expect(result.ageYears, 30);
      expect(result.activityFactor, 1.55);
      expect(result.restingEnergyKcal, closeTo(1780, 0.000001));
      expect(result.maintenanceEnergyKcal, closeTo(2759, 0.000001));
      expect(result.reason, isNull);
    });

    test('uses the female constant and sedentary factor', () {
      final result = estimator.estimate(
        request(
          weightGrams: 60000,
          heightMillimetres: 1650,
          biologicalSex: BiologicalSex.female,
          activityLevel: ProfileActivityLevel.sedentary,
        ),
      );

      expect(result.restingEnergyKcal, closeTo(1320.25, 0.000001));
      expect(result.maintenanceEnergyKcal, closeTo(1584.3, 0.000001));
    });

    test('counts completed years before the birthday', () {
      final result = estimator.estimate(
        request(referenceDate: '2026-11-29'),
      );

      expect(result.ageYears, 29);
    });

    test('requires applicability confirmation', () {
      final result = estimator.estimate(
        request(applicability: EnergyApplicability.notConfirmed),
      );

      expect(
        result.reason,
        EnergyUnavailableReason.applicabilityNotConfirmed,
      );
    });

    test('refuses minors', () {
      final result = estimator.estimate(
        request(dateOfBirth: '2009-01-01'),
      );

      expect(result.reason, EnergyUnavailableReason.minor);
      expect(result.restingEnergyKcal, isNull);
      expect(result.maintenanceEnergyKcal, isNull);
    });

    test('returns clear reasons for missing or unsupported inputs', () {
      expect(
        estimator.estimate(request(weightGrams: null)).reason,
        EnergyUnavailableReason.weightMissing,
      );
      expect(
        estimator.estimate(request(heightMillimetres: null)).reason,
        EnergyUnavailableReason.heightMissing,
      );
      expect(
        estimator.estimate(request(biologicalSex: null)).reason,
        EnergyUnavailableReason.biologicalSexMissing,
      );
      expect(
        estimator.estimate(request(activityLevel: null)).reason,
        EnergyUnavailableReason.activityLevelMissing,
      );
      expect(
        estimator.estimate(
          request(activityLevel: ProfileActivityLevel.extraActive),
        ).reason,
        EnergyUnavailableReason.activityLevelUnsupported,
      );
      expect(
        estimator.estimate(request(dateOfBirth: null)).reason,
        EnergyUnavailableReason.dateOfBirthMissing,
      );
      expect(
        estimator.estimate(request(referenceDate: '2026-02-30')).reason,
        EnergyUnavailableReason.referenceDateInvalid,
      );
    });

    test('rejects a birth date after the reference date', () {
      final result = estimator.estimate(
        request(dateOfBirth: '2026-12-01', referenceDate: '2026-11-30'),
      );

      expect(
        result.reason,
        EnergyUnavailableReason.dateOfBirthAfterReferenceDate,
      );
    });
  });
}
