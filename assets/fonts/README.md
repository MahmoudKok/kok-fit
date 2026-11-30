# Application fonts

The variable TTFs and their original SIL Open Font License 1.1 files come from [Google Fonts at commit 5026800714d07231937d92eb4cceabf06e05d74e](https://github.com/google/fonts/tree/5026800714d07231937d92eb4cceabf06e05d74e/ofl).

| Family | Source directory | Role |
| --- | --- | --- |
| Readex Pro | `ofl/readexpro` | Arabic UI and fallback for Arabic-Indic numerals |
| Manrope | `ofl/manrope` | English UI |
| Space Grotesk | `ofl/spacegrotesk` | Hero numbers and metrics using Latin digits |

Both Readex Pro and Space Grotesk cover Latin digits. Readex Pro covers Arabic letters and Arabic-Indic digits, which Space Grotesk does not cover. The app keeps the locale's numeric formatting and lets Readex Pro render the missing script. The fonts are bundled locally. Urbanist remains in the original English wordmark artwork.
