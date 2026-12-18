-- ============================================================================
-- 01_setup_sample_database.sql
--
-- Creates the sql_practice database and its sample schema:
--   departments, employees, customers, orders
--
-- All inserts use ON DUPLICATE KEY UPDATE, so this script is idempotent
-- and safe to re-run to reset the sample data.
--
-- Schema
--   departments(id, department_name)
--   employees(id, name, salary, department_id -> departments.id, city)
--   customers(id, name, city)
--   orders(order_id, customer_id -> customers.id, amount, status)
-- ============================================================================

-- Create new database
CREATE DATABASE IF NOT EXISTS sql_practice;
USE sql_practice;

-- 1. Departments table
CREATE TABLE IF NOT EXISTS departments (
    id INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL
);

INSERT INTO departments (id, department_name) VALUES
(1, 'Engineering'),
(2, 'HR'),
(3, 'Sales'),
(4, 'Product')
ON DUPLICATE KEY UPDATE department_name = VALUES(department_name);

-- 2. Employees table
CREATE TABLE IF NOT EXISTS employees (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    department_id INT NOT NULL,
    city VARCHAR(50) NOT NULL,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

INSERT INTO employees (id, name, salary, department_id, city) VALUES
(1,  'Aman',  50000,  1, 'Pune'),
(2,  'Riya',  75000,  1, 'Pune'),
(3,  'Karan', 90000,  1, 'Bhopal'),
(4,  'Neha',  60000,  2, 'Pune'),
(5,  'Rahul', 85000,  2, 'Indore'),
(6,  'Priya', 95000,  2, 'Pune'),
(7,  'Arjun', 45000,  3, 'Bhopal'),
(8,  'Sneha', 70000,  3, 'Jabalpur'),
(9,  'Vikas', 80000,  3, 'Pune'),
(10, 'Ankit', 110000, 4, 'Pune'),
(11, 'Pooja', 65000,  4, 'Indore'),
(12, 'Mohit', 120000, 4, 'Bhopal')
ON DUPLICATE KEY UPDATE
    name          = VALUES(name),
    salary        = VALUES(salary),
    department_id = VALUES(department_id),
    city          = VALUES(city);

-- 3. Customers table
CREATE TABLE IF NOT EXISTS customers (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL
);

INSERT INTO customers (id, name, city) VALUES
(1, 'Aarav', 'Pune'),
(2, 'Meera', 'Bhopal'),
(3, 'Kabir', 'Indore'),
(4, 'Isha',  'Pune'),
(5, 'Rohan', 'Jabalpur')
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    city = VALUES(city);

-- 4. Orders table
CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

INSERT INTO orders (order_id, customer_id, amount, status) VALUES
(101, 1, 40000, 'Delivered'),
(102, 1, 70000, 'Delivered'),
(103, 2, 25000, 'Delivered'),
(104, 2, 90000, 'Delivered'),
(105, 3, 55000, 'Delivered')
ON DUPLICATE KEY UPDATE
    customer_id = VALUES(customer_id),
    amount      = VALUES(amount),
    status      = VALUES(status);
