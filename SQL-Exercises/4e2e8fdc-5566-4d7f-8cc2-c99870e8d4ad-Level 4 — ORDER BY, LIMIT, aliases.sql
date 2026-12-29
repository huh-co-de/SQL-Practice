
-- Level 4 — ORDER BY, LIMIT, aliases
-- ans 46
select * from employee_demographics
order by first_name; 

-- ans 47
select * from employee_demographics
order by age desc; 

-- ans 48
 select gender,
 age
 from employee_demographics
 order by gender,age desc;
 
 -- ans 49
 select salary
 from employee_salary
 order by salary desc
 limit 3;
 
 -- ans 50
 select age as youngest_emp
 from employee_demographics
 order by age 
 limit 5;
 
 -- ans 51
 select * 
 from employee_demographics
 limit 5 offset 5;
 
 -- ans 52
 select avg(salary) as average_salary
 from employee_salary;
 
 -- ans 53
 -- Explain why using column positions in ORDER BY is less maintainable than using column names.
 -- Using column positions in ORDER BY is less maintainable because 
 -- the query depends on the position of columns in the SELECT statement rather than their actual names. 
 SELECT gender, age
FROM employee_demographics
ORDER BY gender, age DESC;
