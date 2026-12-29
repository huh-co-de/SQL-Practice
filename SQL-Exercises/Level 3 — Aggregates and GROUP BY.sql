
-- Level 3 — Aggregates and GROUP BY 
-- ans 26

select count(employee_id)
 from employee_demographics;
 
 -- ans 27
 select count(employee_id)
 from employee_demographics
 where birth_date <> null;
 
 -- ans 28
 SELECT MIN(age) AS youngest_age
FROM employee_demographics;

-- ans 29
 SELECT MAX(age) AS oldest_age
FROM employee_demographics;

-- ans 30
select avg(age) as avg_age
from employee_demographics; 
 
-- ans 31
select sum(salary) as total_salary
from employee_salary; 

-- ans 32
select gender,count(gender) as gender_count
from employee_demographics
group by gender; 

-- ans 33
 select gender, avg(age) as avg_age
 from employee_demographics
 group by gender;
 
 -- ans 34
 select gender ,
 max(age) as max_age,
 min(age) as min_age
 from employee_demographics
 group by gender;
 
 -- ans 35
 select occupation,
 avg(salary) as avg_salary
 from employee_salary
 group by occupation;
 
 -- ans 36
 select dept_id,
 sum(salary) as total_salary
 from employee_salary
 group by dept_id;
 
 -- ans 37 
 select dept_id,
 count(employee_id) as employee_count
 from employee_salary
 group by dept_id;
 
 -- ans 38
 select occupation, 
 dept_id,
 count(employee_id) as employee_count
 from employee_salary
 group by occupation,dept_id;
 
 -- ans 39 
 select gender,
 avg(age) as avg_age
 from employee_demographics
group by gender
having avg_age > 40;

-- ans 40
select dept_id,
sum(salary) as total_salary
from employee_salary
group by dept_id
having total_salary > 100000

-- ans 41
select occupation,
count(employee_id) as employee_count
from employee_salary
group by occupation
having employee_count >= 2;

-- ans 42
SELECT COUNT(DISTINCT dept_id) AS unique_department_count
FROM employee_salary;

-- ans 43
select gender,
first_name,
avg(age) as avg_age
from employee_demographics
group by gender; -- GROUP BY gender creates one group for each gender.
				 -- Multiple first names can exist within the same group.
				 -- SQL cannot select an individual first_name unless it is
				 -- included in GROUP BY or used with an aggregate function.

-- ans 44 
-- Explain the difference between WHERE salary > 50000 before grouping and HAVING AVG(salary) > 50000 after grouping. 
-- WHERE filters individual rows before GROUP BY.
-- HAVING filters grouped results after aggregation.
-- WHERE salary > 50000 filters individual employees.
-- HAVING AVG(salary) > 50000 filters groups based on their average salary.

-- ans 45
-- For a query grouped by department, describe what one output row represents.
-- When a query is grouped by department, each output row represents one unique department and contains the aggregated information calculated for that department, such as total salary, average salary, or employee count. 
 