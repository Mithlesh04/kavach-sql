# kavach-sql

SQL for [Kavach](https://github.com/mithlesh04/kavach): what every SQL driver shares, and the SQLite driver. The PostgreSQL driver, [pg](https://github.com/mithlesh04/kavach-postgres), lives in its own repository and uses `sql` too.

| Package | What it is | State |
|---|---|---|
| [sql](packages/sql/README.md) | What drivers share: problems shown under the SQL, checking a result against a record, migration plans | Written and tested |
| [sqlite](packages/sqlite/README.md) | SQLite, through its C library | Written; its checks against SQLite pass natively. `kavach test` can't run C yet ([docs/kavach-needs.md](docs/kavach-needs.md)) |

```toml
[dependencies]
sql = { git = "https://github.com/Mithlesh04/kavach-sql", tag = "v1.0.0", dir = "packages/sql" }
```

The rules for working here are in [AGENTS.md](AGENTS.md); why the repository is laid out this way is in [decision 0001](docs/decisions/0001-shared-sql-and-drivers.md).

| Folder | What |
|---|---|
| [packages/](packages/README.md) | The packages |
| [docs/](docs/README.md) | Decisions, the to-do list, what these packages need from Kavach |
| [scripts/](scripts/README.md) | Repository checks and git hooks |

## Licence and contributing

[MIT](LICENSE): anyone may use, copy, change, publish and sell this code, in open or closed programs, as long as the licence text stays with it.

Contributions are welcome: open an issue or a pull request. What you send is published under the same licence. [AGENTS.md](AGENTS.md) holds the rules and the checks to run first.
