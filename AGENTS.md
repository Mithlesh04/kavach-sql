# Rules for Working on kavach-sql

These rules apply to everyone who changes this repository: people, AI assistants and AI agents. `CLAUDE.md` imports this file, so Claude Code sessions load it automatically.

If a rule here conflicts with a request, follow the request and say which rule it breaks.

## 1. Where things stand

- This repository holds Kavach packages for SQL: `sql`, what every driver shares, and `sqlite`. It is early: see the [to-do list](docs/todo.md).
- Test everything: `kavach test` at the root (a Kavach workspace runs every package).
- Check the repository: `sh scripts/check-repo.sh` (Windows: `powershell -File scripts/check-repo.ps1`).
- The Kavach language spec is the source of truth for the language. This repository's own are its [decision records](docs/decisions/README.md).

## 2. Where things go

| I am adding… | Put it in |
|---|---|
| What every driver needs, written once | `packages/sql/src/<topic>.kav` |
| One database's driver | `packages/<database>/src/<topic>.kav` |
| A test of a story across several calls | `src/<topic>.test.kav` beside the code |
| A check against the database itself, which runs only natively (C) | `packages/<database>/tests/native/` |
| A big or hard-to-undo choice | `docs/decisions/NNNN-short-title.md` + a row in its README |
| Plans and order of work | `docs/todo.md` |
| Something a package needs from Kavach | `docs/kavach-needs.md`, then tell the Kavach maintainers (section 7) |
| A repository script | `scripts/<verb>-<thing>.sh` **and** `.ps1` |

If nothing fits, stop and ask. Don't create a new top-level folder without a decision record.

**Search first.** If a file covers the topic, edit it. Never write the same thing in two places: write it once and link to it.

**Names:** lowercase `kebab-case` for files and folders, `snake_case` for Kavach module files. Numbers only where order matters (decisions).

**Connect it.** A new folder gets a `README.md` with a table of its contents. A new source file gets a row in its package's README; a new package a row in [packages/README.md](packages/README.md) and in the workspace `kavach.toml`.

## 3. What depends on what

- `sql` depends on Kavach and its standard library only, and is pure: no capabilities. It never names one database.
- A driver depends on `sql` and on Kavach. It uses its copy in `vendor/sql`: edit `packages/sql`, then run `scripts/copy-sql` ([decision 0004](docs/decisions/0004-drivers-carry-a-copy-of-sql.md)). What only one database needs stays in its driver.
- Every `pub` function declares the capabilities it uses; users grant them by name in `kavach.toml`.

## 4. Security rules

These packages are "secure by default". Keep it.

- **Never weaken a default** (values bound apart from the SQL, size and time limits, nothing secret in errors) without a decision record.
- **Never hand-write cryptography.** Use `std.crypto`.
- **Never put a value or a secret in an error.** Errors may hold the SQL's position, codes and schema names. Never the server's `detail` or `where` fields (they can echo values), never query parameters, never the password.
- **Refuse, don't repair.** A message that is malformed or too large is refused.
- **Every security rule has a test** that shows the attack being refused.

## 5. File length: 500 lines maximum

No file we write may be longer than 500 lines. Near 400, split it by responsibility. The check script enforces it.

## 6. Testing

- Prefer `example` clauses, `require`/`ensure` and `invariant` over `test` blocks: `kavach test` generates tests from them.
- Write a `test` block for a story across several calls, such as a recorded server exchange.
- Every bug fix comes with a test that fails before the fix.
- Never call work done with failing tests. If you could not run something, say so.

## 7. Working with Kavach

When a package needs something the language or standard library should give:

1. Check that it doesn't exist already: the Kavach spec, and `kavach query find`.
2. Add a row to [docs/kavach-needs.md](docs/kavach-needs.md): what, why, a minimal repro for bugs.
3. Tell the Kavach maintainers. Until it lands, use a workaround, and mark it in the code and in the to-do.
4. Never copy Kavach's own code here, and never build or edit inside a Kavach checkout another session works in.

## 8. Writing style

Plain, simple English with short sentences: many readers are not native speakers. Every rule gets a short code example. Say what is not decided yet.

## 9. Before you finish

1. `kavach test` at the root: everything passes.
2. `kavach fmt --check` on what you changed.
3. `sh scripts/check-repo.sh`: no long files, no broken links.
4. Indexes and READMEs list exactly what exists.
5. Report what you changed, what you checked, and what you could not check.

## 10. Commits

- Only when asked. Subject: at most 60 characters, imperative ("Add", "Fix"), no period. Optional body: why, at most 8 lines of 72 characters.
- One logical change per commit. Never commit secrets, `.env` files, `kavach_modules/` or `.kavach/`.
- `scripts/hooks/commit-msg` checks these rules. Install it once per clone: `sh scripts/install-hooks.sh` (Windows: `powershell -File scripts/install-hooks.ps1`). Never bypass it with `--no-verify`.
