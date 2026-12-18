# 0002. The pool moves to `sql`; transactions stay in each driver

- **Status:** Accepted
- **Date:** 2026-11-13

## Context

[Decision 0001](0001-shared-sql-and-drivers.md) kept the pool and transactions in each driver until a Kavach function type could take its capabilities as a parameter (G1). pg's pool opens connections with `Net`, SQLite's with `Fs`. A shared pool seemed to need `uses U`.

When Kavach began G1 (2026-11-13), it asked what forces the `uses`. Under Kavach's decision 0085, the code that makes a function value pays for what it uses. Calling the value needs nothing, and a function type without `uses` sets no limit.

The pool holds only function values: open, check, reset, close. With every `uses Net` taken out, pg type-checks, and a pooled probe runs correctly on PostgreSQL 18, interpreted and native.

## Decision

- The generic pool lives in `sql` (`packages/sql/src/pool.kav`), with no capabilities. pg uses it, and its own copy is gone.
- This replaces 0001's point about the pool. G1 isn't needed for the pool.
- Transactions stay in each driver, though nothing stops sharing them. Their rules differ more than they agree:
  - pg notices a statement that failed even though the work caught it (the status `E`), and a COMMIT the server answered with ROLLBACK.
  - SQLite takes the write lock at once (`BEGIN IMMEDIATE`) and counts its savepoints.
  - Shared, they would be about ten common lines behind as many hooks.

## Rejected

- **Transactions in `sql` too:** a helper with a hook for each driver rule is harder to read than each driver's short function.
- **Waiting for G1:** it adds nothing a pool of function values needs. It would matter only for a driver interface whose methods differ in what they use, and `sql` has none.

## Consequences

- A driver hands the pool its own functions; the pool never names a capability.
- `sql`'s pool has stories of its own (`pool.test.kav`), with numbered items instead of connections.
