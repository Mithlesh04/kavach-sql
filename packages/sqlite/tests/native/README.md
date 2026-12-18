# Native checks

sqlite's checks against SQLite itself. C runs only in native code, and `kavach test` doesn't run it yet (ask S-2 in [kavach-needs](../../../../docs/kavach-needs.md)), so these are a program: it prints each group, and panics at the first check that fails.

| File | Checks |
|---|---|
| [src/main.kav](src/main.kav) | Runs the groups; a database in a file, read-only, `file:` refused, a closed `Db` |
| [src/basics.kav](src/basics.kav) | Each kind of value in and out, Unicode, a zero byte in text, 64-bit edges, blobs, rows into records, `check` |
| [src/errors.kav](src/errors.kav) | Wrong tables and columns marked with a hint, constraints by code, mistakes refused before preparing, a statement stopped at its timeout |
| [src/safety.kav](src/safety.kav) | An injection attempt stays a value, the connection's settings, text that isn't UTF-8, 8 tasks on one connection |
| [src/tx_checks.kav](src/tx_checks.kav) | Commit, rollback, a savepoint that undoes only its own work |
| [src/migrate_checks.kav](src/migrate_checks.kav) | Migrations once each, in order; a failed one keeps nothing; changed, missing or out-of-order ones refused; one outside a transaction |
| [src/cache_checks.kav](src/cache_checks.kav) | The statement cache: a small one in turn, a table changed under a kept statement, no lock kept after a failure |
| [src/matrix.kav](src/matrix.kav) | Each storage class and NULL × each field type, plain and optional; each kind of value bound and read back (empty text and blobs too); what each declared type's affinity stores; a BOOLEAN column; `check` of each declared type × each field type |
| [src/tx_matrix.kav](src/tx_matrix.kav) | A transaction's value; a failure at each of three depths, caught at each depth above; savepoints side by side; a deferred foreign key that fails at commit; each kind of constraint by code (UNIQUE, PRIMARY KEY, NOT NULL, CHECK, FOREIGN KEY, STRICT), with no value in the error |
| [src/check.kav](src/check.kav) | `expect` and `fails` |

## Running them

`sh scripts/test-sqlite.sh` (Linux, macOS) or `powershell -File scripts/test-sqlite.ps1 -LibDir <folder with sqlite3.lib>` (Windows) builds and runs them. By hand:

On Linux and macOS, with SQLite's development files installed (`libsqlite3-dev`). Without them, a link named `libsqlite3.so` to the system's `libsqlite3.so.0`, in a folder named by `LIBRARY_PATH`, does the same:

```
kavach build src/main.kav -o native-tests && ./native-tests
```

On Windows, build `sqlite3.lib` once from SQLite's [amalgamation](https://www.sqlite.org/download.html) (check its SHA3-256 against the download page), in a Visual Studio x64 command prompt, outside the repository:

```
cl /nologo /c /O2 /MT sqlite3.c
lib /nologo /OUT:sqlite3.lib sqlite3.obj
```

Then build in that folder, where the linker finds `sqlite3.lib`:

```
kavach build <repository>/packages/sqlite/tests/native/src/main.kav -o native-tests.exe
native-tests.exe
```

The checks write `kavach-sqlite-native.db` in the folder they run in. All pass with Kavach 2a4816e (on Windows) and 1044c5e (on Linux): on Windows with SQLite 3.54.1, and on Linux (Ubuntu in WSL) with the system's SQLite 3.45.1.
