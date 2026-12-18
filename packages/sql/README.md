# sql

What every SQL driver for Kavach shares, written once. Pure: no capabilities. A program rarely uses it directly; its driver does.

```kavach
use sql

const p = LiteralProblem(at: 21, length: 5, message: `relation "ordrs" does not exist`, hint: `did you mean "orders"?`)
print(sql.explain("select ordrs.id from ordrs", p))
// error: relation "ordrs" does not exist
//   select ordrs.id from ordrs
//                        ^^^^^
//   hint: did you mean "orders"?
```

| File | What |
|---|---|
| [src/lib.kav](src/lib.kav) | `explain` (a problem, Kavach's built-in `LiteralProblem`, under the SQL), `clean` (database text safe to log) |
| [src/fit.kav](src/fit.kav) | Does a result fit a record: columns against `json.schema<T>()`, including the text form a field asks (a `Uuid` field takes a `uuid` column, not `text`), the closest name for a typo |
| [src/migrations.kav](src/migrations.kav) | `Migration`, its checksum, and the plan of what to apply |
| [src/pool.kav](src/pool.kav) | A pool of connections, generic over the connection: the driver gives how to open, check, reset and close one |

The tests are listed under [Tests](#tests).

Problems are Kavach's built-in `LiteralProblem` (spec 10.15), so a driver's checker can be the checker of its `sql"…"` tag.

The pool holds only function values, so it needs no capability: the driver that made them pays for what they use, `Net` for pg, `Fs` for SQLite ([decision 0002](../../docs/decisions/0002-pool-in-sql-without-g1.md)). Transactions stay in each driver: their rules differ more than they agree.

## Tests

`kavach test` at the repository's root runs them, with the tests Kavach generates from each function's `example` clauses and contracts. Each test file sits beside its module and sees its private functions.

| File | Covers |
|---|---|
| [src/fit.test.kav](src/fit.test.kav) | Every column kind × every field type (plain, optional, lists, records, dicts) × NULL possible, not, or unknown; text forms (`uuid`, `date`, `date-time`, `duration`) against columns with and without them; missing, extra and differently cased columns; where each problem is marked; the closest name |
| [src/migrations.test.kav](src/migrations.test.kav) | Plans for every order of given and applied: none, some, all, gaps, a changed checksum, a duplicate or out-of-order version, one added below the newest applied, versions below 1, one the program doesn't know, all at once; the checksum |
| [src/pool.test.kav](src/pool.test.kav) | Items opened when first taken, reused, replaced when broken, discarded, failed opens, waiting with a time limit, pools of several slots, tasks sharing one |
