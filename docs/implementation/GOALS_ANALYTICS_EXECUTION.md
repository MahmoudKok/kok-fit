# Goals, analytics, and quick logging

Branch `feat/goals-analytics-and-favorites`. Baseline `f720056` snapshots the goal persistence and estimation foundation from the original checkout at `fe14385`. The original checkout retains its pending edits.

| Milestone | Acceptance criteria and source review | Commit | Runtime |
| --- | --- | --- | --- |
| S4.3.2 Goals | Independent targets, weight ruler and optional date, illustrated journey, eligibility and energy estimates, revision history, live Today and Profile, save guard and retry | `4c73895` | Pending |
| S5.1 Analytics | Inclusive calendar periods, nutrition coverage and effective goals, activity, currency-grouped expenses | `8acc655` | Pending |
| S5.2 Weight | Daily latest weights, moving averages and contributing counts, extrema, change and goal metrics | `775e5fa` | Pending |
| S5.3 Progress | Shared period navigation, four analytics sections, chart inspection and localized summaries | `9c110c9` | Pending |
| S6.1 Templates | Additive schema, management and favorites, editable new meal drafts | `61781f7` | Pending |
| S6.2 Journal | Composable localized search, date and category filters, editable repeat drafts | `2a9f372` | Pending |

## S4.3.2

Used the supplied `kok-fit-goals.html` for the goal selector, journey and disclosure panels. Today keeps its approved ordering and retains coverage labels alongside recorded calorie balance. Goal revisions remain immutable, with baseline capture owned by the existing persistence transaction. Eligibility confirmation is scoped to the screen. Profile and Today share a reactive goal subscription. Reviewed save/back handling, locale keys, route registration and repository integration at source level.

Formatting, analysis, test execution, builds and launch are outside this run. Verify layout and behavior in English and Arabic, both themes, small and large widths, large text, reduced motion, and keyboard and touch input in a separate validation session.

## S5.1

Analytics queries use indexed inclusive local dates. The goal query includes the last revision before the range and revisions within it. Calendar arithmetic uses date fields carried at UTC midnight, and week grouping uses the same locale first weekday as Journal. Averages use days with the measured metric and expose coverage. Expenses are grouped by their stored ISO code with SYP first when present. Newest stored label within the group labels a category, while original rows retain every label. Reviewed query boundaries, snapshot subscriptions and deterministic calculation tests at source level. Test execution is pending.

## S5.2

Trend samples use the latest instant per stored date, then the greatest ID for tied instants. Period extrema include all original measurements. Change and rate use the first and last daily samples, with rate unavailable if their instants lack positive elapsed time. The weight query includes a six-day lead-in for rolling averages, while period summaries exclude those earlier rows. Goal progress uses the revision effective at the end of the selected period. Reviewed stored dates, tie handling, direction, missing values and the written fixtures. Test execution is pending.

## S5.3

Used the supplied Progress reference to guide the period controls and metric selector. Native charts share a calendar axis, render gaps and localized selected-point descriptions, and accept touch and button navigation. Cached FL Chart 1.1.1 and 1.2.0 require Equatable 2, while Kok Fit uses Equatable 3. The charts use no new package. Reviewed tab routing, snapshot replacement, empty and partial values, date controls, RTL and responsive layouts in source. Visual checks are pending.

## S6.1

Schema v6 adds only `meal_templates`; existing table and index definitions and previous snapshots were checked against v5. Templates store copies with nullable amounts, original currency and category label, and no record time. Add Meal applies a template with the current time and the date from the logging route. The shared form confirms replacement of an edited draft and uses the existing record save guard. The saved meals screen supports creation, editing, confirmed deletion, favorites, and local search. Reviewed the open, prefill, save and return routes and added migration coverage for v1 through v5 and a template isolation fixture.

The original cached Flutter package configuration matched the baseline lockfile. The sandboxed build-runner invocation encountered a Dart telemetry timestamp permission error while compiling its builder. The approved cached build-runner invocation succeeded, followed by the cached Drift schema dump. The app and written tests still require a validation session.

## S6.2

Journal changes the indexed subscription when a date range is selected. Text tokens, type and category compose against that subscription. The week strip still controls the selected log date and returns results to single-day scope when a day is chosen. Search accepts original names, labels and notes, with Arabic diacritic and letter normalization and case-insensitive English matching. Repeat passes values without the source ID and uses the selected Journal date and current local time. The existing editor commits the new record only after Save, and preserves the copied category label when the user keeps the category. Reviewed the flows from the Journal details dialog through the logging router, editors and repository inserts. Search and repeat fixtures were written and remain pending execution.

Source verification covered English and Arabic key and placeholder parity, locale constant references, relative Dart imports, the v5/v6 Drift snapshots and Git whitespace checks. The initial offline package command stalled inside the sandbox and was stopped. Using the baseline package configuration with the existing cached SDK and packages allowed the versioned schema and generated Drift source to be produced without changing dependencies.

## Pending validation

From the milestone worktree, use the existing Kok Office-aligned Flutter SDK and cached packages.

```powershell
flutter pub get --offline
flutter analyze
flutter test test/core_records_test.dart test/goals_test.dart test/analytics_test.dart test/weight_trends_test.dart test/journal_search_test.dart
flutter devices
flutter run
```

On a device, check a fresh database and an upgrade from v5 with existing records. In English and Arabic, exercise My Journey navigation, revision creation, cancellation and retry, Today coverage, Progress period and chart interactions, template selection and deletion, and Journal search and repeat. Check both themes, large text, narrow screens and reduced motion. Build, launch, automated tests and static analysis remain pending.
