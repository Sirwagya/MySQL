-- ============================================================================
-- 03_ml_decision_table_dataset.sql
--
-- Stores a small "hostel food decision" table used as a training dataset
-- for machine-learning coursework (decision trees / ID3-style attribute
-- analysis). Each row is one day's decision on whether to order food
-- instead of eating at the mess.
--
-- Attributes
--   day            sample id (D1..D14)
--   mess_food      mess quality: Bad / Average / Good
--   day_type       Weekend / Weekday
--   exam_tomorrow  Yes / No
--   pocket_money   High / Low
-- Target
--   order_food     Yes / No
--
-- The queries at the bottom compute class and attribute frequencies,
-- the first step of entropy / information-gain calculations.
-- ============================================================================
USE semB1;


CREATE TABLE hostel_food_decisions (
  day VARCHAR(5) PRIMARY KEY,
  mess_food VARCHAR(10),
  day_type VARCHAR(10),
  exam_tomorrow VARCHAR(3),
  pocket_money VARCHAR(10),
  order_food VARCHAR(3)
);


INSERT INTO
  hostel_food_decisions (day, mess_food, day_type, exam_tomorrow, pocket_money, order_food)
VALUES
  ('D1', 'Bad', 'Weekend', 'No', 'High', 'Yes'),
  ('D2', 'Bad', 'Weekday', 'Yes', 'High', 'Yes'),
  ('D3', 'Bad', 'Weekday', 'No', 'Low', 'No'),
  ('D4', 'Bad', 'Weekend', 'Yes', 'Low', 'No'),
  ('D5', 'Bad', 'Weekday', 'No', 'High', 'Yes'),
  ('D6', 'Good', 'Weekend', 'No', 'High', 'No'),
  ('D7', 'Good', 'Weekday', 'Yes', 'Low', 'No'),
  ('D8', 'Good', 'Weekday', 'No', 'High', 'No'),
  ('D9', 'Good', 'Weekend', 'Yes', 'High', 'No'),
  ('D10', 'Average', 'Weekend', 'No', 'Low', 'Yes'),
  ('D11', 'Average', 'Weekday', 'Yes', 'High', 'No'),
  ('D12', 'Average', 'Weekday', 'No', 'High', 'Yes'),
  ('D13', 'Average', 'Weekend', 'Yes', 'Low', 'No'),
  ('D14', 'Average', 'Weekday', 'Yes', 'Low', 'No');


-- ---------------------------------------------------------------------------
-- Frequency analysis: value counts per attribute (for information gain)
-- ---------------------------------------------------------------------------
SELECT
  day_type,
  COUNT(*)
FROM
  hostel_food_decisions
GROUP BY
  day_type;


SELECT
  mess_food,
  COUNT(*)
FROM
  hostel_food_decisions
GROUP BY
  mess_food;


SELECT
  exam_tomorrow,
  COUNT(*)
FROM
  hostel_food_decisions
GROUP BY
  exam_tomorrow;


SELECT
  pocket_money
FROM
  hostel_food_decisions
GROUP BY
  pocket_money;


SELECT
  order_food,
  COUNT(*)
FROM
  hostel_food_decisions
GROUP BY
  order_food;


-- ---------------------------------------------------------------------------
-- Class distribution conditional on pocket_money = 'Low'
-- ---------------------------------------------------------------------------
SELECT
  *
FROM
  hostel_food_decisions
WHERE
  pocket_money = 'Low';


WITH
  low_money AS (
    SELECT
      *
    FROM
      hostel_food_decisions
    WHERE
      pocket_money = 'Low'
  )
SELECT
  order_food,
  COUNT(*)
FROM
  low_money
GROUP BY
  order_food;
