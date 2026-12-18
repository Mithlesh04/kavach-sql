# Packages

| Package | What it does | Capabilities |
|---|---|---|
| [sql](sql/README.md) | What every SQL driver shares: problems shown under the SQL, checking a result against a record, migration plans | none |
| [sqlite](sqlite/README.md) | SQLite through its C library, run natively | `Fs`, and `unsafe` for the C calls |

A driver depends on `sql`; `sql` depends on nothing but Kavach. What only one database needs stays in its driver.
