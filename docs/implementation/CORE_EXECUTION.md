# Core execution

Base: S3.1, `46797cf`. Branch: `codex/kok-fit-core`.

| Milestone | Implementation | Runtime verification |
| --- | --- | --- |
| S3.2 Weight repository | Implemented | Pending |
| S3.3 Weight logging | Implemented | Pending |
| S3.4 Meal tracking | Implemented | Pending |
| S3.5 Activity tracking | Implemented | Pending |
| S3.6 Today and Journal | Implemented | Pending |

Use the approved S1.4.1, S1.4.2, S1.4.3 and S2.2 references and current app components. Review and commit each slice in order. Code generation, schema exports and source checks are allowed. Formatting, analysis, automated tests, build and app launch are excluded from this execution.

## S3.2

Persist UTC milliseconds with the original calendar date and offset. Calendar ranges include both endpoints. Order newest first by occurrence and then descending ID. Creation and update audit values are assigned at write time.

Reviewed CRUD, inclusive date ranges, tied timestamps, nullable notes, error mapping and GetIt registration against the unchanged v1 table. Source and Git whitespace checks only.


## S3.3

The existing ruler stores selected units as grams after confirmation. The ruler starts at a neutral position for a new entry and requires interaction before saving. Existing values retain their gram precision on note-only edits. Logging switches keep the mounted draft and complete by popping to the origin. Weight history supports editing and confirmed deletion. Reviewed route wiring, shared editor guards and localization parity.


## S3.4

Schema v2 adds meals and custom categories with an additive, transactional upgrade. Code generation and v2 schema export succeeded. Compared the v1 entities with their v2 counterparts. Meals retain nullable calories, use whole milligrams for macros and fixed thousandths for quantities and prices, and preserve category labels after a rename. Category selection, optional details, and edit/delete use the Kok controls and shared editor flow. Favorites and templates remain in the product scope.


## S3.5

Schema v3 adds activity with original-date and occurrence indexes. Code generation and v3 schema export succeeded. Compared the v2 entities with their v3 counterparts. The activity picker, duration dial, optional estimates, intensity, distance, and note use the shared editor flow. Activity expenditure is recorded independently. Wrote focused upgrade, repository and precision tests in test/core_records_test.dart. Execution is pending authorization.

## S3.6

Today uses live daily totals and recent records, with actual weight measurements and recorded activity durations. It distinguishes no meals, unknown calories, partial totals and estimates for all logged meals. Weight goals and calorie targets display an unconfigured state. Journal uses the original local calendar date across all record types, sorts ties by record type then descending ID, and supports date selection, filtering, details, editing and confirmed deletion. Journal quick actions and the floating Add panel share the selected date while the logging route retains the originating tab.

## Integration review

- Verified GetIt registrations, route wiring, draft switches, submission guards, and feed subscription disposal at source level.
- Checked relative Dart imports, parts and exports, English and Arabic keys and interpolation placeholders, and Git whitespace.
- Generated Drift code and exported v2 and v3. Compared existing schema entities across versions and verified the v1 snapshot and approved references against S3.1.
- Reviewed coverage and ordering rules. Added focused migration, repository, amount and calorie-coverage tests for an authorized validation run.

## Pending validation

Run these commands from the repository in a validation session.

~~~powershell
flutter pub get
flutter analyze
flutter test test/core_records_test.dart
flutter devices
flutter run
~~~

Check fresh installs, upgrades from v1 and v2, persistence after restart, and all three record types on Android and iOS. On-device checks should cover Arabic and English, both themes, text scaling, reduced motion, and date and draft preservation through the quick logging routes.

Meal favorites and templates, goal configuration, and the full Progress and Profile experiences remain in their later scopes.
