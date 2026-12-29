
-- Level 2 — WHERE and filtering
-- ans 11  
select first_name 
from employee_demographics
where age > 40;

-- ans 12
select first_name 
from employee_demographics
where age >= 40; 

-- ans 13
 select first_name
 from employee_salary
 where salary = 50000;
 
 -- ans 14 
 select first_name
 from employee_salary
 where salary <> 50000;
 
 -- ans 15
 select first_name
 from employee_salary
 where salary < 60000;
 
 -- ans 17
 select * from
 employee_demographics
 where birth_date = 1985-1-1;
 
 -- ans 16 
 select * from 
 employee_demographics 
 where gender = "Female" and age < 40;
 
 -- ans 18
 select * from
 employee_demographics
 where birth_date = 1985-1-1;
 
 -- ans 18 
 select * from 
 employee_demographics 
 where gender = "Male" and age > 40;
 
 -- ans 19 
select * from 
 employee_demographics 
 where gender = "Female" and age > 50;
 
-- ans 20
select * from 
 employee_demographics 
 where gender = "Male" and age < 40; 
 
-- ans 21
 select * from
 employee_demographics
 where first_name like "A%";
 
 -- ans 22
 select * from
 employee_demographics
 where first_name like "%y";
 
 -- ans 23
 select * from
 employee_demographics
 where first_name like "%er%";
 
 -- ans 24
 select * from
 employee_demographics
 where first_name like "A___";
 
 -- ans 25
 -- % is used in like where we just want to match letter and dont care about word length
 -- __ is used when we need fix length letter 