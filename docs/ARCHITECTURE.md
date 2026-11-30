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

## Assets and localization

Register grouped asset directories in `pubspec.yaml`. Runtime marks live directly under `assets/brand/`. Nested masters and launcher inputs remain available for integration. Fonts are registered in `pubspec.yaml` when licensed files are supplied for S1.2.

Easy Localization loads flat, matching English and Arabic JSON files in `assets/i18n/`. Run `pwsh -NoProfile -File tool/generate_locale_keys.ps1` after adding or removing a key. The generator checks key parity and writes `lib/generated/locale_keys.g.dart`. Preserve directional layout and format dates and numbers using the active locale. Use named arguments for localized unit patterns and plural entries for quantities. Locale changes affect display only.
