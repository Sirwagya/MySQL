-- Active: 1797404799851@@127.0.0.1@5432@learn
DROP TABLE practice;


CREATE TABLE practice (
  name INTEGER PRIMARY KEY NOT NULL CHECK (name > 0),
  col VARCHAR(50) UNIQUE
);


BEGIN;


ALTER TABLE practice
ADD isTrue BOOLEAN;


ALTER TABLE practice
RENAME COLUMN col TO id;


INSERT INTO
  practice (name, id, isTrue)
VALUES
  (2, 'Piko', TRUE),
  (6, 'Niko', TRUE),
  (1, 'Sam', TRUE),
  (12, 'Ram', TRUE),
  (13, 'Sak', FALSE);


SELECT
  *
FROM
  practice;


UPDATE practice
SET
  id = 'Kima'
WHERE
  name = 1;


UPDATE practice
SET
  name = name - 9
WHERE
  name NOT IN (1, 2, 6);


CREATE TABLE Member (
  member_id VARCHAR(5) PRIMARY KEY,
  name VARCHAR(30) NOT NULL,
  email VARCHAR(50) UNIQUE,
  age INT CHECK (age >= 10),
  city VARCHAR(20) DEFAULT 'Pune'
);


CREATE TABLE Issue (
  issue_id VARCHAR(5) PRIMARY KEY,
  member_id VARCHAR(5),
  book_id VARCHAR(5),
  FOREIGN KEY (member_id) REFERENCES Member (member_id)
);


START TRANSACTION;


DROP TABLE practice;


SELECT
  *
FROM
  practice;


ROLLBACK;
