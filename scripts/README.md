# Scripts

Repository helpers. Each has a `.sh` and a `.ps1` twin, kept in step, so every script works on Linux, macOS and Windows.

| Script | What it does |
|---|---|
| `check-repo.sh` / `check-repo.ps1` | Fails on any file over 500 lines and on broken relative links in Markdown, and when sqlite's copy of `sql` is old |
| `copy-sql.sh` / `copy-sql.ps1` | Copies `packages/sql` into `packages/sqlite/vendor/sql`, and into other folders given, such as pg's ([decision 0004](../docs/decisions/0004-drivers-carry-a-copy-of-sql.md)) |
| `test-sqlite.sh` / `test-sqlite.ps1` | Builds and runs sqlite's [native checks](../packages/sqlite/tests/native/README.md): Linux and macOS with the system's SQLite; Windows with a folder holding `sqlite3.lib` (`-LibDir`) |
| `install-hooks.sh` / `install-hooks.ps1` | Points git at `scripts/hooks/`, once per clone |
| `hooks/commit-msg` | Checks each commit message against [AGENTS.md section 10](../AGENTS.md#10-commits): a short subject, a short body (sh; Git for Windows runs it too) |
