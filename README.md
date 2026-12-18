# SQL Practice: MySQL and PostgreSQL

Two SQL learning tracks in one repository. Each track uses its own database engine and practice data.

## MySQL

Use MySQL 8 or later. Start with [schema and sample data](mysql/01_setup_sample_database.sql), then work through the exercises:

- [CTEs, subqueries and window functions](mysql/02_cte_subqueries_window_functions.sql)
- [Decision-table dataset and aggregations](mysql/03_ml_decision_table_dataset.sql)
- [Updates with joins](mysql/04_update_with_join.sql)
- [Sandbox queries](mysql/05_sandbox_session.sql)

The subquery and update exercises also refer to a separate `subquery_practice` database with a similar employees and departments schema. The decision-table exercise creates its own database. Run these on a local practice instance.

## PostgreSQL

Create a dedicated database and load the channels, videos and threaded-comments schema with synthetic data:

```sh
createdb sql_learning
psql -X -v ON_ERROR_STOP=1 -d sql_learning -f postgresql/01_schema.sql
psql -X -v ON_ERROR_STOP=1 -d sql_learning -f postgresql/02_seed.sql
```

Start with [joins, views, indexes and query plans](postgresql/03_queries_views_indexes.sql). Run the two `EXPLAIN ANALYZE` examples before and after creating the indexes to compare plans. The [student CRUD exercise](postgresql/04_student_crud.sql) uses a temporary table and rolls back its changes.

## Roadmap

See the [next exercises](ROADMAP.md) for an ordered path from join correctness to query plans and concurrency.
