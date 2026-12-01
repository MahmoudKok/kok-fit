# Goals, analytics, and quick logging

Branch `feat/goals-analytics-and-favorites`. Baseline `f720056` snapshots the goal persistence and estimation foundation from the original checkout at `fe14385`. The original checkout retains its pending edits.

| Milestone | Acceptance criteria and source review | Commit | Runtime |
| --- | --- | --- | --- |
| S4.3.2 Goals | Independent targets, weight ruler and optional date, illustrated journey, eligibility and energy estimates, revision history, live Today and Profile, save guard and retry | See Git subject `feat(goals): implement my journey and live goal integration` | Pending |
| S5.1 Analytics | Inclusive calendar periods, nutrition coverage and effective goals, activity, currency-grouped expenses | Pending | Pending |
| S5.2 Weight | Daily latest weights, moving averages and contributing counts, extrema, change and goal metrics | Pending | Pending |
| S5.3 Progress | Shared period navigation, four analytics sections, chart inspection and localized summaries | Pending | Pending |
| S6.1 Templates | Additive schema, management and favorites, editable new meal drafts | Pending | Pending |
| S6.2 Journal | Composable localized search, date and category filters, editable repeat drafts | Pending | Pending |

## S4.3.2

Used the supplied `kok-fit-goals.html` for the goal selector, journey and disclosure panels. Today keeps its approved ordering and retains coverage labels alongside recorded calorie balance. Goal revisions remain immutable, with baseline capture owned by the existing persistence transaction. Eligibility confirmation is scoped to the screen. Profile and Today share a reactive goal subscription. Reviewed save/back handling, locale keys, route registration and repository integration at source level.

Formatting, analysis, test execution, builds and launch are outside this run. Verify layout and behavior in English and Arabic, both themes, small and large widths, large text, reduced motion, and keyboard and touch input in a separate validation session.
