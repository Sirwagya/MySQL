# SQL learning roadmap

The practice files already cover CRUD, constraints, joins, subqueries, CTEs, window functions, views, and basic indexing. Use the PostgreSQL videos and comments dataset as the main practice project, then repeat the important exercises in MySQL.

1. **Join correctness and NULLs.** Rewrite the `NATURAL JOIN` examples with explicit join conditions. Find channels with zero videos using `NOT EXISTS`. Test whether `COUNT(*)` and `COUNT(v.video_id)` give the same result for those channels. Check for duplicate rows when joining videos and comments.
2. **Window functions and recursive CTEs.** Get the three newest comments per video with `ROW_NUMBER()`. Give the ordering a tie-breaker. Use a recursive CTE to return a comment thread with depth and a stable path.
3. **Query plans and indexes.** Compare `EXPLAIN (ANALYZE, BUFFERS)` before and after adding a composite index on `comments (video_id, created_at DESC, comment_id DESC)`. Record the scan type, sort step, and estimated versus actual row counts. Try reversing the index column order. Use MySQL's `EXPLAIN ANALYZE` on an equivalent query.
4. **Transactions and concurrency.** In two sessions, update the same practice row and observe blocking with `SELECT ... FOR UPDATE`. Try commit, rollback, and a savepoint. Compare what each session sees at Read Committed and Repeatable Read.
5. **Modeling and migrations.** Check whether the schema prevents comments from replying across videos. Add a constraint that enforces your intended rule and test valid and invalid inserts. Port the schema to MySQL and document differences in identity columns, timestamps, and upserts.

References: [PostgreSQL query plans](https://www.postgresql.org/docs/current/using-explain.html) and [MySQL InnoDB isolation levels](https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html).
