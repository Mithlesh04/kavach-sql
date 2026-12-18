# 0003. No migration below the newest applied one

- **Status:** Accepted
- **Date:** 2026-12-09

## Context

Two branches each add a migration. One merges late, so a database can have versions 1 and 3 applied when migration 2 first appears. Running 2 then means running it after 3, against a database it wasn't written for. Flyway refuses this by default (`outOfOrder`); some other tools apply it.

## Decision

`migrations.plan` refuses a migration that isn't applied and has a version below the newest applied one. Nothing runs, and the refusal names it and says what to do:

```
migration 2 (m2) isn't applied, but 3 is: it was added below the newest applied version
  hint: give it a version above 3
```

A maintainer chose this on 2026-12-09.

## Rejected

- **Apply it after the newest.** Convenient when branches merge late, but the migration may assume a schema it no longer meets, and that shows only when it fails, or worse, when it doesn't.
- **Refuse, with a setting to allow it** (Flyway's `outOfOrder: true`). One more setting, and a way back to the risk above. It can be added later if someone needs it.

## Consequences

- A migration added late must be renumbered above the newest applied version before it can run.
- Every driver gets this, since `pg` and `sqlite` both plan through `sql.migrations`.
