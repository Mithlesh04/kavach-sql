# 0004. Drivers carry a copy of `sql`, for now

- **Status:** Accepted
- **Date:** 2026-12-18

## Context

Drivers share `sql` ([decision 0001](0001-shared-sql-and-drivers.md)). Kavach 1.0.1 can't install a driver that depends on it from outside the driver's own folder: it refuses a path such as `../sql` in a fetched package, and, through a bug, a git dependency too. So a program that names pg or sqlite by its URL doesn't build.

## Decision

Each driver holds a copy of `packages/sql` in its own `vendor/sql`, and depends on it by path, under a name of its own:

```toml
[dependencies]
sqlite_sql = { path = "vendor/sql" }     # pg has pg_sql
```

`packages/sql` stays the only place to edit. `scripts/copy-sql` makes the copies, and the repository check fails when sqlite's is old. The names differ so that a program can use two drivers: two packages of one name are an error.

When a Kavach release installs dependencies of dependencies, the copies go and drivers depend on this repository.

## Rejected

- **Wait for that release.** Nobody could install the drivers until then.
- **Move `sql`'s modules into each driver's `src/`.** They would become part of the driver's public names, and look like code to edit there.

## Consequences

- A fix in `packages/sql` reaches users when the copies are made again and the driver is released.
- A program using two drivers compiles `sql` twice.
