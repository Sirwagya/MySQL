# SQL Practice

Practice scripts for MySQL and PostgreSQL covering joins, subqueries, CTEs, window functions, views, indexes, and basic CRUD.

## MySQL

Use MySQL 8 or later. From the repository root, load the [sample schema and data](mysql/01_setup_sample_database.sql):

```sh
mysql -u YOUR_USER -p < mysql/01_setup_sample_database.sql
```

- [CTEs, subqueries, and window functions](mysql/02_cte_subqueries_window_functions.sql)
- [Decision-table dataset and aggregation](mysql/03_ml_decision_table_dataset.sql)
- [Updates with joins](mysql/04_update_with_join.sql)
- [Sandbox queries](mysql/05_sandbox_session.sql)

Some exercises reference a separate `subquery_practice` database with `employees` and `departments` tables. The decision-table script creates its own database.

## PostgreSQL

Create a practice database, then load the [schema](postgresql/01_schema.sql) and [sample data](postgresql/02_seed.sql) for channels, videos, and threaded comments:

```sh
createdb sql_learning
psql -X -v ON_ERROR_STOP=1 -d sql_learning -f postgresql/01_schema.sql
psql -X -v ON_ERROR_STOP=1 -d sql_learning -f postgresql/02_seed.sql
```

- [Joins, views, indexes, and query plans](postgresql/03_queries_views_indexes.sql)
- [Student CRUD exercise](postgresql/04_student_crud.sql)
