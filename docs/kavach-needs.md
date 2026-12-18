# What These Packages Need from Kavach

The names (S-1, T1, …) are those on the Kavach to-do list.

| # | What | Needed for | State |
|---|---|---|---|
| S-1 | A package bundles C sources (`sqlite3.c`) that `kavach build` compiles | SQLite on every system, Windows included, which has no `sqlite3.lib` | For a maintainer to design. Until then a program links the system's SQLite, and on Windows a `sqlite3.lib` built by hand works ([tests/native](../packages/sqlite/tests/native/README.md)) |
| S-2 | C calls under `kavach test` (the interpreter loading the compiled C, or `test --native`) | SQLite's own tests and examples. Since Kavach 06e8485, generated tests skip functions that reach C or raw memory ("not generated", spec 11.2), so `sqlite` has 0 ✗; what they skip is checked by the native program. Natively they would get past the faked `Fs` (C writes real files), so a function that reaches C needs skipping, or a fake of its own | For a maintainer to design; the checks run as a native program meanwhile |
| J2 | `Bytes` in JSON, as base64 text | A blob column into a `Bytes` field | Landed: Kavach 9535a26 (spec 2.12); `sql.fit` gives a `Bytes` field only binary columns |
| S-3 | `Bytes` passed to C as `const uint8_t*`; `p.bytes(n)` copying from a `Ptr<UInt8>` | Blobs in and out (`sqlite3_bind_blob`, `sqlite3_column_blob`) | Landed: Kavach a8bd773 (spec 10.7, 6.4) |
| S-4 | `Ptr.from_int(n)` | `SQLITE_TRANSIENT`, a destructor of -1 | Landed: Kavach a8bd773, inside `unsafe` |
| S-5 | `Ptr<Ptr<T>>` from `alloc(1)` as an out-parameter | `sqlite3_open_v2`, `sqlite3_prepare_v2` | Works today (checked natively) |
| S-6 | The native compiler handles maps, generic types and functions as values | Any package that calls C, since C runs only natively | Landed: Kavach a809ee8 (N1); sqlite's native checks pass on 2a4816e |
| DL | Natively, a `Drop` value made in a loop body drops after the next pass's first call, not at the end of its own pass (spec 6.1); the interpreter is right | Finalizing the last statement reset SQLite's error before it was read | Landed: Kavach e0b4559. `clib.prepare` reads the error at once anyway |
| DF | Natively, a `Drop` value a failing call gave (`f() catch …`) kept a reference to the end of the function, so a copy kept in a `Shared` map dropped wrongly: a cached statement was finalized early | Statements kept by the cache | Landed: Kavach e0b4559 (same cause as DL). Kept statements aren't `Drop` values anyway: the cache and the connection finalize them, as C programs do |
| T1 | Tagged literals, `sql"…"` checked when compiled | Queries checked before the program runs | Landed: Kavach 1df8cc9; `sqlite.sql` and `sqlite.script` use it |
