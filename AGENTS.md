# Working on Kok Fit

- Read `docs/PRODUCT_SCOPE.md` and `docs/DECISIONS.md` before changing behavior. Confirm unresolved product decisions against the approved V1 source.
- Work within the current stage and keep dependencies, layers, and abstractions proportional to the problem.
- Keep business rules and calculations deterministic and independent of Flutter and Drift. Widgets never access DAOs or database implementations directly.
- Keep missing values distinct from zero. Preserve historical records and define migrations or explicit transformations before changing stored meaning.
- Use Easy Localization with matching English and Arabic JSON keys. Use directional layout primitives and account for accessibility, responsiveness, reduced motion, and direct input.
- Never run Flutter or Dart formatting, analysis, or tests unless the user clearly and explicitly requests those commands. S0.1 also excludes build and app launch.
- Follow the Kok Office layout: feature code in `lib/app/features/`, shared infrastructure and resources in `lib/src/`, translations in `assets/i18n/`. Use BLoC throughout, with a single immutable Equatable state and `copyWith` per BLoC.
- Keep external repository clones out of Git. Track only approved visual references and their provenance.
