# Assignment 7: DBMS & PostgreSQL

Solution files for the PostgreSQL assignment:

- [postgreSQL_assignment.sql](./postgreSQL_assignment.sql): Database creation, table definitions (`departments` and `employees`), sample data insertion, and all 7 SQL queries with explanatory comments.

---

## PostgreSQL Theory Questions

### 1. What is PostgreSQL?

PostgreSQL is an open-source, object-relational database management system (ORDBMS) known for strict SQL standards compliance, extensibility, and data integrity. Originally developed at UC Berkeley as POSTGRES, it stores data in relational tables while also supporting advanced features such as user-defined data types, custom functions, JSON/JSONB storage, full-text search, and concurrency control through Multi-Version Concurrency Control (MVCC).

PostgreSQL is ACID-compliant (Atomicity, Consistency, Isolation, Durability), meaning transactions execute reliably even under concurrent access or system failures. It is widely used for transactional web backends, analytics workloads, and geospatial applications (via PostGIS).

---

### 2. What is the purpose of a database schema in PostgreSQL?

A schema in PostgreSQL is a named namespace inside a database that organizes and isolates database objects such as tables, views, indexes, sequences, data types, and functions.

Key purposes of schemas include:

- **Logical organization:** Grouping related tables into distinct modules (for example, `auth`, `billing`, or `analytics`) within a single database.
- **Name collision prevention:** Allowing two schemas in the same database to hold objects with identical names (such as `hr.employees` and `archive.employees`).
- **Access control:** Granting or revoking permissions at the schema level so different users or roles can access only specific groups of objects.

By default, PostgreSQL places new objects in the `public` schema unless another schema is specified or configured via `search_path`.

---

### 3. Explain the primary key and foreign key concepts.

**Primary Key (`PRIMARY KEY`):**
A primary key is a column (or combination of columns) that uniquely identifies each row in a table. It enforces two rules automatically:
- **Uniqueness:** No two rows can have the same primary key value.
- **Not Null:** Primary key columns cannot contain `NULL` values.

A table can have only one primary key. In this assignment, `department_id` is the primary key of `departments`, and `employee_id` is the primary key of `employees`.

**Foreign Key (`FOREIGN KEY`):**
A foreign key is a column (or set of columns) in one table that references the primary key (or a unique key) of another table. It enforces **referential integrity**, ensuring that a child row cannot point to a parent row that does not exist.

In this assignment, `employees.department_id` references `departments.department_id`. Because of this constraint, inserting an employee with a non-existent `department_id` is rejected unless the value is `NULL` or matches an existing row in `departments`.

---

### 4. What is the difference between the `VARCHAR` and `CHAR` data types?

Both `VARCHAR(n)` (character varying) and `CHAR(n)` (fixed-length character) store character strings up to `n` characters, but they differ in padding and storage behavior:

| Feature | `CHAR(n)` | `VARCHAR(n)` |
| --- | --- | --- |
| Length behavior | Fixed length; shorter strings are right-padded with spaces up to `n` characters. | Variable length; stores only the actual characters without space padding. |
| Trailing spaces | Significant up to length `n` on storage, though ignored in some comparisons. | Preserved as entered, without adding extra padding. |
| Storage overhead | Always occupies space for `n` characters (plus length header for multibyte encodings). | Uses space proportional to the actual string length (plus 1 or 4 bytes overhead). |
| Best use case | Truly fixed-width codes (such as 2-letter country codes like `'US'`). | Variable-length text such as names, emails, and descriptions. |

In PostgreSQL specifically, `VARCHAR(n)` without a length limit (`VARCHAR`) behaves identically to `TEXT`, and there is no performance penalty for choosing `VARCHAR` or `TEXT` over `CHAR(n)`.

---

### 5. Explain the purpose of the `WHERE` clause in a `SELECT` statement.

The `WHERE` clause filters rows from a table (or joined result set) before projection, grouping, or sorting occurs. Only rows for which the `WHERE` condition evaluates to `TRUE` are included in the output.

It supports comparison operators (`=`, `<>`, `>`, `<`, `>=`, `<=`), logical operators (`AND`, `OR`, `NOT`), range checks (`BETWEEN`), set membership (`IN`), null checks (`IS NULL`, `IS NOT NULL`), and pattern matching (`LIKE`, `ILIKE`).

Example from the assignment:

```sql
SELECT *
FROM employees
WHERE salary > 60000;
```

Here, PostgreSQL inspects each row in `employees` and returns only those whose `salary` exceeds `60000`. Note that `WHERE` filters individual rows before aggregation, whereas `HAVING` filters grouped rows after `GROUP BY`.

---

### 6. What are the `LIMIT` and `OFFSET` clauses used for?

`LIMIT` and `OFFSET` restrict how many rows a query returns and where the slice begins:

- **`LIMIT count`:** Caps the maximum number of rows returned by the query.
- **`OFFSET start`:** Skips the specified number of initial rows before returning rows.

Together, they are commonly used to implement pagination or extract a specific subset of rows. Always pair `LIMIT` and `OFFSET` with an `ORDER BY` clause so the row sequence is deterministic across executions.

Example from the assignment (retrieve 2 employee names starting from the 3rd employee):

```sql
SELECT employee_name
FROM employees
ORDER BY employee_id
LIMIT 2 OFFSET 2;
```

`OFFSET 2` skips the first 2 employees (`Alice` and `Bob`), and `LIMIT 2` returns the next 2 (`Charlie` and `David`).

---

### 7. How can you perform data modification using `UPDATE` statements?

The `UPDATE` statement modifies existing rows in a table. Its core structure specifies the target table, the column assignments under `SET`, and an optional `WHERE` condition selecting which rows to modify:

```sql
UPDATE table_name
SET column1 = value1,
    column2 = value2
WHERE condition;
```

Without a `WHERE` clause, every row in the table is updated. An `UPDATE` can also compute new values from expressions or subqueries, and PostgreSQL supports an optional `RETURNING` clause to inspect the modified rows immediately.

Example from the assignment:

```sql
UPDATE employees
SET status = 'Promoted'
WHERE salary = (
    SELECT MAX(salary)
    FROM employees
);
```

This finds the maximum salary via a subquery and updates the `status` column to `'Promoted'` for the matching employee row.

---

### 8. What is the significance of the `JOIN` operation, and how does it work in PostgreSQL?

In normalized relational databases, related data is split across separate tables to eliminate redundancy and avoid update anomalies. The `JOIN` operation reconstructs relationships across tables at query time by matching rows based on a join condition (typically a foreign key matching a primary key).

Common join types in PostgreSQL include:

- **`INNER JOIN`:** Returns only rows that have matching values in both tables.
- **`LEFT JOIN` (`LEFT OUTER JOIN`):** Returns all rows from the left table and matching rows from the right table, filling unmatched right-side columns with `NULL`.
- **`RIGHT JOIN` (`RIGHT OUTER JOIN`):** Returns all rows from the right table and matching rows from the left table.
- **`FULL OUTER JOIN`:** Returns all rows from both tables, with `NULL` wherever no match exists.
- **`CROSS JOIN`:** Produces the Cartesian product of both tables.

Internally, PostgreSQL's query planner chooses among three join execution strategies depending on table size, indexes, and statistics: **Nested Loop Join**, **Hash Join**, or **Merge Join**.

Example from the assignment:

```sql
SELECT e.employee_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
WHERE d.department_name = 'Engineering';
```

---

### 9. Explain the `GROUP BY` clause and its role in aggregation operations.

The `GROUP BY` clause partitions rows that share identical values in one or more specified columns into summary groups. Once rows are grouped, aggregate functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) run once per group rather than once across the entire table, producing one summary row per distinct group.

Rules when using `GROUP BY`:
- Any non-aggregated column in the `SELECT` list must appear in the `GROUP BY` clause (or be functionally dependent on a primary key included in `GROUP BY`).
- `WHERE` filters raw rows before `GROUP BY` forms groups; `HAVING` filters groups after aggregation completes.

Example from the assignment:

```sql
SELECT d.department_name, AVG(e.salary)
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;
```

This groups employee rows by department and computes the average salary for each department separately.

---

### 10. How can you calculate aggregate functions like `COUNT`, `SUM`, and `AVG` in PostgreSQL?

Aggregate functions compute a single summary value from a set of input rows. They can run across an entire table or across subsets created with `GROUP BY`.

- **`COUNT`:** Counts rows or non-null values.
  - `COUNT(*)` counts all rows in the input (including rows with `NULL` values).
  - `COUNT(column_name)` counts only rows where `column_name` is not `NULL`.
  - `COUNT(DISTINCT column_name)` counts unique non-null values.
- **`SUM(column_name)`:** Adds all non-null numeric values in the column.
- **`AVG(column_name)`:** Calculates the arithmetic mean of all non-null numeric values in the column (ignoring `NULL`s).

Examples:

```sql
-- Overall aggregates across all employees
SELECT
    COUNT(*) AS total_employees,
    SUM(salary) AS total_payroll,
    ROUND(AVG(age), 1) AS average_age
FROM employees;
```

`ROUND(AVG(column), precision)` can be used when a fixed number of decimal places is desired because `AVG()` on integer or numeric columns returns a high-precision `numeric` type in PostgreSQL.

---

### 11. What is the purpose of an index in PostgreSQL, and how does it optimize query performance?

An index is a separate auxiliary data structure (most commonly a B-tree) built on one or more table columns to speed up data retrieval. Without an index, PostgreSQL must perform a **Sequential Scan**, reading every page of the table from start to finish to locate matching rows. With an index, PostgreSQL can traverse the index structure directly to the matching row pointers (TIDs) in logarithmic time (`O(log n)` for B-trees).

Indexes improve performance for:
- Equality and range lookups in `WHERE` clauses (`=`, `<`, `>`, `BETWEEN`, `IN`).
- `JOIN` key lookups on foreign keys.
- Sorting (`ORDER BY`) and uniqueness enforcement (`PRIMARY KEY` and `UNIQUE` constraints automatically create B-tree indexes).

PostgreSQL also supports specialized index types including **Hash**, **GIN** (for arrays, JSONB, and full-text search), **GiST**, and **BRIN** (for very large, naturally ordered tables). Because indexes consume disk space and must be updated during `INSERT`, `UPDATE`, and `DELETE` operations, they should be created selectively on frequently queried columns.

---

### 12. Explain the concept of a PostgreSQL view and how it differs from a table.

A **view** is a saved SQL query stored in the database under a name and queried like a virtual table. A standard view does not store row data on disk; each time you select from it, PostgreSQL executes the underlying query against the base tables and returns current results.

| Aspect | Table | Standard View |
| --- | --- | --- |
| Data storage | Stores actual rows physically on disk. | Stores only the query definition; reads dynamically from base tables. |
| Purpose | Primary data persistence and integrity enforcement. | Simplifies complex joins, hides sensitive columns, and provides a stable interface. |
| Constraints and indexes | Supports primary keys, foreign keys, check constraints, and indexes directly. | Does not hold its own indexes or constraints (relies on base table indexes). |
| Modifications | Directly supports `INSERT`, `UPDATE`, and `DELETE`. | Automatically updatable only when backed by a simple single-table query without aggregates or joins. |

For read-heavy queries where caching computed results is beneficial, PostgreSQL also offers **materialized views** (`CREATE MATERIALIZED VIEW`), which persist query results on disk and update them on demand via `REFRESH MATERIALIZED VIEW`.
