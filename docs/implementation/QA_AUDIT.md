# Kok Fit integrated QA audit

Scope is S6.2. The audit uses `fix/kok-fit-integrated-qa` in a dedicated worktree based on `7625cbc`. The functional baseline is `2a9f372`, followed by the milestone documentation update in `7625cbc`.

| Stage | Status | Evidence |
| --- | --- | --- |
| QA.2.1 Environment | Offline dependency resolution passed | Flutter 3.47.2 and Dart 3.13.2 meet the lockfile. `flutter pub get --offline` exited 0 without lockfile changes and generated package configuration for this worktree. Android SDK 37, NDK 28.2, Gradle 9.3.1, AGP 9.1.1 and Kotlin 2.4.21 are present. Cached Gradle ran `--offline --version` successfully. Kok Office at `175c7c5` uses compatible Dart constraints and the same compile SDK, Gradle wrapper, AGP and Kotlin versions based on its checked-in configuration. |
| QA.2.2 Static analysis | Passed after fixes | Initial `flutter analyze --no-pub` reported 7 errors, 1 warning and 10 infos. Rerun after the core fix reported zero diagnostics. |
| QA.2.3 Database integrity | Passed | Fresh v6 and v1–v5 upgrades matched the exported v6 tables, indexes and SQL definitions. SQLite integrity was `ok` in every successful fixture. An index name collision during upgrade rolled back the earlier steps. Test records were synthetic and in memory. |
| QA.2.4 Domain regression | Passed | Baseline suite ran 35 tests with one fixture failure. Goal direction, baseline and weight rate tests passed after correction, including in the full final rerun. |
| QA.2.5 Lifecycle and performance | Source review and targeted checks passed | Reviewed BLoC subscriptions, GetIt and database ownership, async write guards, navigation, range queries and chart repaint. Synthetic tests passed for the bounded predecessor query and favorite preview, and for duplicate editor submissions. |
| QA.2.6 UI and interactions | Targeted widget tests passed | Compared sources with the local S1.4, S2.2, S4.3 and remaining V1 references and the design system. English light and Arabic dark host tests use a 320 × 690 dp viewport, 1.7× text, reduced motion, synthetic records and 260 dp of keyboard insets during Journal search. |
| QA.2.7 Final regression | Passed | `flutter analyze --no-pub` returned zero diagnostics. `flutter test --no-pub --reporter expanded` returned 44 passed and zero failed, including the two integrated widget tests. Source and Git whitespace checks passed. |

## Issues

| ID | Severity | Defect and root cause | Reproduction evidence | Fix and verification | Commit |
| --- | --- | --- | --- | --- | --- |
| QA-01 | P1 | The app router omitted the existing debug gallery route name import. Activity summaries and Journal used a category lookup missing from the picker API. | Seven undefined references in the baseline analyzer. | Reused the gallery route constant and the activity picker's existing category definitions. Reanalysis passed. | `7c3a67d` |
| QA-02 | P3 | One redundant null assertion and ten analyzer lints across shared controls and editors. | Baseline analyzer warning and informational diagnostics. | Adjusted types, imports and flow control. Reanalysis passed. | `7c3a67d` |
| QA-03 | P3 | Upgrade fixtures omitted stored profile rows, full schema comparison and rollback coverage. | Existing assertions covered only five indexes and required every historical profile table to be empty. | Exercised preserved profile data, immutable goal rows and their ordering, all v6 schema objects and integrity checks. Forced an index failure to verify rollback. Migration suite passed with 13 tests at this stage. | `225a4a5` |
| QA-04 | P1 | Saving incomplete or wrong-direction goals could produce irrelevant goal revisions and report a loss or gain target as exceeded immediately. | A repository regression reproduced an appended loss revision with a null target. The approved My Journey reference checks the selected direction and requires a target. | Validate changes before appending, report invalid input in the editor and use the exact latest weight when choosing maintenance. Historical revisions and calorie-only edits retain their stored weight baseline. Goal regression passed. | `53b2380` |
| QA-05 | P3 | Weight-rate fixture expected an incorrect elapsed duration. | The baseline failure compared a 129-hour denominator with actual measurements from March 10 10:00 UTC to March 15 08:00 UTC. | Corrected the fixture to 118 hours. The production calculation already used elapsed time. | `53b2380` |
| QA-06 | P2 | Weight editing loaded every measurement for one comparison. Add Meal loaded every template for a three-item favorite preview, and the shell repeated that read for write feedback. | The predecessor and favorite filters ran in Dart after unbounded query emission. | Filter and limit both preview queries in SQLite. Retain the full history and saved-template lists for their dedicated screens. Repository regressions passed, including changes while subscribed. | `6d44072` |
| QA-07 | P2 | Journal search attached separate semantics nodes to its suffix button. Scrolling the populated field out of view left an invisible actionable node in the semantics tree. | The 320 dp widget tests triggered Flutter's invisible-node assertion in both locales. | Merge the clear action with its localized accessible name inside the suffix. Scrolling from search to the repeat flow passed with semantics enabled. | `c4220ec` |
| QA-08 | P2 | The date-range picker's Material header laid out the start date at its full width in a fixed row. | The Arabic dark-mode test at 320 dp and 1.7× text reported a 72 px overflow on opening the Journal picker. | Use localized compact date labels and compact header typography in narrow or scaled layouts. Journal and Progress share the picker. The tested Arabic picker opened and dismissed without an overflow. | `c4220ec` |
| QA-09 | P2 | The onboarding progress component supplied a localized percentage string to a Flutter semantics value that requires a machine-readable number. | The Arabic run rejected the percentage string with bidi marks when opening onboarding. | Keep the localized label and let Flutter supply the determinate numeric value. Arabic onboarding passed with semantics enabled. | `c4220ec` |
| QA-10 | P2 | Progress kept the first weekday from initial load after an in-app language change. | Changing English to Arabic retained Sunday instead of Saturday. Changing Arabic to English retained Saturday instead of Sunday. | Recompute period boundaries and grouping when the locale changes. The test switched both directions. | `c4220ec` |
| QA-11 | P2 | Root logging routes ignored the profile's saved weight unit and used a hard-coded SYP fallback for meal prices. | Source review found a kilograms-only ruler default, kg-only individual record display and SYP fallback irrespective of preferences. | Share the existing profile observation with logging, preserve recorded currencies, and use the preferred unit for display while storing grams. Widget tests checked pounds, a new USD meal and the original EUR meal. | `c4220ec` |

## Offline setup

- Flutter commands use cached packages and SDK artifacts. A loopback-only process proxy is set to prevent HTTP fallback from contacting external hosts.
- The SQLite native asset hook requires a Windows DLL. The audit worktree's ignored hook cache was seeded from a read-only copy of an existing local artifact, after verifying the full SHA-256 against the pinned sqlite3 3.5.2 package. Neither a package configuration nor dependency override was copied.
- The locale key generator ran with PowerShell 7 and produced identical tracked content. The cached AOT build_runner command regenerated identical Drift source. The Drift CLI exported an identical v6 snapshot to the ignored worktree directory. No generator workaround was required.
- Flutter's test runner uses a local WebSocket. The process proxy excludes loopback so the host tests communicate locally while external requests remain disabled.
- Final source checks matched 531 translation keys and placeholder lists, checked 517 referenced keys and 730 relative Dart links, and resolved all 123 package roots. Package constraints, lockfile, generated Drift source and schema snapshots match the baseline.

## Coverage and remaining validation

- Widget coverage includes Today-to-Journal navigation, date-range picker opening and dismissal, keyboard and search behavior, activity repeat with a revised name, all three record editor routes, onboarding, Profile, My Journey and goal history, Progress language changes, and saved meals and template editor routes. Domain tests exercise template independence, expense grouping, weight rates and goal history.
- Source review covers visual references, category icons, tap targets, chart labels and repaint logic, controls, empty and failure states, and route and draft handling. Logging retains drafts when switching logging types and discards them on leaving the route. Profile and My Journey confirm before discarding edited forms.
- Physical-device validation remains pending for Android and iOS, including native storage and restart persistence, platform keyboard and back behavior, real font rendering, assistive technology, both themes and directions, launchers, and visual fidelity. Use fresh or synthetic seeded data for upgrade testing.
- The broad-range Journal and chart paths were reviewed at source level. Host testing did not benchmark multi-year datasets or validate an Android or iOS build.

## Reproduce the host checks

Run from the QA worktree with the cached SDK and packages.

```powershell
flutter pub get --offline
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
git diff --check 7625cbc HEAD
```
