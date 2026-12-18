# Learning roadmap after DBMS

Use the PostgreSQL channels, videos and comments tables as the database for a **Video Comments API**. FastAPI is the suggested backend because it lets you continue your existing Python practice.

## Build and run a backend

1. **HTTP and REST.** Learn request methods, path and query parameters, validation, and status codes. Build `GET /videos/{id}/comments` with a stable sort and bounded pagination. Return an empty list for a video with zero comments and a 404 for a missing video.
2. **Database access and migrations.** Use parameterized queries, manage connection lifetimes, and define transaction boundaries for writes. Add `POST /videos/{id}/comments` and a migration that keeps replies on the correct video.
3. **Authentication, authorization, and tests.** Verify caller identity and check comment ownership before edits or deletes. Add integration tests for the API and its database, including invalid replies, missing videos, and unauthorized writes.
4. **Deployment and observability.** Run the API and PostgreSQL with Docker Compose. Add a health endpoint, structured request logs, and a test workflow in GitHub Actions. Deploy a staging environment with a migrations step.
5. **System design.** Measure request latency under concurrent traffic and find the first bottleneck. Practice timeouts and retries, then design a cache for popular video threads and a background job for notifications. Document cache invalidation and how the worker avoids sending a duplicate notification.

For the first milestone, run one endpoint against the existing seed data and test the success, empty, and missing-video cases. [FastAPI database tutorial](https://fastapi.tiangolo.com/tutorial/sql-databases/) · [FastAPI testing](https://fastapi.tiangolo.com/tutorial/testing/) · [Docker Compose quickstart](https://docs.docker.com/compose/gettingstarted/)

## Keep these SQL exercises as reference

1. **Join correctness and NULLs.** Rewrite the `NATURAL JOIN` examples with explicit join conditions. Find channels with zero videos using `NOT EXISTS`. Test whether `COUNT(*)` and `COUNT(v.video_id)` give the same result for those channels. Check for duplicate rows when joining videos and comments.
2. **Window functions and recursive CTEs.** Get the three newest comments per video with `ROW_NUMBER()`. Give the ordering a tie-breaker. Use a recursive CTE to return a comment thread with depth and a stable path.
3. **Query plans and indexes.** Compare `EXPLAIN (ANALYZE, BUFFERS)` before and after adding a composite index on `comments (video_id, created_at DESC, comment_id DESC)`. Record the scan type, sort step, and estimated versus actual row counts. Try reversing the index column order. Use MySQL's `EXPLAIN ANALYZE` on an equivalent query.
4. **Transactions and concurrency.** In two sessions, update the same practice row and observe blocking with `SELECT ... FOR UPDATE`. Try commit, rollback, and a savepoint. Compare what each session sees at Read Committed and Repeatable Read.
5. **Modeling and migrations.** Check whether the schema prevents comments from replying across videos. Add a constraint that enforces your intended rule and test valid and invalid inserts. Port the schema to MySQL and document differences in identity columns, timestamps, and upserts.

References: [PostgreSQL query plans](https://www.postgresql.org/docs/current/using-explain.html) and [MySQL InnoDB isolation levels](https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html).
