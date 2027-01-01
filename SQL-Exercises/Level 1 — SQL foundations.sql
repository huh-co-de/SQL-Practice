
--  Level 1 — SQL foundations
-- ans 1 
select * from employee_demographics;

-- ans 2
select first_name,
last_name 
from employee_demographics;

-- ans 3
select first_name,
last_name,
age
from employee_demographics; 

-- ans 4
 select first_name,
 age,
 age + 5 as age_plus_5
 from employee_demographics;
 
 -- ans 5
 select salary,
 salary + (salary*0.10) as salary_after_raise
  from employee_salary;
  
  -- ans 6
  select distinct gender
  from employee_demographics;
  
  -- ans 7
  select distinct gender
  , age 
  from employee_demographics;
  
  -- ans 8
  -- Select all employee names
SELECT first_name, last_name
FROM employee_demographics;

-- ans 9
 USE parks_and_recreation;

SELECT *
FROM employee_demographics;

-- ans 10
-- a table contain rows and column and store data in them  
-- row conatin all information about a field and column 
-- has title like a name about which row has data 