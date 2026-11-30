# Branding assets

All artwork here was copied from the supplied Kok Fit brand assets v1.0 ZIP without altering its file contents.

All paths below are under `assets/brand/`.

| Directory | Contents |
| --- | --- |
| `svg/` | Seven original marks and icon variants, including square and rounded app icon masters |
| Root | English and Arabic horizontal wordmarks and 512 px color symbols for light and dark contexts. Bundled as runtime assets. |
| `png/` | Remaining symbol exports and the 1024 px general icon export |
| `launcher/android/` | Legacy 48, 72, 96, 144, and 192 px density PNGs; original adaptive foreground, background, and monochrome SVGs; 432 px foreground PNG |
| `launcher/ios/` | Thirteen opaque RGB PNGs covering the pixel sizes in the existing AppIcon asset catalog, including the 1024 px store icon |

Android uses byte-identical supplied legacy density PNGs through `@mipmap/ic_launcher`. API 26+ uses foreground and background layers; API 33+ also declares the supplied monochrome layer. The supplied SVG geometry, centered scale, and fill colors map directly to Android VectorDrawable paths. iOS `AppIcon.appiconset/Contents.json` keeps its existing slot names; all slots now contain the supplied opaque PNG at the specified pixel size.

`KokBrandLogo` selects one of the original English or Arabic wordmarks, or the original symbol, for light and dark surfaces. The runtime PNGs are registered in Flutter. Store, social, print, and web material stays under [visual references](../references/visual/README.md). Android mask and iOS Home Screen appearance still need device verification when running the app is authorized.
