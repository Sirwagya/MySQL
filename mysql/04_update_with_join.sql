-- ============================================================================
-- 04_update_with_join.sql
--
-- Demonstrates updating salaries through a join with a lookup table,
-- then verifying the change with a scalar-subquery filter.
--
-- Note: MySQL's multi-table UPDATE syntax does not accept NATURAL JOIN,
-- so the UPDATE below must list an explicit join condition, e.g.
--   UPDATE employees e JOIN departments d ON e.department_id = d.id
-- The safe-updates guard is disabled for the session to allow the bulk
-- raise without a key column in the WHERE clause.
-- ============================================================================
USE subquery_practice;


SET
  sql_safe_updates = 0;


-- Give everyone in the IT department a 10% raise
UPDATE employees
NATURAL JOIN departments
SET
  salary = salary * 1.1
WHERE
  departments.department_name = 'IT';


-- Verify: show the employees that land in the IT department
SELECT
  *
FROM
  employees
WHERE
  department_id = (
    SELECT
      id
    FROM
      departments
    WHERE
      department_name = 'IT'
  );
