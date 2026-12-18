-- Practice inserts, filters, updates and deletes. Roll back the exercise at the end.
BEGIN;


CREATE TEMP TABLE student (
  id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  student_name text NOT NULL,
  age integer NOT NULL CHECK (age >= 0)
);


INSERT INTO
  student (student_name, age)
VALUES
  ('Student A', 21),
  ('Student B', 21),
  ('Student C', 19);


SELECT
  student_name
FROM
  student
WHERE
  age = 19;


UPDATE student
SET
  age = 20
WHERE
  student_name = 'Student C';


DELETE FROM student
WHERE
  student_name = 'Student B';


SELECT
  *
FROM
  student
ORDER BY
  id;


ROLLBACK;
