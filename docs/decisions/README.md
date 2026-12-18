# Decision Records

One file per important decision: what was decided, why, and what was rejected.

## Index

| # | Decision | Status |
|---|---|---|
| [0001](0001-shared-sql-and-drivers.md) | One repository for what SQL drivers share and for SQLite | Accepted |
| [0002](0002-pool-in-sql-without-g1.md) | The pool moves to `sql`; transactions stay in each driver | Accepted |
| [0003](0003-no-migration-below-the-newest.md) | No migration below the newest applied one | Accepted |
| [0004](0004-drivers-carry-a-copy-of-sql.md) | Drivers carry a copy of `sql`, until Kavach installs dependencies of dependencies | Accepted |

## Template

```markdown
# NNNN. Title

- **Status:** Proposed | Accepted | Replaced by NNNN
- **Date:** YYYY-MM-DD

## Context
What problem, and what constraints.

## Decision
What we chose, with a short example.

## Rejected
What else we looked at, and why not.

## Consequences
What follows, good and bad.
```
