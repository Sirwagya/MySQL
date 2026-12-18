-- ============================================================================
-- 02_cte_subqueries_window_functions.sql
--
-- Practice drills for three related SQL features:
--   1. Common Table Expressions (WITH ... AS) for reusable sub-results
--   2. Scalar and correlated subqueries
--   3. Window functions (OVER, PARTITION BY, ROW_NUMBER)
--
-- Requires the sample database from 01_setup_sample_database.sql.
-- Sections tagged "sql_practice" use that schema; sections tagged
-- "subquery_practice" expect a similar employees/departments schema
-- under a different database name.
-- ============================================================================
USE subquery_practice;


-- ---------------------------------------------------------------------------
-- Part 1: Basic CTEs
-- ---------------------------------------------------------------------------
-- Simple CTE: average salary per department
WITH
  x AS (
    SELECT
      d.department_name,
      AVG(e.salary) AS avg_salary
    FROM
      employees AS e
      NATURAL INNER JOIN departments AS d
    GROUP BY
      d.department_name
  )
SELECT
  *
FROM
  x;


USE sql_practice;


-- CTE filtering high earners
WITH
  high_salary AS (
    SELECT
      *
    FROM
      employees
    WHERE
      salary > 70000
  )
SELECT
  *
FROM
  high_salary;


-- CTE: average salary per department
WITH
  dept_avg AS (
    SELECT
      department_id,
      AVG(salary) AS avg_salary
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  department_id,
  avg_salary
FROM
  dept_avg;


-- CTE with HAVING-style filtering on the aggregated result
WITH
  dept_avg AS (
    SELECT
      department_id,
      AVG(salary) AS avg_salary
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  *
FROM
  dept_avg
WHERE
  avg_salary > 70000;


-- CTE: head count per department
WITH
  dept_count AS (
    SELECT
      department_id,
      COUNT(*) AS employee_count
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  department_id,
  employee_count
FROM
  dept_count;


-- Join a CTE back to a base table
WITH
  dept_avg AS (
    SELECT
      department_id,
      AVG(salary) AS avg_salary
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  d.department_name,
  da.avg_salary
FROM
  dept_avg da
  NATURAL JOIN departments d;


-- Departments with at least 3 employees
WITH
  dept_count AS (
    SELECT
      department_id,
      COUNT(*) AS employee_count
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  d.department_name,
  dc.employee_count
FROM
  dept_count dc
  NATURAL JOIN departments d
WHERE
  dc.employee_count >= 3;


-- Best- and worst-paid departments
WITH
  dept_avg AS (
    SELECT
      department_id,
      AVG(salary) AS avg_salary
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  *
FROM
  dept_avg
ORDER BY
  avg_salary DESC
LIMIT
  1;


WITH
  dept_avg AS (
    SELECT
      department_id,
      AVG(salary) AS avg_salary
    FROM
      employees
    GROUP BY
      department_id
  )
SELECT
  *
FROM
  dept_avg
ORDER BY
  avg_salary ASC
LIMIT
  1;


-- Employees earning above the company average (CTE version)
WITH
  company_avg AS (
    SELECT
      AVG(salary) AS avg_salary
    FROM
      employees
  )
SELECT
  e.*
FROM
  employees e
  NATURAL JOIN company_avg ca
WHERE
  e.salary > ca.avg_salary;


-- Same as above with a scalar subquery, plus the count of such employees
SELECT
  COUNT(*) AS employee_count
FROM
  employees
WHERE
  salary > (
    SELECT
      AVG(salary)
    FROM
      employees
  );


-- ---------------------------------------------------------------------------
-- Part 2: Scalar subqueries and window functions
-- ---------------------------------------------------------------------------
USE subquery_practice;


-- Company-wide average salary shown next to every employee
SELECT
  name,
  salary,
  (
    SELECT
      AVG(salary)
    FROM
      employees
  ) AS average_salary
FROM
  employees;


-- Window equivalents of aggregates over the whole table
SELECT
  name,
  salary,
  SUM(salary) OVER () AS company_total
FROM
  employees;


SELECT
  name,
  salary,
  COUNT(*) OVER () AS employees_total
FROM
  employees;


SELECT
  name,
  salary,
  MAX(salary) OVER () AS max_salary,
  MIN(salary) OVER () AS min_salary
FROM
  employees;


-- Correlated subquery: department average next to each employee
SELECT
  name,
  salary,
  (
    SELECT
      AVG(e2.salary)
    FROM
      employees e2
    WHERE
      e2.department_id = e1.department_id
  ) AS average_salary
FROM
  employees e1;


-- Same result as a window function
SELECT
  name,
  salary,
  AVG(salary) OVER (
    PARTITION BY
      department_id
  ) AS average_salary
FROM
  employees;


SELECT
  name,
  salary,
  SUM(salary) OVER (
    PARTITION BY
      department_id
  ) AS total_salary
FROM
  employees;


-- All five aggregates, company-wide and per department
SELECT
  name,
  salary,
  COUNT(*) OVER (
    PARTITION BY
      department_id
  ) AS count_,
  SUM(salary) OVER (
    PARTITION BY
      department_id
  ) AS total_salary,
  AVG(salary) OVER (
    PARTITION BY
      department_id
  ) AS average_salary,
  MAX(salary) OVER (
    PARTITION BY
      department_id
  ) AS max_salary,
  MIN(salary) OVER (
    PARTITION BY
      department_id
  ) AS min_salary
FROM
  employees;


-- Salary rank via correlated subquery (1 = highest paid)
SELECT
  e1.name,
  e1.salary,
  1 + (
    SELECT
      COUNT(*)
    FROM
      employees e2
    WHERE
      e2.salary > e1.salary
  ) AS salary_rank
FROM
  employees e1
ORDER BY
  e1.salary DESC;


-- Top 2 earners per department using ROW_NUMBER()
WITH
  ranked AS (
    SELECT
      name,
      salary,
      department_id,
      ROW_NUMBER() OVER (
        PARTITION BY
          department_id
        ORDER BY
          salary DESC
      ) AS salary_rank
    FROM
      employees
  )
SELECT
  *
FROM
  ranked
WHERE
  salary_rank < 3;
