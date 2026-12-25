-- ============================================================================
-- Assignment 7: Full-Stack DBMS & PostgreSQL
-- File: postgreSQL_assignment.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Database Setup
-- ----------------------------------------------------------------------------
-- Create a fresh database named company_db.
-- Run this statement while connected to the default 'postgres' database,
-- then connect to company_db (e.g., \c company_db in psql) before running
-- the table creation, data insertion, and query statements below.
CREATE DATABASE company_db;

-- ----------------------------------------------------------------------------
-- Table Creation
-- ----------------------------------------------------------------------------

-- Create the departments table first because employees.department_id
-- references departments.department_id via a foreign key constraint.
CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);

-- Create the employees table storing employee details, department reference,
-- numeric salary, and nullable employment status.
CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    age INTEGER NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    department_id INTEGER REFERENCES departments(department_id),
    salary NUMERIC NOT NULL,
    status VARCHAR(50)
);

-- ----------------------------------------------------------------------------
-- Sample Data Insertion
-- ----------------------------------------------------------------------------

-- Insert the 3 departments into the departments table.
INSERT INTO departments (department_id, department_name)
VALUES
    (1, 'Engineering'),
    (2, 'Marketing'),
    (3, 'Finance');

-- Insert the 20 sample employees into the employees table.
INSERT INTO employees (employee_id, employee_name, age, email, department_id, salary, status)
VALUES
    (1, 'Alice', 30, 'alice@example.com', 1, 60000, NULL),
    (2, 'Bob', 35, 'bob@example.net', 2, 65000, NULL),
    (3, 'Charlie', 28, 'charlie@google.com', 1, 55000, NULL),
    (4, 'David', 33, 'david@yahoo.com', 2, 62000, NULL),
    (5, 'Eve', 31, 'eve@example.net', 3, 58000, NULL),
    (6, 'Frank', 29, 'frank@example.com', 1, 59000, NULL),
    (7, 'Grace', 34, 'grace@google.com', 2, 63000, NULL),
    (8, 'Henry', 32, 'henry@yahoo.com', 3, 57000, NULL),
    (9, 'Ivy', 27, 'ivy@gmail.com', 1, 56000, NULL),
    (10, 'Jack', 36, 'jack@example.net', 2, 64000, NULL),
    (11, 'Karen', 29, 'karen@gmail.com', 3, 60000, NULL),
    (12, 'Liam', 33, 'liam@gmail.com', 1, 59000, NULL),
    (13, 'Mia', 31, 'mia@yahoo.com', 2, 62000, NULL),
    (14, 'Nora', 28, 'nora@yahoo.com', 3, 57000, NULL),
    (15, 'Oliver', 35, 'oliver@example.net', 1, 61000, NULL),
    (16, 'Penelope', 30, 'penelope@google.com', 2, 63000, NULL),
    (17, 'Quinn', 32, 'quinn@google.com', 3, 59000, NULL),
    (18, 'Rachel', 27, 'rachel@gmail.com', 1, 55000, NULL),
    (19, 'Sam', 34, 'sam@example.net', 2, 64000, NULL),
    (20, 'Taylor', 31, 'taylor@yahoo.com', 3, 58000, NULL);

-- ----------------------------------------------------------------------------
-- SQL Queries
-- ----------------------------------------------------------------------------

-- Query 1: Retrieve all employees with a salary greater than 60000.
-- Filters rows in the employees table where salary strictly exceeds 60000.
SELECT *
FROM employees
WHERE salary > 60000;

-- Query 2: Retrieve the names of employees using a limit of 2, starting from the 3rd employee.
-- Orders by employee_id for deterministic sequence, skips the first 2 rows (OFFSET 2),
-- and returns the next 2 rows (LIMIT 2): Charlie and David.
SELECT employee_name
FROM employees
ORDER BY employee_id
LIMIT 2 OFFSET 2;

-- Query 3: Calculate and display the average age of all employees.
-- Computes the mean of the age column across all rows and rounds to 1 decimal place.
SELECT ROUND(AVG(age), 1) AS average_age
FROM employees;

-- Query 4: Retrieve the names of employees whose email addresses contain
-- 'example.com', 'example.net', or 'google.com'.
-- Uses the LIKE operator with % wildcards to match substrings within the email column.
SELECT employee_name
FROM employees
WHERE email LIKE '%example.com%'
   OR email LIKE '%example.net%'
   OR email LIKE '%google.com%';

-- Query 5: Retrieve the names of all employees who belong to the department titled 'Engineering'.
-- Joins employees with departments on department_id and filters for 'Engineering'.
SELECT e.employee_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
WHERE d.department_name = 'Engineering';

-- Query 6: Update the status of the employee with the highest salary to 'Promoted'.
-- Uses a scalar subquery with MAX(salary) to locate the highest-paid employee(s)
-- and updates their status column to 'Promoted'.
UPDATE employees
SET status = 'Promoted'
WHERE salary = (
    SELECT MAX(salary)
    FROM employees
);

-- Query 7: Retrieve the department name and the average salary of employees in each department.
-- Joins employees and departments, groups rows by department, and computes AVG(salary)
-- per department ordered by department_id.
SELECT d.department_name, AVG(e.salary)
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;
