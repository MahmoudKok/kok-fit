# Kok Fit

Kok Fit is an offline-first Flutter app for Android and iOS. This repository contains the app shell, English and Arabic localization, engineering documentation, and S0.2 research and brand assets.

From the repository root, resolve dependencies with `flutter pub get` using the installed Flutter SDK.

- [Product scope and source status](docs/PRODUCT_SCOPE.md)
- [Architecture and localization](docs/ARCHITECTURE.md)
- [Implementation roadmap](docs/ROADMAP.md)
- [Brand identity](docs/BRAND_IDENTITY.md) and [design system brief](docs/DESIGN_SYSTEM.md)
- [Engineering decisions and open questions](docs/DECISIONS.md)
- [Reference repository research](docs/RESEARCH.md)
- [Visual reference and asset inventory](references/visual/README.md)

The Flutter layout follows Kok Office. App features live in `lib/app/features/`, shared infrastructure and resources in `lib/src/`, and runtime identity and translation assets in `assets/brand/` and `assets/i18n/`. Regenerate localization keys after changing the key set with `pwsh -NoProfile -File tool/generate_locale_keys.ps1`.

See [AGENTS.md](AGENTS.md) for repository work rules.
