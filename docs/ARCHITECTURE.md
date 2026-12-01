# Architecture

Kok Fit follows the Flutter Kok Office layout. `main.dart` delegates to `main_shared.dart`. `AppInitializer` resolves local preferences before the first frame. `app/app.dart` owns the localization and BLoC providers. `app/main_app.dart` owns MaterialApp and consumes the root theme state.

| Location | Responsibility |
| --- | --- |
| `lib/app/features/<feature>/` | Feature code. Create `data/`, `domain/`, and `presentation/` only as required. |
| `lib/app/features/<feature>/presentation/bloc/` | Separate BLoC, event, and state files. |
| `lib/app/features/<feature>/presentation/screens/` | Feature screens and app entry points. |
| `lib/src/core/` | Shared infrastructure and the composition boundary. Resolve GetIt registrations at startup or when composing features. |
| `lib/src/localization/` | Supported languages and local language preferences. |
| `lib/src/resources/theme/` | Theme manager, semantic colors, and design tokens. |
| `lib/generated/` | Generated localization keys consumed by the UI. |

Presentation uses event-driven BLoC with one immutable Equatable state per BLoC and explicit `copyWith`. Keep persistence in data sources and repositories, policy and contracts in domain, and events and rendering in presentation. Theme writes are processed sequentially through the settings repository. Widgets dispatch events and never access Drift or the database.

Use constructor injection for dependencies. The current GetIt registrations are explicit in `src/core/di/service_locator.dart`. Integrate Injectable when there are enough registrations to benefit from generation. Adopt GoRouter when there is a production route graph. Use Drift and SQLite for product records. Preserve historical meaning through explicit migrations, keep storage values independent of language and presentation, and keep missing values distinct from zero.

## Local database

`KokDatabase` lives in `lib/src/core/database/`. The service locator owns one lazy instance and closes it when the registration is disposed. On native platforms, `driftDatabase` keeps `kok_fit.sqlite` in the application documents directory. An alternate `QueryExecutor` can be supplied through the database constructor.

- `weight_measurements` uses an auto-incrementing ID and stores positive whole grams. Convert display units at the feature boundary. Notes are nullable.
- `measured_at`, `created_at`, and `updated_at` store Unix milliseconds and decode as UTC. Writers supply all three timestamps. Set both audit timestamps on creation, then preserve `created_at` and advance `updated_at` on edits.
- Capture the measurement's original `local_date` as ASCII `YYYY-MM-DD` and its signed `utc_offset_minutes` east of UTC. Group by the stored date so travel or a device timezone change preserves the original calendar day. `measured_at` and `local_date` have separate non-unique indexes, so a day can contain multiple measurements.
- Meals and activities use the same time and date conventions. Both tables index occurrence and original calendar date. Calories and duration use whole units. Meal macros use milligrams, quantities and prices use thousandths, and activity distance uses metres. The repositories preserve nullable fields as unknown and retain the category label captured when the record's category was chosen.
- `personal_profiles` holds at most one explicitly created profile. Height uses whole millimetres and initial weight uses whole grams. Both can be unknown. Birth and journey start dates use calendar text in `YYYY-MM-DD` form. Current weight comes from the latest weight measurement.
- `goal_revisions` stores immutable goal configurations. Each revision has an effective local calendar date, a UTC creation timestamp, a nullable goal type, nullable target and baseline weights in grams, an optional target calendar date, and a nullable manual daily calorie target. Weight and calorie targets are independent. A revision with every goal field null clears them without deleting history. The table is empty on a clean install; no default revision is inserted.
- Resolution selects the latest revision whose `effective_date` is on or before the requested calendar date, then breaks same-day ties by `created_at` and descending `id`. New revisions always use the current local date, so earlier days continue to resolve to the revision that applied then.
- The baseline weight is copied from the latest valid measurement only when a weight goal is activated or changed. An unchanged weight goal, including a calorie-only change, keeps the stored baseline. Later measurement edits or deletions do not rewrite the revision.

### Goals and energy

`lib/app/features/goals/domain/` owns immutable goal revisions and the pure `EnergyEstimator`. The estimator implements Mifflin–St Jeor, derives age from the supplied birth and reference dates, and applies explicitly approximate activity factors. It returns an unavailable result with a reason when inputs are missing or unsupported, does not estimate for minors, and requires an explicit applicability confirmation. It never prescribes a deficit, surplus, rate of change, or deadline, and it never adds recorded activity expenditure to the daily budget.

### Migrations

Fresh installations create the current schema in a transaction. The v1-to-v2 upgrade adds meals and custom categories, v2-to-v3 adds activity, v3-to-v4 adds the empty profile table, and v4-to-v5 adds immutable goal revisions, and v5-to-v6 adds meal templates. Upgrades apply the missing steps in one transaction. Unsupported version changes fail. Verify each upgrade path against representative historical data before release.

Meal templates store independent snapshots of meal details and a favorite flag. Applying a template starts a new editable draft with the entry date supplied by the logging route. Changes to a template cannot propagate to meal records.

After changing the schema, run `flutter pub get` if dependencies changed, then run `dart run build_runner build`. Export the versioned schema with `dart run drift_dev schema dump lib/src/core/database/kok_database.dart docs/database`. Commit the generated database code and the new snapshot alongside the existing snapshots.

## Assets and localization

Register grouped asset directories in `pubspec.yaml`. Runtime marks live directly under `assets/brand/`. Nested masters and launcher inputs remain available for integration. Fonts are registered in `pubspec.yaml` when licensed files are supplied for S1.2.

Easy Localization loads flat, matching English and Arabic JSON files in `assets/i18n/`. Run `pwsh -NoProfile -File tool/generate_locale_keys.ps1` after adding or removing a key. The generator checks key parity and writes `lib/generated/locale_keys.g.dart`. Preserve directional layout and format dates and numbers using the active locale. Use named arguments for localized unit patterns and plural entries for quantities. Locale changes affect display only.
