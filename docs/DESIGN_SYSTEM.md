# Kok Fit design system

S1.1 establishes the theme and tokens for **Interactive Organic Luxury**. Larger backdrop areas stay quiet and warm, while inputs and feedback provide clear interaction. The [approved product scope](PRODUCT_SCOPE.md) and [brand identity](BRAND_IDENTITY.md) govern future components.

## Color

| Brand primitive | Value |
| --- | --- |
| Deep Forest | `#172B25` |
| Botanical Sage | `#729583` |
| Soft Pistachio | `#C4D4AD` |
| Warm Ivory | `#F4F1E8` |
| Champagne Sand | `#D4B58C` |
| Midnight Forest | `#101C18` |

`KokBrand` contains brand primitives. `KokTheme` maps independent light and dark palettes to Flutter `ColorScheme`, including primary and secondary colors, surfaces, text, outlines, error, and inverse colors. `KokColors` adds app background, elevated surfaces, muted text, dividers, interaction states, statuses, and visualization roles. Use these semantic roles in UI components. Existing exported artwork retains its original colors.

Light mode uses an ivory backdrop, warm near-white surfaces, and forest text. Dark mode uses a midnight backdrop, several forest surface levels, ivory text, and restrained pistachio accents. Elevated surfaces remain distinguishable without relying on shadows. Full text colors are designed against their intended backgrounds. Decorative dividers and chart grids are intentionally quieter than input outlines and focus indicators.

Use success, warning, error, and information for actual system feedback. Nutrition, activity, and weight have their own identifiers. Weight measurements, calculated trends, and goals have separate tokens. In charts pair color with labels, marker shapes or line patterns so the distinction remains available without color. Champagne Sand marks goals and meaningful milestones. Use `goalOutline` when a goal stroke needs more contrast on light surfaces.

## Layout and interaction

| Token group | Scale or role |
| --- | --- |
| `KokSpace` | 4, 8, 12, 16, 20, 24, 32, 40, 48, 64 dp |
| `KokRadius` | 8, 12, 16, 20, 24, 32 dp, and full |
| `KokLayout` | 20 dp screen padding, 48 dp minimum touch target, 52 dp minimum button height, 56 dp minimum input height |
| `KokElevation` | Flat 0, low 1, raised 3, overlay 6 dp. Use surface contrast first and soft shadows second. |
| `KokInteraction` | Hover 8%, press 12%, focus 14%, selected 18%, disabled 12%, and 2 dp focus borders. The semantic palette supplies opaque selected and disabled surfaces where contrast depends on the background. |
| `KokMotion` | Fast 120 ms, standard 220 ms, emphasized 320 ms. Use the responsive, standard and emphasized curves for the matching interaction. |

`KokMotion.durationOf` and `KokMotion.styleOf` return immediate transitions when the system requests reduced motion. App theme changes and preview overlays use these settings. Keep directional layout and scalable text enabled for English and Arabic. Product controls that offer gesture input must also support direct input.

## App defaults and preview

`KokTheme` defines the text hierarchy, button variants, inputs, cards, dividers, dialogs, bottom sheets, snackbars, selection controls, and system overlay styles. `AppInitializer` restores the local setting before rendering. `InitAppBloc` owns the current System, Light, or Dark preference and dispatches changes through the settings repository. Open the localized Design System Gallery from the Profile tab in every build so the owner can review the system on device.

## Core components

Shared presentation widgets live in `lib/src/core/widgets/`. Import the file for the component in use. Pass localized labels and callbacks from the feature. The gallery in `lib/app/features/design_system/` uses sample values and local state.

| Component | Usage |
| --- | --- |
| `KokButton`, `KokIconButton` | Choose primary for the main action, secondary for a supporting action, outlined for an independent alternative, and text for a low-emphasis action. Supply a localized name for every icon button. Pass a null callback to disable and set `loading` while an action is pending. |
| `KokInput` | Choose text, number, search, or multiline through `KokInputKind`. Provide a controller for imperative editing or a clearable search field. Use `validator` with a Flutter `Form` or supply explicit error and success messages. Numerical inputs provide the keyboard and preserve the entered text. Parse localized values and enforce precision in the caller. |
| `KokSelectionChip`, `KokSegmentedControl<T>` | Use chips for independent choices and segments for one active value among a handful of labeled choices. Keep selection in the caller. Segments stack when the labels and available width call for it. |
| `KokSwitch`, `KokCheckbox`, `KokRadio<T>` | Use a switch for an immediate preference, a checkbox for an independent selection, and a Flutter `RadioGroup<T>` around mutually exclusive radio options. Provide readable checkbox error copy through `errorText`. |
| `KokSurfaceCard`, `KokMetricCard`, `KokSectionHeader` | Use standard bordered, elevated, or tonal surfaces as needed. Metrics take a formatted value and optional unit, with the hero number reserved for the main metric. Use a section header for the title and an optional contextual action. |
| `KokSemanticIcon`, `KokRecordListItem`, `KokQuickActionCard` | Use `KokTone` and a registry icon for category or status cues. Supply record details and values as display strings. Omit an absent value or label it explicitly when its absence matters. Give quick actions a direct callback to the relevant workflow. |
| `KokOptionalFields` | Put low-frequency fields behind a localized disclosure. Collapsing preserves the fields and their entered values while the disclosure stays mounted. |
| `KokProgress.linear`, `KokProgress.circular` | Pass a fraction from 0 to 1 for measured progress or null for indeterminate progress. Use a specific localized label so a screen reader can identify the operation. |
| `KokDialog.show<T>`, `KokModalSheet.show<T>` | Use a dialog for decisions and a sheet for compact focused tasks. Close through the route context and return a typed result to the caller. The sheet scrolls and accounts for the keyboard. |
| `KokFeedback`, `KokStateView` | Use a snackbar for a message that may offer an action and a toast for a brief acknowledgment. Both use the scaffold messenger and replace queued feedback. Use an inline state view for empty, loading, error, and success content, with a recovery action when available. |

Flutter primitives provide keyboard behavior, focus, and accessibility semantics. The Kok wrappers apply semantic palette roles, localized status cues, padded hit targets of at least 48 dp, and directional layout. Buttons, selection, disclosure, and overlays use short motion for state changes. Indeterminate progress displays a static symbol when reduced motion is enabled. Choice changes use a selection haptic, and button callers can opt in for a meaningful activation.

The gallery has Buttons, Inputs, Selection, Cards and records, Feedback, Weight ruler, Radial Controls, Visual Selectors, and Foundations categories. It uses the existing appearance preference and language override. Gallery controls demonstrate draft editing, validation, record previews, overlay results, and feedback with an action. Switching categories starts a fresh set of sample interactions.

## Weight ruler

`KokWeightRuler` follows the [S1.4.1 interactive reference](../references/visual/S1.4.1/weight-ruler.html). Supply the current value in kilograms, the active display unit, and callbacks for changes. The range is configurable in kilograms and defaults to 20–300 kg. An optional previous measurement enables comparison. An optional save callback receives the current kilogram value after validating a pending edit. The caller owns persistence and can pass confirmation copy through `feedback`. The Weight ruler gallery uses 112.0 kg with a previous value of 112.4 kg and provides controls for external updates, both bounds, disabled behavior, and reset.

The numbered track always increases from left to right, including in Arabic. The header, comparison, and gallery layout follow the active language direction. The centered needle stays fixed while the native scroll view moves. Flutter paints visible ticks at 10 dp intervals in a 104 dp viewport, using 14, 24, and 36 dp tick heights. The 64 sp hero number uses the bundled numerical typeface. Tap targets use the 48 dp minimum.

Arrow keys and the step buttons adjust one 0.1-unit tick. Page Up and Page Down adjust one displayed unit, while Home and End select the available bounds. Touch, mouse, and wheel input snap to the nearest tick on release. Reduced motion disables momentum and animated snapping. Screen readers can use the adjustable slider or the labeled step buttons and field.

Changing display units preserves the canonical kilogram value. Each display grid uses the tenth-unit ticks inside the configured bounds. The field accepts Western, Arabic-Indic, and Persian digits and accepts a period, comma, or Arabic decimal separator. Submitting an invalid or out-of-range entry restores the last committed display value and shows a localized range message.

## Radial controls

Import `kok_radial_control.dart` from `lib/src/core/widgets/` for `KokCalorieDial` and `KokDurationDial`. Both use `KokRadialControl` for ring geometry, hit testing, pointer tracking, integer quantization, keyboard input, semantics, and external synchronization. The calorie value is nullable. Duration takes a non-null integer. Both expose `minimum`, `maximum`, `increment`, `enabled`, `haptics`, `onChangeStart`, `onChanged`, and `onChangeEnd`. Parents supply the current value and process callbacks. Programmatic updates supersede an active gesture without emitting interaction callbacks.

The [approved S1.4.2 HTML](../references/visual/S1.4.2/radial-controls.html) defines a 280 dp canvas, 104 dp radius, 14 dp track, 22 dp handle, and 270-degree clockwise sweep starting at 135 degrees. The calorie dial card follows the active appearance: an elevated light surface with a forest arc in light mode, and the forest surface with a pistachio arc in dark mode. The ring alone captures pointer gestures. Drag angles use `atan2` with successive differences unwrapped to the interval from minus pi to pi. Accumulated progress clamps to the sweep before quantization. Pointer cancellation restores the original value and ends the interaction with that restored value. An authoritative external update abandons transient state. Near-center movement resets angular tracking until stable coordinates resume.

Direct entry accepts exact whole numbers, including Arabic-Indic and Persian digits and grouped thousands. Empty drafts are allowed during editing. Enter or focus loss validates the minimum and the supported integer representation. Escape restores the committed display value. The visual maximum limits ring selection only. Exact values above it retain their value and show a full arc with an overflow message. Calorie quick adjustments preserve exact values, and unknown calories retain a separate nullable state with a restore action.

The Radial Controls gallery includes independent calorie and duration examples, quick adjustments, presets, direct entry, bounds, external overflow updates, disabled controls, and a reduced-motion preview. The gallery's appearance and language controls apply to both. Pointer updates are immediate and repaint the local control. Haptics occur only for user selection changes and are limited to one per 50 ms. Transitions use immediate state updates, including with reduced motion.

## Visual selectors

Import `kok_visual_selectors.dart` from `lib/src/core/widgets/` for `KokMealTypeSelector`, `KokActivityPicker`, and `KokSelectionCategory`. Each selector exposes the same controlled API.

| Argument | Usage |
| --- | --- |
| `categories` | Uses the selector's localized `defaults` when omitted. Supply a full replacement list or append to `defaults`. Give each item a unique, stable string ID. Use `KokSelectionCategory.localized` for translation keys and `KokSelectionCategory` for user-entered names. |
| `selectedId` | Pass the parent's current ID or `null`. A missing or null ID displays an unselected grid. |
| `onChanged` | Receives the new ID immediately when the user selects a different category. Update `selectedId` in the parent. Initialization and external updates emit no callbacks. |
| `onCreateCustomRequested` | Shows a separate Custom action when supplied. Open a form in the parent, validate the name, then append and select the new category together after confirmation. On dismissal keep the current categories and selection. |
| `enabled` | Defaults to `true`. Set to `false` to disable both category selection and creation while keeping the current selection visible. |
| `maxColumns`, `minTileWidth` | Default to three columns and an 86 dp minimum target column width. The grid reduces its column count as available width shrinks or text scale increases. Give the selector bounded width in horizontal layouts. |
| `horizontal` | Defaults to `false` for the wrapping grid. Set to `true` for one horizontally scrollable row of tiles; the meal and activity editors use it for their category rows. |

Both selectors use `KokSelectionTile` from `kok_selection_tile.dart`. To compose the tile directly, use a `RadioGroup<String>` for category tiles and `KokSelectionTile.action` for an independent action. Tiles use 104 dp minimum height, 18 dp corners, 10 dp grid gaps, 29 dp icons, and wrapping 13 sp labels. The primary surface and checkmark indicate selection. Focus has a visible outline. Tab enters or leaves the radio group, arrow keys move and select within it, and Space or Enter activates the focused control. The tile uses the inherited reading direction and respects reduced motion.

The Visual Selectors gallery starts with Lunch and Walking selected and offers reset, disable, external update, and long-label controls for each panel. Its `KokDialog` form checks trimmed names against both predefined translations and existing custom names, ignoring case. Custom names use gallery-owned IDs and display as entered when the language changes. Use the gallery's appearance and language controls to preview light and dark surfaces and English and Arabic layouts. [S1.4.3 visual reference](../references/visual/S1.4.3/selectors.html)

## Typography

Both modes use **Readex Pro** for Arabic and **Manrope** for English. `FontManager` defines display, page title, section heading, body, label, button, and caption styles, plus hero number and metric styles. Arabic UI styles use additional line height and no added tracking. Metrics use **Space Grotesk** with tabular figures and fall back to Readex Pro for Arabic-Indic digits. Use Easy Localization's locale for number formatting. Fonts and licenses are [bundled locally](../assets/fonts/README.md).

## Iconography and branding

Use the semantic `KokIconRole` registry and `KokIcon` to reference glyphs. It uses free Hugeicons Stroke Rounded at 1.5 stroke width and mirrors navigation arrows in RTL. `KokBrandLogo` resolves the original symbol or language-specific wordmark by locale and surface brightness. The gallery's Foundations category shows the type scale, numeric metrics, original marks on their intended surfaces, and English LTR and Arabic RTL specimens. See the [native launcher inventory](BRAND_ASSETS.md).
