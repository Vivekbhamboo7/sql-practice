# SQL Practice

[![verify-queries](https://github.com/Vivekbhamboo7/sql-practice/actions/workflows/verify-queries.yml/badge.svg)](https://github.com/Vivekbhamboo7/sql-practice/actions/workflows/verify-queries.yml)

A personal SQL practice repository I started in **December 2026** to sharpen
the SQL I use as a data engineer (joins, aggregations, CTEs, window functions)
and to prepare for data-role interviews. All queries and sample data here are
my own practice material — no employer code or data.

Everything runs on **SQLite** with zero setup: the sample database is built
from `schema.sql` + `seed.sql`, and a small Python runner verifies that every
query executes and returns rows.

## What's inside

```
schema.sql          E-commerce schema: customers, products, employees, orders, order_items
seed.sql            Fictional but realistic seed data (12 customers, 22 orders, ...)
queries/
  01_basic_filtering.sql            WHERE, AND/OR, IN, BETWEEN, LIKE, ORDER BY, LIMIT
  02_joins.sql                      INNER/LEFT/self joins, anti-join pattern
  03_aggregation.sql                COUNT/SUM/AVG, GROUP BY, HAVING, monthly revenue
  04_subqueries.sql                 scalar, IN, EXISTS, correlated, nth-highest salary
  05_ctes.sql                       WITH, top-N customers, revenue share %
  06_window_functions.sql           ROW_NUMBER, RANK, DENSE_RANK, LAG/LEAD, running totals
  07_dates_case_dedup_interview.sql date functions, CASE bands, deduplication, latest-per-group
  08_order_dates.sql                Calendar months, elapsed days, rolling dates, weekdays, cumulative orders
  09_string_functions.sql           Concatenation, UPPER/LOWER, SUBSTR/INSTR, LENGTH, REPLACE
  10_case_conditionals.sql          CASE buckets, conditional aggregation, stock bands, role labels
run_queries.py      Stdlib-only runner: builds the DB and verifies all 53 queries
```

Each query has the question as a comment, the SQL, and a one-line explanation
of the technique it demonstrates.

## Query index

| File | Topics | Difficulty |
|---|---|---|
| `queries/01_basic_filtering.sql` | `WHERE`, `AND`/`OR`, `IN`, `BETWEEN`, `LIKE`, `ORDER BY`, `LIMIT` | Easy |
| `queries/02_joins.sql` | `INNER`/`LEFT`/self joins, anti-join pattern | Medium |
| `queries/03_aggregation.sql` | `COUNT`/`SUM`/`AVG`, `GROUP BY`, `HAVING`, monthly revenue | Easy |
| `queries/04_subqueries.sql` | Scalar, `IN`, `EXISTS`, correlated, nth-highest salary | Medium |
| `queries/05_ctes.sql` | `WITH`, top-N customers, revenue share % | Medium |
| `queries/06_window_functions.sql` | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`/`LEAD`, running totals | Hard |
| `queries/07_dates_case_dedup_interview.sql` | Date functions, `CASE` bands, deduplication, latest-per-group | Hard |
| `queries/08_order_dates.sql` | Calendar months, elapsed days, rolling dates, weekdays, cumulative orders | Medium |

## How to run

```bash
python3 run_queries.py            # verify all queries
python3 run_queries.py --show Q24 # verify + print rows for one query
```

Or explore interactively with the SQLite CLI:

```bash
sqlite3 practice.db < schema.sql
sqlite3 practice.db < seed.sql
sqlite3 practice.db
```

## Topics covered

- Filtering and sorting (`WHERE`, `IN`, `BETWEEN`, `LIKE`, `DISTINCT`)
- Joins, including LEFT JOIN anti-joins and self-joins (employee → manager)
- Aggregation with `GROUP BY` / `HAVING`
- Subqueries: scalar, `IN`, `EXISTS`, correlated, second-highest salary
- CTEs for multi-step logic (top customers, revenue share)
- Window functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`/`LEAD`,
  running totals, top-1-per-group
- Date handling with `strftime`/`julianday`, `CASE` bucketing, deduplication

## Roadmap

- [ ] Add `UNION` / set-operation exercises
- [ ] Add string-function and NULL-handling (`COALESCE`) exercises
- [ ] Port the trickiest queries to Snowflake dialect notes
- [ ] Add a second dataset (HR/attendance) for more window-function practice

## Licence

MIT — see [LICENSE](LICENSE).
