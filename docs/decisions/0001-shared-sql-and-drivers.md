# 0001. One repository for what SQL drivers share and for SQLite

- **Status:** Accepted
- **Date:** 2026-11-13

## Context

A maintainer decided (2026-11-12) that code written in Kavach lives in package repositories of its own, apart from the language. The same decision put a shared `sql` package and SQLite after pg.

pg already held parts that any SQL driver needs:
- a pool;
- transactions;
- checking a result against a record;
- migration plans;
- showing a problem under the SQL.

## Decision

- This repository, `kavach-sql`, is a Kavach workspace with two packages: `packages/sql` (shared and pure) and `packages/sqlite` (the SQLite driver).
- `sql` holds what every driver needs, and never names one database. A driver describes its columns in plain terms (`sql.fit.Column`).
- The pool and transactions stay in each driver until a Kavach function type can take its capabilities as a parameter. pg's need `Net`, SQLite's `Fs` (G1 in [kavach-needs.md](../kavach-needs.md)).
- pg moves to `sql` once the SQLite driver can run. Until then pg keeps its own copies. That way pg can still be installed alone, and nothing changes for its users.

```toml
[dependencies]
sql = { git = "https://github.com/Mithlesh04/kavach-sql", dir = "packages/sql" }
```

## Rejected

- **`sql` inside pg:** SQLite would then need PostgreSQL's driver.
- **`sql` in Kavach's standard library:** it is plain Kavach code, and a maintainer wants such code in packages.
- **One repository per driver, plus one for `sql`:** while `sql` settles, a change to it and the drivers that use it would span several repositories at once. A driver can move out later.

## Consequences

For a while pg and `sql` hold the same code. The copies are listed in [todo.md](../todo.md), and go when pg switches.
