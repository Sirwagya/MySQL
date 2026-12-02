# MySQL Practice Workspace

A collection of hands-on MySQL practice scripts — sample schema setup, CTEs, subqueries, window functions, multi-table updates, and an ML-style decision-table dataset.

## About

This workspace documents a SQL learning journey in numbered, runnable scripts. Run `01_setup_sample_database.sql` first to build the sample `sql_practice` schema (departments, employees, customers, orders), then work through the practice files in order. Every script is idempotent where it can be and annotated with what each query demonstrates.

## Topics

`mysql` · `sql` · `cte` · `subqueries` · `window-functions` · `sql-practice` · `joins` · `database` · `decision-tree`

## Repository Layout

| File | Purpose |
| --- | --- |
| `01_setup_sample_database.sql` | Creates the `sql_practice` database and sample schema (`departments`, `employees`, `customers`, `orders`) with idempotent seed data. Run this first. |
| `02_cte_subqueries_window_functions.sql` | Drills on CTEs (`WITH`), scalar and correlated subqueries, and window functions (`OVER`, `PARTITION BY`, `ROW_NUMBER`), including "top-N per group" patterns. |
| `03_ml_decision_table_dataset.sql` | A 14-row "hostel food decision" table used as a decision-tree/ID3 training dataset, with frequency-analysis queries for entropy and information gain. |
| `04_update_with_join.sql` | Bulk salary update through a join with a lookup table, plus scalar-subquery verification. |
| `05_sandbox_session.sql` | Scratch file for quick one-off checks during practice sessions. |

## Getting Started

1. Requires MySQL 8+ (CTEs and window functions need 8.0).
2. Load the sample schema:

   ```bash
   mysql -u <user> -p < 01_setup_sample_database.sql
   ```

3. Work through the scripts in numbered order; each file's header comment explains what it demonstrates.

## Notes

- `02` and `04` reference a `subquery_practice` database in addition to `sql_practice`; both expect a similar `employees`/`departments` schema.
- `03` uses its own `semB1` database and builds its table from scratch.
- The `UPDATE ... NATURAL JOIN` in `04` documents a MySQL quirk: multi-table UPDATE syntax needs an explicit `ON` join condition, not `NATURAL JOIN`.
