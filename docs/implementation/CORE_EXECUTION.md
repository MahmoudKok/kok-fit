# Core execution

Base: S3.1, `46797cf`. Branch: `codex/kok-fit-core`.

| Milestone | Implementation | Runtime verification |
| --- | --- | --- |
| S3.2 Weight repository | Implemented | Pending |
| S3.3 Weight logging | Implemented | Pending |
| S3.4 Meal tracking | Pending | Pending |
| S3.5 Activity tracking | Pending | Pending |
| S3.6 Today and Journal | Pending | Pending |

Use the approved S1.4.1, S1.4.2, S1.4.3 and S2.2 references and current app components. Review and commit each slice in order. Code generation, schema exports and source checks are allowed. Formatting, analysis, automated tests, build and app launch are excluded from this execution.

## S3.2

Persist UTC milliseconds with the original calendar date and offset. Calendar ranges include both endpoints. Order newest first by occurrence and then descending ID. Creation and update audit values are assigned at write time.

Reviewed CRUD, inclusive date ranges, tied timestamps, nullable notes, error mapping and GetIt registration against the unchanged v1 table. Source and Git whitespace checks only.


## S3.3

The existing ruler stores selected units as grams after confirmation. The ruler starts at a neutral position for a new entry and requires interaction before saving. Existing values retain their gram precision on note-only edits. Logging switches keep the mounted draft and complete by popping to the origin. Weight history supports editing and confirmed deletion. Reviewed route wiring, shared editor guards and localization parity.
