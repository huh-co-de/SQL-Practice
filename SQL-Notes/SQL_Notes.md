---
title: SQL Notes — SELECT, Filtering, GROUP BY, JOINs & UNION
subject: SQL / MySQL
level: Beginner to Advanced
source: Lesson transcript supplied by user, expanded with beginner explanations and practice
tags:
  - sql
  - mysql
  - data-analytics
  - study-notes
---

# SQL Notes: From Beginner to Advanced

> [!abstract] What these notes cover
> These notes explain the topics in your transcript: selecting columns, calculations, `DISTINCT`, `WHERE`, comparison and logical operators, `LIKE`, `GROUP BY`, aggregate functions, `ORDER BY`, `HAVING`, `LIMIT`, aliases, joins, self joins, multiple-table joins, and `UNION`.
>
> I have added beginner-friendly explanations, practical examples, common mistakes, and extra practice topics. Examples use **MySQL** and a fictional Parks & Recreation employee database.

## 1. Understand the example database

Imagine these tables:

### `employee_demographics`

| employee_id | first_name | last_name | age | gender | birth_date |
|---:|---|---|---:|---|---|
| 1 | Leslie | Knope | 44 | Female | 1979-01-18 |
| 3 | Tom | Haverford | 36 | Male | 1987-07-20 |
| 4 | April | Ludgate | 29 | Female | 1994-03-02 |
| 5 | Andy | Dwyer | 34 | Male | 1989-08-25 |
| 6 | Ron | Swanson | 55 | Male | 1968-05-06 |

### `employee_salary`

| employee_id | occupation | salary | dept_id |
|---:|---|---:|---:|
| 1 | Director | 90000 | 1 |
| 3 | Office Manager | 50000 | 2 |
| 4 | Assistant | 45000 | 1 |
| 5 | Maintenance | 50000 | 3 |
| 6 | Director | 75000 | 1 |

### `park_departments`

| department_id | department_name |
|---:|---|
| 1 | Parks |
| 2 | Administration |
| 3 | Maintenance |

> [!note] Important
> These are simplified sample rows for learning. Your actual transcript database may contain different rows and values. The SQL patterns are what matter.

## 2. What SQL does

SQL lets you ask a database questions about its data.

- **Table**: data organized into rows and columns.
- **Row / record**: one item, such as one employee.
- **Column / field**: one attribute, such as salary.
- **Query**: an instruction written in SQL.
- **Result set**: the rows and columns returned by a query.
- **Database**: a collection of related tables and other database objects.

A query does not normally change the stored data unless you use a command such as `UPDATE`, `INSERT`, or `DELETE`. The `SELECT` queries in these notes only read data.

## 3. SELECT and FROM

### Select every column

```sql
SELECT *
FROM employee_demographics;
```

- `SELECT` says which columns to return.
- `*` means all columns.
- `FROM` says which table to read.

Use `*` while exploring a table. In real reports, it is usually better to list the columns you need.

### Select specific columns

```sql
SELECT first_name, last_name, birth_date
FROM employee_demographics;
```

This returns only those three columns. The comma separates column names.

### Format a query across lines

```sql
SELECT
    first_name,
    last_name,
    birth_date
FROM employee_demographics;
```

SQL ignores most whitespace, so the one-line and multi-line versions mean the same thing. Multiple lines make longer queries easier to read.

### Specify the database

```sql
SELECT first_name
FROM parks_and_recreation.employee_demographics;
```

`database_name.table_name` identifies the table inside a particular database. This is useful when you work with multiple databases.

## 4. Calculations inside SELECT

SQL can calculate values while returning results.

```sql
SELECT
    first_name,
    age,
    age + 10 AS age_in_10_years
FROM employee_demographics;
```

`age + 10` calculates a new value. It does **not** update the stored age in the table.

### Arithmetic operators

| Operator | Meaning | Example |
|---|---|---|
| `+` | Addition | `salary + 5000` |
| `-` | Subtraction | `salary - 1000` |
| `*` | Multiplication | `salary * 1.10` |
| `/` | Division | `salary / 12` |
| `%` | Remainder / modulo | `age % 2` |

### Order of operations

SQL follows standard arithmetic precedence:

1. Parentheses
2. Exponents where supported
3. Multiplication and division
4. Addition and subtraction

```sql
SELECT
    age,
    (age + 10) * 2 AS result
FROM employee_demographics;
```

For age 30, the result is `(30 + 10) * 2 = 80`. Parentheses make your intention clear.

> [!tip] Use parentheses
> When an expression is important or complicated, use parentheses rather than relying on memory of precedence.

## 5. Comments

Comments are notes for people reading the SQL. They are not executed.

```sql
-- This is a single-line comment

/* This is a
   multi-line comment */
```

In MySQL, `#` can also start a single-line comment, but `-- ` is more portable across SQL systems.

## 6. DISTINCT: return unique combinations

`DISTINCT` removes duplicate rows from the result set.

```sql
SELECT gender
FROM employee_demographics;
```

This may return Female and Male many times.

```sql
SELECT DISTINCT gender
FROM employee_demographics;
```

Now each gender value appears once.

### DISTINCT with multiple columns

```sql
SELECT DISTINCT first_name, gender
FROM employee_demographics;
```

SQL checks the **combination** of `first_name` and `gender`. It does not make each column individually unique.

For example, `(Alex, Male)` and `(Alex, Female)` are two different combinations.

### DISTINCT vs GROUP BY

```sql
SELECT DISTINCT gender
FROM employee_demographics;
```

and

```sql
SELECT gender
FROM employee_demographics
GROUP BY gender;
```

Both can return one row per gender. `GROUP BY` becomes especially useful when you want to calculate something for each group, such as average salary by department.

## 7. WHERE: filter rows

`WHERE` filters individual rows before they are grouped or aggregated.

```sql
SELECT *
FROM employee_salary
WHERE salary > 50000;
```

Only employees whose salary is strictly greater than 50,000 are returned.

### Comparison operators

| Operator | Meaning | Example |
|---|---|---|
| `=` | Equal to | `gender = 'Female'` |
| `<>` | Not equal to | `gender <> 'Female'` |
| `!=` | Not equal to in MySQL | `gender != 'Female'` |
| `>` | Greater than | `salary > 50000` |
| `<` | Less than | `age < 40` |
| `>=` | Greater than or equal to | `salary >= 50000` |
| `<=` | Less than or equal to | `age <= 35` |

**Greater than** `50000` excludes 50000. **Greater than or equal to** `50000` includes it.

### Text and numbers

```sql
WHERE first_name = 'Leslie'
```

Text values are usually placed in single quotes.

```sql
WHERE age = 44
```

Numbers usually do not need quotes.

### Date filtering

MySQL commonly stores dates in `YYYY-MM-DD` format.

```sql
SELECT *
FROM employee_demographics
WHERE birth_date > '1985-01-01';
```

This returns dates later than January 1, 1985. A date comparison is not the same as comparing a person's age.

## 8. Logical operators: AND, OR, NOT

Logical operators combine conditions.

### AND: every condition must be true

```sql
SELECT *
FROM employee_demographics
WHERE gender = 'Male'
  AND age > 40;
```

A row must be Male **and** older than 40.

### OR: at least one condition must be true

```sql
SELECT *
FROM employee_demographics
WHERE gender = 'Female'
   OR age > 50;
```

A row is returned if it is Female, older than 50, or both.

### NOT: reverse a condition

```sql
SELECT *
FROM employee_demographics
WHERE NOT gender = 'Female';
```

This excludes rows where gender is Female. For clearer style, many people write:

```sql
WHERE gender <> 'Female'
```

### Parentheses matter

```sql
SELECT *
FROM employee_demographics
WHERE (gender = 'Female' AND age < 40)
   OR age > 50;
```

This means: females younger than 40, **or anyone** older than 50.

Without parentheses, SQL's operator precedence can make a mixed `AND`/`OR` query behave differently than you intended. Use parentheses to show the logic explicitly.

## 9. LIKE: search for text patterns

`=` looks for an exact match. `LIKE` lets you search using a pattern.

### Wildcards

| Wildcard | Meaning |
|---|---|
| `%` | Zero, one, or many characters |
| `_` | Exactly one character |

### Starts with

```sql
SELECT *
FROM employee_demographics
WHERE first_name LIKE 'A%';
```

Names beginning with A.

### Ends with

```sql
WHERE first_name LIKE '%y';
```

Names ending with y.

### Contains

```sql
WHERE first_name LIKE '%er%';
```

Names containing `er` anywhere.

### Exact character count pattern

```sql
WHERE first_name LIKE 'A___';
```

Starts with A followed by exactly three characters, so the total pattern length is four characters.

### Combine wildcards

```sql
WHERE first_name LIKE 'A___%';
```

Starts with A, then has at least three more characters; anything may follow.

> [!warning] LIKE and case
> Whether `LIKE` is case-sensitive depends on the MySQL collation and settings. Do not assume every database behaves identically.

## 10. Aggregate functions

Aggregate functions calculate a summary from multiple rows.

| Function | What it returns | Example |
|---|---|---|
| `COUNT(*)` | Number of rows | `COUNT(*)` |
| `COUNT(column)` | Number of non-NULL values in column | `COUNT(salary)` |
| `COUNT(DISTINCT column)` | Number of unique non-NULL values | `COUNT(DISTINCT dept_id)` |
| `SUM(column)` | Total | `SUM(salary)` |
| `AVG(column)` | Average of non-NULL values | `AVG(age)` |
| `MIN(column)` | Smallest value | `MIN(age)` |
| `MAX(column)` | Largest value | `MAX(salary)` |

Example:

```sql
SELECT
    AVG(age) AS average_age,
    MIN(age) AS youngest_age,
    MAX(age) AS oldest_age,
    COUNT(*) AS employee_count
FROM employee_demographics;
```

This returns one summary row for the entire table.

> [!important] COUNT and NULL
> `COUNT(*)` counts rows. `COUNT(column)` counts only rows where that column is not `NULL`. This difference is important when a field contains missing values.

## 11. GROUP BY — the key concept

### What GROUP BY means

`GROUP BY` puts rows with the same value (or same combination of values) into groups. Aggregate functions then calculate one result per group.

Think of it this way:

- Without `GROUP BY`, `AVG(age)` calculates one average for the whole table.
- With `GROUP BY gender`, SQL calculates one average for each gender.
- With `GROUP BY dept_id`, SQL calculates one average for each department.

### Example 1: count employees in each gender group

```sql
SELECT
    gender,
    COUNT(*) AS employee_count
FROM employee_demographics
GROUP BY gender;
```

Imagine the source data has 7 Male rows and 4 Female rows. The result would be:

| gender | employee_count |
|---|---:|
| Female | 4 |
| Male | 7 |

The numbers are illustrative; your actual result depends on your table.

### Example 2: average age by gender

```sql
SELECT
    gender,
    AVG(age) AS average_age
FROM employee_demographics
GROUP BY gender;
```

SQL gathers all Female rows and calculates their average age, then gathers all Male rows and calculates their average age.

### Example 3: total salary by occupation

```sql
SELECT
    occupation,
    SUM(salary) AS total_salary
FROM employee_salary
GROUP BY occupation;
```

Each occupation appears once, with the combined salary for that occupation.

### Example 4: multiple grouping columns

```sql
SELECT
    occupation,
    dept_id,
    COUNT(*) AS employee_count
FROM employee_salary
GROUP BY occupation, dept_id;
```

SQL creates a group for each unique **occupation + department** combination.

If Office Manager appears in Department 2 and Department 4, these are separate groups. Grouping by two columns does not mean “group by either one”; it means group by their combined values.

### Example 5: average salary by department

```sql
SELECT
    dept_id,
    AVG(salary) AS average_salary
FROM employee_salary
GROUP BY dept_id;
```

This is a common business-analysis question: “What is the average salary in each department?”

### The SELECT and GROUP BY rule

In a grouped query, each selected expression generally must be either:

1. Included in the `GROUP BY`, or
2. Wrapped in an aggregate function, such as `SUM()`, `AVG()`, `MIN()`, `MAX()`, or `COUNT()`.

Correct:

```sql
SELECT gender, AVG(age)
FROM employee_demographics
GROUP BY gender;
```

`gender` is grouped. `AVG(age)` is aggregated.

Incorrect in standard SQL:

```sql
SELECT gender, first_name, AVG(age)
FROM employee_demographics
GROUP BY gender;
```

Why? A gender group may contain many first names. SQL cannot choose one meaningful `first_name` to represent the whole group.

> [!warning] MySQL behavior
> MySQL with `ONLY_FULL_GROUP_BY` enabled rejects many queries that select non-grouped, non-aggregated columns. Do not rely on relaxed settings that return an arbitrary value.

### GROUP BY vs ORDER BY

- `GROUP BY` forms groups and often reduces many rows into one summary row per group.
- `ORDER BY` sorts the rows returned by the query.
- `GROUP BY` does not guarantee the final display order. Add `ORDER BY` when you need sorting.

### GROUP BY mental model

Suppose the data is:

| department | salary |
|---|---:|
| Sales | 40000 |
| Sales | 50000 |
| IT | 60000 |
| IT | 80000 |
| HR | 45000 |

Query:

```sql
SELECT department, AVG(salary) AS avg_salary
FROM employees
GROUP BY department;
```

SQL makes three groups:

- Sales → 40,000 and 50,000 → average 45,000
- IT → 60,000 and 80,000 → average 70,000
- HR → 45,000 → average 45,000

Result: three rows, one per department.

## 12. WHERE vs HAVING

This is one of the most important SQL distinctions.

- `WHERE` filters **individual source rows before grouping**.
- `HAVING` filters **groups after aggregation**.

### WHERE example

```sql
SELECT
    dept_id,
    AVG(salary) AS average_salary
FROM employee_salary
WHERE salary > 40000
GROUP BY dept_id;
```

First, employees with salary 40,000 or less are removed. Then the average is calculated from the remaining employees in each department.

### HAVING example

```sql
SELECT
    dept_id,
    AVG(salary) AS average_salary
FROM employee_salary
GROUP BY dept_id
HAVING AVG(salary) > 60000;
```

SQL calculates each department's average first. Then it returns only departments whose average is above 60,000.

### Use both together

```sql
SELECT
    dept_id,
    AVG(salary) AS average_salary,
    COUNT(*) AS employee_count
FROM employee_salary
WHERE salary >= 40000
GROUP BY dept_id
HAVING COUNT(*) >= 2
ORDER BY average_salary DESC;
```

Interpretation:
1. Keep employees earning at least 40,000.
2. Group the remaining employees by department.
3. Calculate average salary and employee count.
4. Keep departments with at least two qualifying employees.
5. Sort by average salary, highest first.

### A useful rule

If the condition refers to a raw row value such as `salary`, use `WHERE` in most cases.

If the condition refers to an aggregate result such as `AVG(salary)` or `COUNT(*)`, use `HAVING`.

## 13. ORDER BY: sort the results

```sql
SELECT *
FROM employee_demographics
ORDER BY first_name ASC;
```

- `ASC` means ascending (A to Z, smallest to largest).
- `DESC` means descending (Z to A, largest to smallest).
- Ascending is the default if you do not specify direction.

### Sort by multiple columns

```sql
SELECT *
FROM employee_demographics
ORDER BY gender ASC, age DESC;
```

First sort by gender. Within each gender, sort age from highest to lowest.

The order of columns in `ORDER BY` matters. The second sort only breaks ties from the first sort.

> [!tip] Best practice
> Use column names in `ORDER BY`, not column positions like `ORDER BY 2, 4`. Positions are harder to maintain when the SELECT list changes.

## 14. LIMIT and OFFSET

`LIMIT` restricts how many rows are returned.

```sql
SELECT *
FROM employee_demographics
LIMIT 5;
```

Returns at most five rows. Without `ORDER BY`, those five rows are not guaranteed to be the “first” in a meaningful order.

### Top 3 highest salaries

```sql
SELECT *
FROM employee_salary
ORDER BY salary DESC
LIMIT 3;
```

Sort highest to lowest, then return three rows.

### OFFSET: skip rows

```sql
SELECT *
FROM employee_demographics
ORDER BY employee_id
LIMIT 3 OFFSET 2;
```

Skip the first two rows in the sorted result and return the next three.

MySQL also supports:

```sql
LIMIT 2, 3;
```

This means offset 2, return 3 rows. The `LIMIT count OFFSET offset` form is easier to read.

## 15. Aliases: rename output columns and tables

### Column alias

```sql
SELECT
    AVG(age) AS average_age
FROM employee_demographics;
```

`AS average_age` gives the calculated result a readable output name.

`AS` is optional in many MySQL alias cases, but including it makes the intent clearer.

### Table alias

```sql
SELECT
    dem.employee_id,
    dem.first_name,
    sal.salary
FROM employee_demographics AS dem
JOIN employee_salary AS sal
    ON dem.employee_id = sal.employee_id;
```

`dem` and `sal` are short names for the tables. They make joins easier to read.

## 16. JOINs: combine columns from related tables

A `JOIN` combines data from tables using a matching condition. It usually adds columns side by side.

### Why join?

The demographics table may store names and ages. The salary table may store salary and department. Joining lets you see employee information together without storing everything in one table.

### INNER JOIN

Returns only rows with a match in both tables.

```sql
SELECT
    dem.employee_id,
    dem.first_name,
    dem.last_name,
    sal.occupation,
    sal.salary
FROM employee_demographics AS dem
INNER JOIN employee_salary AS sal
    ON dem.employee_id = sal.employee_id;
```

If employee ID 2 exists in the salary table but not demographics, that employee is not returned by this inner join.

`JOIN` by itself normally means `INNER JOIN`.

### LEFT JOIN

Returns every row from the left table and matching rows from the right table. If there is no right-side match, right-side columns are `NULL`.

```sql
SELECT
    dem.employee_id,
    dem.first_name,
    sal.salary
FROM employee_demographics AS dem
LEFT JOIN employee_salary AS sal
    ON dem.employee_id = sal.employee_id;
```

All demographics employees remain in the output, even if salary data is missing.

### RIGHT JOIN

Returns every row from the right table and matching rows from the left table.

```sql
SELECT
    dem.first_name,
    sal.employee_id,
    sal.salary
FROM employee_demographics AS dem
RIGHT JOIN employee_salary AS sal
    ON dem.employee_id = sal.employee_id;
```

Every salary record remains, including an employee who has no demographics record.

### Visual comparison

| Join type | What is kept? |
|---|---|
| `INNER JOIN` | Matching rows from both tables |
| `LEFT JOIN` | Every left-table row + right-side matches |
| `RIGHT JOIN` | Every right-table row + left-side matches |

MySQL does not support `FULL OUTER JOIN` directly. It can be emulated with a combination of left and right joins plus `UNION`, with care to avoid duplicate matched rows.

### Ambiguous column names

If both tables have `employee_id`, this may be ambiguous:

```sql
SELECT employee_id
FROM employee_demographics AS dem
JOIN employee_salary AS sal
    ON dem.employee_id = sal.employee_id;
```

SQL needs to know which table's `employee_id` you mean.

Correct:

```sql
SELECT dem.employee_id
```

Use `table_alias.column_name` whenever a column exists in more than one joined table. It is also a good readability habit even when the column is not ambiguous.

### Join keys and duplicates

A join can create more rows than you expect if the join key appears multiple times in either table.

- One-to-one: one row matches one row.
- One-to-many: one row in table A matches multiple rows in table B.
- Many-to-many: multiple rows on both sides can multiply matches.

Always understand the grain of each table and check whether the join key is unique before trusting totals after a join.

## 17. SELF JOIN: join a table to itself

A self join uses the same table twice under different aliases.

Example: an employee table with `employee_id`, `employee_name`, and `manager_id`. The `manager_id` points to another employee in the same table.

```sql
SELECT
    e.employee_name AS employee,
    m.employee_name AS manager
FROM employees AS e
LEFT JOIN employees AS m
    ON e.manager_id = m.employee_id;
```

- `e` represents the employee row.
- `m` represents the manager row.
- The table is the same, but the aliases let SQL treat the two roles separately.

Self joins are useful for employee-manager relationships, finding pairs, and comparing records within one table.

## 18. JOIN three or more tables

You can add joins one at a time when there is a valid relationship between the tables.

```sql
SELECT
    dem.first_name,
    dem.last_name,
    sal.salary,
    pd.department_name
FROM employee_demographics AS dem
INNER JOIN employee_salary AS sal
    ON dem.employee_id = sal.employee_id
INNER JOIN park_departments AS pd
    ON sal.dept_id = pd.department_id;
```

Relationship path:

`employee_demographics.employee_id`
→ `employee_salary.employee_id`
→ `employee_salary.dept_id`
→ `park_departments.department_id`

The first and third tables do not need a direct matching column if the middle table connects them.

## 19. UNION and UNION ALL

A `JOIN` typically combines columns from related rows. A `UNION` stacks rows from separate query results.

### UNION

```sql
SELECT first_name, last_name
FROM employee_demographics

UNION

SELECT first_name, last_name
FROM employee_salary;
```

`UNION` combines the results and removes duplicate rows.

### UNION ALL

```sql
SELECT first_name, last_name
FROM employee_demographics

UNION ALL

SELECT first_name, last_name
FROM employee_salary;
```

`UNION ALL` keeps duplicates. It is often faster because SQL does not need to remove duplicates.

### UNION requirements

The SELECT statements must return:
- The same number of columns.
- Columns in corresponding positions with compatible data types.
- A meaningful structure: column 1 should represent the same kind of thing in both queries, column 2 the same kind of thing, and so on.

The output column names generally come from the first SELECT.

### Add a label to each result

```sql
SELECT
    first_name,
    last_name,
    'Demographics record' AS source_label
FROM employee_demographics

UNION ALL

SELECT
    first_name,
    last_name,
    'Salary record' AS source_label
FROM employee_salary;
```

Each query returns three columns, so the union can combine them. The label tells you which source each row came from.

## 20. SQL query clause order

A common query is written in this order:

```sql
SELECT
    department,
    AVG(salary) AS average_salary
FROM employees
WHERE salary > 30000
GROUP BY department
HAVING AVG(salary) > 50000
ORDER BY average_salary DESC
LIMIT 10;
```

### Written clause order

1. `SELECT`
2. `FROM`
3. `JOIN ... ON`
4. `WHERE`
5. `GROUP BY`
6. `HAVING`
7. `ORDER BY`
8. `LIMIT`

### Simplified logical processing order

SQL conceptually processes the query in a different order:

1. `FROM` and `JOIN` — identify and combine source rows
2. `WHERE` — filter individual rows
3. `GROUP BY` — form groups
4. Aggregate calculations
5. `HAVING` — filter groups
6. `SELECT` — produce selected expressions/columns
7. `DISTINCT` — remove duplicate result rows
8. `ORDER BY` — sort the output
9. `LIMIT` / `OFFSET` — return a portion of the result

This logical order helps explain why you cannot usually use an aggregate in `WHERE`: the group and aggregate do not exist at that stage.

## 21. NULL basics (extra topic)

`NULL` means missing, unknown, or not applicable. It is not the same as zero or an empty string.

Incorrect:

```sql
WHERE salary = NULL
```

Correct:

```sql
WHERE salary IS NULL
```

To find filled values:

```sql
WHERE salary IS NOT NULL
```

Because NULL represents unknown information, comparisons such as `salary = NULL` do not evaluate as true. Use `IS NULL` and `IS NOT NULL`.

## 22. Common beginner mistakes

- **Using `WHERE AVG(salary) > ...`**: aggregate conditions belong in `HAVING`.
- **Selecting a non-grouped column in a grouped query**: every selected non-aggregate expression should be grouped.
- **Forgetting commas in `SELECT`**: columns need comma separators, but not a comma immediately before `FROM`.
- **Using `=` when you mean a pattern**: use `LIKE` with `%` or `_`.
- **Thinking `_` means any number of characters**: it means exactly one character.
- **Using `COUNT(column)` when you mean row count**: use `COUNT(*)` to count rows.
- **Assuming `DISTINCT` makes each column unique separately**: it makes the full selected row combination unique.
- **Joining on the wrong key**: match columns that represent the same entity/key, not just columns with similar names.
- **Ignoring duplicates before joining**: one-to-many joins can multiply rows and inflate totals.
- **Using `LIMIT` without `ORDER BY` for a “top” result**: define the sort first.
- **Using `UNION` for unrelated columns**: keep the same column count and meaningful corresponding data.
- **Confusing GROUP BY and ORDER BY**: grouping summarizes; ordering sorts.
- **Forgetting quote marks around text and dates**: text/date values normally use single quotes.
- **Using `SELECT *` in final analysis queries**: select the fields you need, especially after joins.

## 23. Practice questions

> [!important] Practice method
> Try to write each query yourself before checking notes. Use the example table names and columns. Some questions need data not shown in the sample rows, so focus on writing the correct SQL rather than guessing the exact output.

### Level 1 — SQL foundations

1. Return every column from `employee_demographics`.
2. Return only `first_name` and `last_name`.
3. Return first name, last name, and age, with each selected column on a separate line.
4. Return each employee's name and age plus 5 years as a calculated column named `age_plus_5`.
5. Return salary and a calculated annual salary increase of 10% as `salary_after_raise`.
6. Return only unique gender values.
7. Return unique combinations of gender and age.
8. Add a comment above a query that selects all employee names.
9. Select the table from the `parks_and_recreation` database explicitly.
10. Explain in your own words the difference between a table, a row, and a column.

### Level 2 — WHERE and filtering

11. Return employees whose age is greater than 40.
12. Return employees whose age is 40 or greater.
13. Return employees whose salary is exactly 50,000.
14. Return employees whose salary is not 50,000.
15. Return employees whose salary is below 60,000.
16. Return employees born after January 1, 1985.
17. Return female employees younger than 40.
18. Return male employees older than 40.
19. Return employees who are female or older than 50.
20. Return employees who are not female and whose age is under 40.
21. Return employees whose first name begins with A.
22. Return employees whose first name ends with y.
23. Return employees whose first name contains the letters `er`.
24. Return names that start with A and have exactly three characters after A.
25. Explain the difference between `%` and `_` in `LIKE`.

### Level 3 — Aggregates and GROUP BY

26. Find the total number of rows in `employee_demographics`.
27. Count how many employees have a non-NULL birth date.
28. Find the youngest employee age.
29. Find the oldest employee age.
30. Find the average age of all employees.
31. Find the total salary paid to all employees.
32. Count employees in each gender group.
33. Find the average age for each gender.
34. Find the minimum and maximum age for each gender.
35. Find the average salary for each occupation.
36. Find the total salary for each department ID.
37. Count employees in each department ID.
38. Group by both occupation and department ID, and count rows in each combination.
39. Return each gender and its average age, but only genders whose average age is greater than 40.
40. Return departments whose total salary is greater than 100,000.
41. Return occupations with at least two employees.
42. Find the number of unique department IDs in `employee_salary`.
43. Explain why `SELECT gender, first_name, AVG(age) ... GROUP BY gender` is invalid under strict grouping rules.
44. Explain the difference between `WHERE salary > 50000` before grouping and `HAVING AVG(salary) > 50000` after grouping.
45. For a query grouped by department, describe what one output row represents.

### Level 4 — ORDER BY, LIMIT, aliases

46. Sort employees by first name A to Z.
47. Sort employees from oldest to youngest.
48. Sort by gender first, then age from highest to lowest within each gender.
49. Return the three highest salaries.
50. Return the five youngest employees.
51. Return the next five employees after skipping the first five, sorted by employee ID.
52. Give `AVG(salary)` the alias `average_salary`.
53. Explain why using column positions in `ORDER BY` is less maintainable than using column names.

### Level 5 — JOINs

54. INNER JOIN demographics and salary using employee ID. Return name and salary.
55. Return all demographics employees, even those without a salary row, using a LEFT JOIN.
56. Return every salary record, even if no demographics row exists, using a RIGHT JOIN.
57. Select employee ID from a join where both tables have that column. Make it unambiguous.
58. Use table aliases `dem` and `sal` in a join.
59. Join demographics, salary, and department tables to return employee name, salary, and department name.
60. Explain why joining two tables on a column with duplicate values can multiply result rows.
61. In an employee table with `employee_id`, `employee_name`, and `manager_id`, write a self join to show employee and manager names.
62. Use a LEFT JOIN to find demographics employees who have no matching salary record. (Hint: after the join, filter for a right-table key that is NULL.)
63. Explain the difference between INNER JOIN and LEFT JOIN using a real-world example.

### Level 6 — UNION and mixed queries

64. Combine first and last names from demographics and salary using UNION.
65. Combine the same name fields using UNION ALL.
66. Add a source label to each query and combine them with UNION ALL.
67. Explain why two SELECT statements in a UNION need the same number of columns.
68. Write a query that returns average salary by department, only for employees earning at least 40,000, and only includes departments with at least two qualifying employees. Sort highest average first.
69. Find the top three occupations by total salary.
70. Find departments with more than three employees and an average salary above 55,000.
71. Join the employee and department tables, then group by department name to calculate employee count and average salary.
72. Return employees whose salary is above the overall company average. (Hint: use a subquery.)
73. Return each department's average salary alongside the overall average salary. (Hint: use a subquery or window function.)
74. Explain how a JOIN differs from a UNION in the shape of the output.

## 24. Challenge tasks — analyst-style questions

Use the tables in the example database. Write SQL, then explain what your query tells a business user.

1. Which department has the highest average salary?
2. Which occupation has the largest total salary cost?
3. How many employees are in each department, and which department has the most?
4. Which occupations have an average salary above 60,000?
5. Which employees are missing salary records?
6. Which salary records are missing employee demographic details?
7. Find employees earning more than their department's average salary.
8. Identify departments where the total salary is high but employee count is low.
9. Compare average age by gender, and explain why an average alone does not show the full distribution.
10. Create a result showing employee name, occupation, salary, department name, and a label: `High salary` if salary is over 70,000, otherwise `Standard salary`.
11. Find the three highest-paying occupations, including ties if possible.
12. Check whether the employee ID is unique in each table. Explain how duplicate keys could affect joins.
13. Create a summary by department with employee count, minimum salary, maximum salary, and average salary.
14. Filter to salaries above 40,000 first, group by occupation, then show only occupations with at least two qualifying employees and average salary above 50,000.
15. Build a small “department salary report” query with readable aliases, sensible sorting, and only the columns needed by a manager.

## 25. Answer-yourself checklist

Before you consider a query finished, ask:

- [ ] Am I selecting the right columns?
- [ ] Am I reading from the right table(s)?
- [ ] Does my WHERE filter individual rows correctly?
- [ ] If I use GROUP BY, does each selected non-aggregate column belong in the group?
- [ ] Am I using HAVING only for group-level conditions?
- [ ] Have I checked whether NULL values matter?
- [ ] Could a JOIN create duplicate rows?
- [ ] Does the join key represent the same entity in both tables?
- [ ] Does UNION have matching column counts and compatible types?
- [ ] Did I add ORDER BY before using LIMIT for a top/bottom result?
- [ ] Are my aliases understandable?
- [ ] Is the query formatted so another person can read it?

## 26. Suggested learning order

1. `SELECT`, `FROM`, column selection, calculations
2. `WHERE` and comparison operators
3. `AND`, `OR`, `NOT`, parentheses
4. `LIKE`, `DISTINCT`, and NULL
5. Aggregate functions: `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
6. `GROUP BY` with one column, then multiple columns
7. `WHERE` vs `HAVING`
8. `ORDER BY`, `LIMIT`, aliases
9. INNER JOIN, LEFT JOIN, RIGHT JOIN
10. Multiple-table joins and self joins
11. `UNION` and `UNION ALL`
12. Mixed business questions
13. Next topics: subqueries, CTEs, window functions, CASE, date/string functions, and data cleaning

> [!success] The main GROUP BY idea
> **Group rows by the category you want to compare, then calculate a summary for each group.**
>
> Example question: “What is the average salary for each department?”
>
> - Category: department
> - Measure: salary
> - Calculation: average
> - SQL: `SELECT dept_id, AVG(salary) FROM employee_salary GROUP BY dept_id;`

## 27. Extra topics to learn next

These are not fully covered in the transcript, but they are useful after mastering the current material:

- **CASE**: create categories, such as High / Medium / Low salary.
- **Subqueries**: compare a row to a calculated value, such as the overall average salary.
- **CTEs (`WITH`)**: break a complex query into readable steps.
- **Window functions**: calculate rankings, running totals, and group averages without collapsing every group into one row.
- **Date functions**: extract year/month, calculate date differences, and group by time period.
- **String functions**: trim spaces, change case, combine strings, and clean inconsistent text.
- **Data quality checks**: identify duplicates, missing values, invalid dates, and inconsistent categories.
