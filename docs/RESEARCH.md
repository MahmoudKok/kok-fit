# Repository research

These repositories were inspected as local, depth-one Git checkouts. The table pins the source revision for each finding. Cashew and WeightTrack use sparse working trees to omit unrelated content. No upstream code, datasets, or third-party art was imported into Kok Fit.

| Repository | Branch | Inspected commit | Code license |
| --- | --- | --- | --- |
| [Cashew](https://github.com/jameskokoska/Cashew) | `main` | [`9cfbe50c16d95429891d44faf5f2c77a3abdb93b`](https://github.com/jameskokoska/Cashew/commit/9cfbe50c16d95429891d44faf5f2c77a3abdb93b) | [GPL-3.0](https://github.com/jameskokoska/Cashew/blob/9cfbe50c16d95429891d44faf5f2c77a3abdb93b/LICENSE) |
| [FitBook](https://github.com/brandonp2412/FitBook) | `main` | [`7fd8d3c8574c2a571877949265596290943202eb`](https://github.com/brandonp2412/FitBook/commit/7fd8d3c8574c2a571877949265596290943202eb) | [MIT](https://github.com/brandonp2412/FitBook/blob/7fd8d3c8574c2a571877949265596290943202eb/LICENSE.md) |
| [OpenNutriTracker](https://github.com/simonoppowa/OpenNutriTracker) | `main` | [`5048a9b57f4ab08b17699af556c280f7f058e07c`](https://github.com/simonoppowa/OpenNutriTracker/commit/5048a9b57f4ab08b17699af556c280f7f058e07c) | [GPL-3.0](https://github.com/simonoppowa/OpenNutriTracker/blob/5048a9b57f4ab08b17699af556c280f7f058e07c/LICENSE) |
| [WeightTrack](https://github.com/SysAdminDoc/WeightTrack) | `main` | [`4384cdfa26711c522c7e26bdc0a43578cd6c9aa7`](https://github.com/SysAdminDoc/WeightTrack/commit/4384cdfa26711c522c7e26bdc0a43578cd6c9aa7) | [MIT](https://github.com/SysAdminDoc/WeightTrack/blob/4384cdfa26711c522c7e26bdc0a43578cd6c9aa7/LICENSE) |
| [storypad](https://github.com/theachoem/storypad) | `develop` | [`24f9d436bad10532e805e3bb841cbd687b27bff6`](https://github.com/theachoem/storypad/commit/24f9d436bad10532e805e3bb841cbd687b27bff6) | [GPL-3.0](https://github.com/theachoem/storypad/blob/24f9d436bad10532e805e3bb841cbd687b27bff6/LICENSE) |

## Cashew

Flutter app with Drift in `budget/lib/database`, screens in `budget/lib/pages`, and reusable entry and chart controls in `budget/lib/widgets`.

- [`budget/lib/pages/addTransactionPage.dart`](https://github.com/jameskokoska/Cashew/blob/9cfbe50c16d95429891d44faf5f2c77a3abdb93b/budget/lib/pages/addTransactionPage.dart) has `AddTransactionPage` and `_AddTransactionPageState.selectAmountPopup`, which let category selection advance to a focused amount entry sheet. Adapt the interaction idea to quick logging with an accessible direct-entry alternative. Keep validation and save rules out of the sheet.
- [`budget/lib/database/tables.dart`](https://github.com/jameskokoska/Cashew/blob/9cfbe50c16d95429891d44faf5f2c77a3abdb93b/budget/lib/database/tables.dart) has `FinanceDatabase.migration`, which gates Drift schema steps by the old version. Maintain versioned Kok Fit migrations from the first schema and test preservation of existing records when validation is authorized. Cashew's Firebase integrations and UI-to-database coupling are outside the planned Kok Fit architecture.

## FitBook

Flutter app organized around `lib/database`, `lib/diary`, `lib/food` and `lib/weight`, with exported Drift schema snapshots in `drift_schemas`.

- [`lib/database/diaries.dart`](https://github.com/brandonp2412/FitBook/blob/7fd8d3c8574c2a571877949265596290943202eb/lib/database/diaries.dart) defines `Diaries`: timestamp, quantity and unit, nullable food or meal links, and date and lookup indexes. Review indexes against Kok Fit's eventual diary queries. Store the values or recipe revision used at log time so edits to the catalog cannot change prior totals.
- [`lib/database/database.dart`](https://github.com/brandonp2412/FitBook/blob/7fd8d3c8574c2a571877949265596290943202eb/lib/database/database.dart) has `AppDatabase.migration`, with upgrade operations grouped in a transaction. Use Kok Fit's own schema and migration fixtures.
- [`lib/diary/diary_stats_utils.dart`](https://github.com/brandonp2412/FitBook/blob/7fd8d3c8574c2a571877949265596290943202eb/lib/diary/diary_stats_utils.dart) has `groupByDay`, which groups sorted diary rows and computes summaries. Its metric fallback treats missing values as zero. Kok Fit should preserve unknown values and use its own agreed day boundary for both lists and totals.

## OpenNutriTracker

Flutter app split across `lib/core/{data,domain,presentation}` and feature folders. Its persisted tracked days use Hive through a repository and data source; Kok Fit's persistence decision remains Drift.

- [`lib/features/meal_detail/util/meal_quantity_converter.dart`](https://github.com/simonoppowa/OpenNutriTracker/blob/5048a9b57f4ab08b17699af556c280f7f058e07c/lib/features/meal_detail/util/meal_quantity_converter.dart) centralizes gram/millilitre normalization in `convertQuantityToBaseUnit` and uses nullable energy in `kcalForQuantity`. Keep portion conversion shared across entry paths and preserve null separately from zero. Require explicit handling when no serving conversion is known.
- [`lib/core/utils/tracked_day_reconciler.dart`](https://github.com/simonoppowa/OpenNutriTracker/blob/5048a9b57f4ab08b17699af556c280f7f058e07c/lib/core/utils/tracked_day_reconciler.dart) has `reconcileTrackedDays` and `ensureTrackedDaysMatchEntries`, showing how aggregates can diverge from visible diary rows after day-boundary changes. Use one domain rule for day grouping and derive totals from entries where practical. Avoid copying repair routines or adopting the upstream zero fallback.
- [`lib/core/domain/usecase/compute_recipe_nutrition_usecase.dart`](https://github.com/simonoppowa/OpenNutriTracker/blob/5048a9b57f4ab08b17699af556c280f7f058e07c/lib/core/domain/usecase/compute_recipe_nutrition_usecase.dart) isolates recipe yield and nutrient calculation in `ComputeRecipeNutritionUseCase`. Independently define Kok Fit's rounding, missing-nutrient, and invalid-yield behavior when those rules are approved.

## WeightTrack

Native Android app with Compose UI and Room persistence in `app`, and independent Kotlin math in `core`. It is a behavior reference for Flutter, even where the implementations differ.

- [`core/src/main/java/com/weighttrack/core/math/TrendEngine.kt`](https://github.com/SysAdminDoc/WeightTrack/blob/4384cdfa26711c522c7e26bdc0a43578cd6c9aa7/core/src/main/java/com/weighttrack/core/math/TrendEngine.kt) separates `DailyWeight` (integer grams), `TrendPoint` (derived trend and nullable actual), and `TrendSeries.lastMeasured`. Keep measurements distinct from derived points and retain missing days. Canonical units and the smoothing policy need product approval.
- [`app/src/main/java/com/weighttrack/ui/components/TrendChart.kt`](https://github.com/SysAdminDoc/WeightTrack/blob/4384cdfa26711c522c7e26bdc0a43578cd6c9aa7/app/src/main/java/com/weighttrack/ui/components/TrendChart.kt) exposes chart summary semantics and distinguishes raw values and smoothed trends. Adapt the semantic treatment to FL Chart if analytics is approved.
- [`app/src/main/java/com/weighttrack/ui/components/WeightKeypad.kt`](https://github.com/SysAdminDoc/WeightTrack/blob/4384cdfa26711c522c7e26bdc0a43578cd6c9aa7/app/src/main/java/com/weighttrack/ui/components/WeightKeypad.kt) separates `KeypadValue` parsing and conversion from rendering. Retain an accessible direct entry path and validate localized input before conversion.

## storypad

Flutter journal with screens in `lib/views`, presentation pieces in `lib/widgets`, persistence in `lib/core/databases`, and translations in a separate tree.

- [`lib/views/calendar/calendar_view_model.dart`](https://github.com/theachoem/storypad/blob/24f9d436bad10532e805e3bb841cbd687b27bff6/lib/views/calendar/calendar_view_model.dart) keeps calendar month and selection in `CalendarViewModel`; [calendar content](https://github.com/theachoem/storypad/blob/24f9d436bad10532e805e3bb841cbd687b27bff6/lib/views/calendar/calendar_content.dart) lets the user jump to a month and formats the date with the active locale. Adapt the interaction for an approved Kok Fit history view using BLoC, Easy Localization, and accessible date controls.
- [`lib/core/initializers/database_initializer.dart`](https://github.com/theachoem/storypad/blob/24f9d436bad10532e805e3bb841cbd687b27bff6/lib/core/initializers/database_initializer.dart) separates startup initialization from explicit migration work in `DatabaseInitializer.migrateData`. Preserve that separation within the Drift composition root. Provider and ObjectBox are upstream choices.

## License and reuse boundaries

- **GPL-3.0 (Cashew, OpenNutriTracker, storypad).** Study behavior and reimplement independently from Kok Fit requirements. Distributing a covered derivative can require GPL licensing, notices, and corresponding source. Do not import or adapt upstream implementation code.
- **MIT (FitBook, WeightTrack).** The license allows reuse under its notice requirements, including preservation of the copyright and license text for copies or substantial portions. S0.2 uses these repositories as references only.
- **Data, imagery and trademarks.** Application code licenses do not establish rights for food datasets, logos, screenshots or other media. FitBook cites CORGIS and Open Food Facts. OpenNutriTracker cites Open Food Facts, USDA FoodData Central and BLS. WeightTrack credits Open Food Facts under ODbL. Confirm source-specific rights separately before considering any data import. None is required for this stage.

For Kok Fit, the strongest transferable ideas are focused logging with direct entry, snapshots for historical records, one day-boundary rule for lists and aggregates, independent unit conversion, and distinct raw versus derived weight readings. These are implementation recommendations contingent on the approved scope and do not change the technology stack.
