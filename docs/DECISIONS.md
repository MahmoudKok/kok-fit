# Engineering decisions

| Decision | Rationale |
| --- | --- |
| Feature-first Clean Architecture | Gives each workflow clear ownership and separates UI, domain rules, and data access. Layers are added when used. |
| Offline-first Drift and SQLite | Keeps product records local and supports transactions and explicit schema migrations. Database wiring starts with the first approved persisted workflow. |
| Easy Localization with bundled JSON | Provides one translation system with Flutter locale delegates and offline assets. The noncritical language override is stored locally and kept separate from the currently displayed locale. |
| Add dependencies at first use | Use flutter_bloc with event-driven BLoC for app and feature state. Use GetIt for composition, add Injectable when generation helps, and use GoRouter for routing. Use Freezed and json_serializable where they reduce meaningful duplication. Defer FL Chart, Flutter Local Notifications, and Hugeicons until required. |
| Separate value from display | Use deterministic calculations and preserve null, zero, historical units, and existing record meaning. Format output at the presentation boundary. |
| S1.1 theme foundation | Separate light and dark palettes, Flutter ColorScheme for standard roles, and KokColors for product semantics. InitAppBloc owns the theme preference and persists it through the settings repository. Champagne Sand stays tied to goals and milestones. |
| S1.1 typography | Readex Pro for Arabic, Manrope for English, and Space Grotesk for numeric displays. Keep Urbanist in the original wordmark. S1.2 bundles these variable fonts and retains Readex Pro as the Arabic-Indic numeral fallback. |
| Approved product scope | The supplied V1.0 source is stored verbatim in [PRODUCT_SCOPE.md](PRODUCT_SCOPE.md). Analytics and local reminders are in V1; implementation order remains a roadmap decision. The approved application typography above resolves the proposal in the product scope and differs from the identity guide's UI typography. |
| Flutter project layout | Follow Kok Office conventions for `app/features/`, `src/`, shared bootstrap, and `assets/brand/` and `assets/i18n/`. Each BLoC has one immutable Equatable state with `copyWith`. |
| Goals as immutable revisions | Append a revision for every change, including clearing. Historical dates resolve against the revision effective then, so goal changes cannot rewrite past analytics. |
| Energy estimation boundaries | Mifflin–St Jeor uses the latest recorded weight and requires an explicit adult, non-pregnant, non-breastfeeding confirmation. Activity factors are labelled as approximate assumptions. The service never prescribes a deficit, surplus, rate, or deadline and never adds exercise calories to the daily budget. |

## Open decisions

- Confirm units, precision, day boundaries, time zone policy, and the source of domain calculation rules before defining persistence.
- Verify mixed-script layout and launcher rendering on devices when validation is authorized.
- Confirm distribution rights for brand artwork and embedded fonts and record licenses for any standalone font files before bundling.
- Resolve whether guide examples such as the watch, widgets, and website belong to any future scope. They are visual references only in S0.2.
- Confirm the first persisted logging slice and the ordering of V1 analytics and local reminders.
