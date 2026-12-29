-- Level 5 — JOINs

-- ans 54
select ed.first_name,
es.salary
from employee_demographics as ed
join employee_salary as es
on ed.employee_id = es.employee_id; 

-- ans 55
select *
from employee_demographics as ed
 left join employee_salary as es
on ed.employee_id = es.employee_id; 

-- ans 56
select *
from employee_salary as es
right join employee_demographics as ed
on ed.employee_id = es.employee_id;

-- ans 57
select es.employee_id
from employee_salary as es
join employee_demographics as ed
on ed.employee_id = es.employee_id;

-- ans 58
select sal.employee_id
from employee_salary as sal
join employee_demographics as dem
on dem.employee_id = sal.employee_id;

--  ans 59
select ed.first_name,
es.salary,
pd.department_name
from employee_demographics as ed
join employee_salary as es
on ed.employee_id = es.employee_id
join parks_departments as pd
on es.dept_id = pd.department_id;

-- ans 60
-- Explain why joining two tables on a column with duplicate values can multiply result rows.
-- Joining two tables on a column with duplicate values can multiply result rows because SQL 
-- matches every row in one table with every matching row in the other table.
-- If a join key appears multiple times in both tables, each matching combination is returned, increasing the
-- number of rows in the result.

-- ans 61
SELECT
    e.first_name AS employee,
    d.first_name AS coworker,
    e.dept_id
FROM employee_salary AS e
JOIN employee_salary AS d
    ON e.dept_id = d.dept_id
    AND e.employee_id <> d.employee_id;
    
-- ans 62
select * 
from employee_demographics as ed
left join employee_salary as es
on ed.employee_id = es.employee_id 
where dept_id is null; 

-- ans 63
-- Explain the difference between INNER JOIN and LEFT JOIN using a real-world example.
-- INNER JOIN: Returns only rows that have matching values in both tables.
-- LEFT JOIN: Returns all rows from the left table and matching rows from the right table. 
-- If no match exists, the right table's columns contain NULL. 
select *
from employee_demographics as ed
join employee_salary as es
on ed.employee_id = es.employee_id;

select *
from employee_demographics as ed
 left join employee_salary as es
on ed.employee_id = es.employee_id;