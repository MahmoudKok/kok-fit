# Implementation roadmap

| Stage | Scope |
| --- | --- |
| S0.0 | Flutter project and local Git initialization for Android and iOS |
| S0.1 | App shell, localization foundation, directory structure, and engineering docs |
| S0.2 | Catalogue and inspect reference repositories, stage supplied identity and launcher assets, and record typography differences |
| S1.1 | Import the approved V1 scope, implement the theme foundation and development preview, and record approved typography |
| S1.2 | Integrate approved font files after checking licenses, weights, glyph coverage, and mixed-script rendering |
| S1.4 | Implement the approved reusable controls and preview them in the development gallery |
| S2.1 | Ship the app shell with four stateful tabs, a central Add entry point, and debug gallery access |
| S2.2 | Implement the approved Today dashboard, Journal quick actions, floating Add panel, and preview routes for meal, activity, and weight logging |
| S3.1 | Establish local persistence and export the initial weight schema |
| S3.2–S3.6 | Deliver the weight repository, all three logging flows, and live Today and Journal. See the [core execution checklist](implementation/CORE_EXECUTION.md). |
| S4.3.2–S6.2 | My Journey, analytics, Progress, meal templates, and Journal search and repeat. See the [execution tracker](implementation/GOALS_ANALYTICS_EXECUTION.md). |
| Before release | Verify offline behavior, historical data integrity, Arabic and English, accessibility, and the supported device layouts |

Bring in stack packages when their first real use lands. Analytics and local reminders are in V1. The current execution ends with S6.2.
