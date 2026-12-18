# sqlite

SQLite for Kavach, through SQLite's C library. It runs natively (`kavach build`, `kavach run --native`), as all C does in Kavach (spec 10.7). The API has the same shape as pg's.

```kavach
use sqlite
use sqlite.{sql, script}
use std.json

type Note {
    id: Int
    body: String
    done: Bool
}

const db = try sqlite.open("notes.db")
try db.script(script"create table if not exists notes (id integer primary key, body text not null, done boolean not null default false)")
const id = try db.insert(sql"insert into notes (body) values (?1)", [json.of("hello")])
const notes = try db.query<Note>(sql"select id, body, done from notes where id >= ?1", [json.of(1)])
const changed = try db.exec(sql"update notes set done = true where id = ?1", [json.of(id)])
const problems = try db.check<Note>(sql"select id, body, done from notes")   // the result against the record, unrun
try db.transaction(d => {
    const _ = try d.exec(sql"delete from notes where done")
})
```

| Call | Gives |
|---|---|
| `sqlite.open(path, Options(...))` | A `Db`. `":memory:"` for a database in memory. `Options`: `readonly`, `create` (default true), `busy_timeout` (default 5 s), `statements` (how many prepared statements to keep, default 64), `timeout` (the longest one statement may run, default 30 s; 0 for none) |
| `db.query<T>(sql, params)` | The rows as `T`s, from the columns of the same names; other columns are skipped |
| `db.rows(sql, params)` | The rows as JSON objects |
| `db.exec(sql, params)` | How many rows it changed |
| `db.insert(sql, params)` | The row id of the row it inserted |
| `db.script(script)` | Runs several statements, without values |
| `db.check<T>(sql)` | How the result doesn't fit `T`, found by preparing the query only |
| `db.transaction(work)` | `work` committed, or rolled back when it fails; nested, a savepoint |
| `db.migrate([Migration(...)])` | Applies the migrations the file doesn't have yet, in order, each once, and gives how many. Planned by `sql.migrations`: a changed or missing migration is refused. Each step holds the write lock (`BEGIN IMMEDIATE`), so two programs apply each once |
| `db.close()` | Stops all use; the file closes when the last copy of `db` ends |
| `sqlite.explain_error(e, sql)` | The error shown under the SQL, with a hint |

Values are `Json`: null, booleans (stored as 1 and 0), whole numbers, floats and text, and blobs with `sqlite.blob(data)`. SQLite's parameters have no types, so text always binds as text, even when it looks like base64. A column declared `BOOLEAN` reads back as `true`/`false`, and a blob as base64 text, the form Kavach gives `Bytes` in JSON (as pg gives `bytea`), so it fills a `Bytes` field, or a `String` field with the base64. `check` refuses a text column for a `Bytes` field.

## Speed

Each connection keeps its last 64 prepared statements (`Options.statements`), so a query run again skips the checks and SQLite's parsing. Native, on Windows, an in-memory database, 20,000 rows. Runs on one machine vary by a third or more, so these are typical, not best:

| Measure | Kept statements | `statements: 0` |
|---|---|---|
| Inserts in one transaction | about 190,000/s | about 8,000/s |
| Point lookups by id, into records | about 90,000/s | about 8,000/s |
| Rows into records, one query | about 250,000/s | about 250,000/s |

## Errors point at the SQL

A wrong table or column is marked where it is, with the closest name the schema has:

```
error: no such table: ownrs (error, 1)
  select id from ownrs
                 ^^^^^
  hint: did you mean "owners"? The tables are: notes, owners, pets
```

`SqliteError.Failed` carries SQLite's extended code (`2067` is a UNIQUE constraint, `787` a foreign key), `kind` (`constraint`, `busy`, `readonly`, …), the message, the position and the hint. `Invalid` lists what was found wrong before preparing. A value is never in an error.

## Safe by default

| Risk | What sqlite does |
|---|---|
| SQL injection | Queries are `sql"…"` literals, checked when compiled; values are always bound (`sqlite3_bind_*`), never put into the SQL |
| Two statements in one string | Refused before preparing, and again from where SQLite stopped reading: SQLite would silently run only the first |
| A malicious database file | `trusted_schema` is off, so its views and triggers can't call functions with side effects |
| Lost links between rows | `foreign_keys` is on for every connection |
| URI parameters in a path | `file:` paths are refused; options go in `Options` |
| A zero byte in text | Text goes to C with its length, so it can't cut a value or the SQL short |
| Text that isn't UTF-8 | Refused with a hint (`cast(… as blob)`), never a panic |
| Wrong names, wrong types | `check` prepares the query and compares its columns (names, declared types) with the record |
| Two columns with one name | Refused: a row would keep only the last |
| A runaway query | Stopped after `Options.timeout` (SQLite's progress handler checks a deadline), failing with `interrupt`; the connection goes on |
| Busy files | A connection waits `busy_timeout`; a transaction starts with `BEGIN IMMEDIATE`, so two writers wait at the start instead of failing halfway |
| Leaked handles | A statement is reset after each use and finalized when it leaves the cache; closing a connection finalizes every statement left. A statement that failed half-way holds no lock on the file |
| Tasks sharing a connection | Each call holds the connection's lock from preparing to its last row, so its error message is its own |

## Building

Kavach links the system's SQLite: `-lsqlite3` on Linux and macOS (install `libsqlite3-dev` or your system's package), `sqlite3.lib` on Windows, which has none. Until Kavach can build C sources a package bundles (ask S-1 in [kavach-needs](../../docs/kavach-needs.md)), build `sqlite3.lib` from SQLite's amalgamation; [tests/native](tests/native/README.md) shows how. The package uses `unsafe` for the C calls, all in `src/clib.kav`, so a project allows it:

```toml
[dependencies]
sqlite = { git = "https://github.com/Mithlesh04/kavach-sql", tag = "v1.0.0", dir = "packages/sqlite", can = ["Fs"], unsafe = true }
```

## Files

| File | What |
|---|---|
| [src/lib.kav](src/lib.kav) | The types, `open`, `blob`, the SQL checks, `explain` and `explain_error` |
| [src/run.kav](src/run.kav) | Running SQL: `exec`, `insert`, `query`, `rows`, `script`, `check`, `close` |
| [src/tx.kav](src/tx.kav) | Transactions and savepoints |
| [src/values.kav](src/values.kav) | Values between `Json` and SQLite, and columns as `sql.fit` compares them |
| [src/hints.kav](src/hints.kav) | Advice for errors about names, read from the schema |
| [src/statements.kav](src/statements.kav) | The statements a connection keeps prepared, by their SQL |
| [src/migrations.kav](src/migrations.kav) | `Migration`, and `db.migrate`, which runs the plan `sql.migrations` makes |
| [src/clib.kav](src/clib.kav) | SQLite's C functions, each in a small safe function: the package's only `unsafe` code |
| `vendor/sql/` | A copy of [sql](../sql/README.md), made by `scripts/copy-sql`: never edited here |
| [src/lex.kav](src/lex.kav) | SQL as SQLite reads it, cut into tokens |
| [src/syntax.kav](src/syntax.kav) | The checks: unclosed text and names, brackets, one statement (trigger bodies allowed), parameter numbers |

The tests are listed under [Tests](#tests).

## Tests

`kavach test` at the repository's root runs the tests that need no C, beside their modules, with the tests Kavach generates from `example` clauses and contracts. The checks against SQLite itself run as a native program (see [Not yet](#not-yet)).

| File | Covers |
|---|---|
| [src/lex.test.kav](src/lex.test.kav) | Every kind of token: text with `''`, blobs `X'…'`, names in `""`, `[ ]` and backticks, both kinds of comment, numbers, parameters, keywords, operators; what never ends; tokens that rebuild the SQL exactly |
| [src/syntax.test.kav](src/syntax.test.kav) | Valid SQLite that must pass, mistakes caught at their place with their message and hint, `?` mixed with numbers, scripts, how many values a query takes |
| [src/values.test.kav](src/values.test.kav) | The kind of value each declared type gives (SQLite's affinity rules), which types read as booleans, what binds and why the rest doesn't, blob parameters |
| [src/hints.test.kav](src/hints.test.kav) | The name each error message is about, where it is in the SQL, the advice and its list of names |
| [src/lib.test.kav](src/lib.test.kav) | Result codes named, the length of the mark under an error, mistakes and errors shown under the SQL |
| [tests/native/](tests/native/README.md) | Checks against SQLite itself, run natively |

## Not yet

- `kavach test` doesn't run C (ask S-2): generated tests skip the functions that call it, so the checks against SQLite run as a native program: [tests/native](tests/native/README.md).
- Whether a column can be NULL, in `check`: SQLite tells only when built with column metadata.
