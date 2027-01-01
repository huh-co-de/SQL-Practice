
SELECT first_name, LENGTH(first_name) AS name_length
FROM employee_demographics
WHERE LENGTH(first_name) > 6; 

SELECT first_name, LENGTH(first_name) AS name_length
FROM employee_demographics
ORDER BY name_length;

SELECT UPPER('Leslie'); -- LESLIE
SELECT LOWER('LESLIE'); -- leslie

SELECT first_name, UPPER(first_name) AS uppercase_name
FROM employee_demographics;

SELECT first_name, LOWER(first_name) AS uppercase_name
FROM employee_demographics;

SELECT LOWER(TRIM(first_name)) AS cleaned_name, COUNT(*) AS row_count
FROM employee_demographics
GROUP BY LOWER(TRIM(first_name));

SELECT TRIM('   SQL Notes   '); -- SQL Notes
SELECT LTRIM('   SQL Notes   '); -- SQL Notes plus trailing spaces
SELECT RTRIM('   SQL Notes   '); -- leading spaces plus SQL Notes

SELECT TRIM(department_name) AS department, COUNT(*) AS row_count
FROM parks_departments
GROUP BY TRIM(department_name);

SELECT LEFT('Leslie', 3);  -- Les
SELECT RIGHT('Leslie', 2); -- ie

SELECT
    first_name,
    LEFT(first_name, 4) AS first_four,
    RIGHT(first_name, 2) AS last_two
FROM employee_demographics;


SELECT SUBSTRING('Leslie', 3, 2); -- sl

SELECT birth_date, SUBSTRING(birth_date, 6, 2) AS birth_month
FROM employee_demographics;

SELECT REPLACE('Parks and Recreation', 'and', '&');
-- Parks & Recreation

SELECT REPLACE('987-654-3210', '-', '') AS digits_only;
-- 9876543210


SELECT LOCATE('x', 'Alexander'); -- 4
SELECT LOCATE('zz', 'Alexander'); -- 0

SELECT first_name, LOCATE('an', LOWER(first_name)) AS position_of_an
FROM employee_demographics;

SELECT CONCAT('Hello', ' ', 'SQL'); -- Hello SQL

SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM employee_demographics;

SELECT LOWER(TRIM(first_name)) AS cleaned_name
FROM employee_demographics;

SELECT CONCAT(
    UPPER(LEFT(TRIM(first_name), 1)),
    LOWER(SUBSTRING(TRIM(first_name), 2))
) AS title_case_name
FROM employee_demographics;

SELECT first_name, age,
    CASE
        WHEN age <= 30 THEN 'Young'
        WHEN age <= 50 THEN 'Middle Age'
        ELSE 'Older'
    END AS age_group
FROM employee_demographics;

SELECT first_name, age,
CASE
    WHEN age BETWEEN 18 AND 25 THEN '18-25'
    WHEN age BETWEEN 26 AND 40 THEN '26-40'
    WHEN age BETWEEN 41 AND 60 THEN '41-60'
    ELSE 'Outside ranges'
END AS age_band
FROM employee_demographics;

SELECT first_name, salary,
    CASE
        WHEN salary < 50000 THEN salary * 1.05
        WHEN salary > 50000 THEN salary * 1.07
        ELSE salary
    END AS new_salary
FROM employee_salary;


SELECT first_name, salary, dept_id,
    CASE
        WHEN dept_id = 6 THEN salary * 0.10
        ELSE 0
    END AS bonus
FROM employee_salary;

SELECT first_name, salary, dept_id,
    CASE
        WHEN salary >= 70000 AND dept_id = 6 THEN 'High Salary - Finance'
        WHEN salary >= 70000 THEN 'High Salary'
        WHEN dept_id = 6 THEN 'Finance'
        ELSE 'Other'
    END AS employee_category
FROM employee_salary;


SELECT
    SUM(CASE WHEN age < 30 THEN 1 ELSE 0 END) AS under_30,
    SUM(CASE WHEN age >= 30 THEN 1 ELSE 0 END) AS age_30_or_more
FROM employee_demographics;

SELECT dept_id,
    SUM(CASE WHEN salary < 40000 THEN 1 ELSE 0 END) AS low_count,
    SUM(CASE WHEN salary BETWEEN 40000 AND 70000 THEN 1 ELSE 0 END) AS medium_count,
    SUM(CASE WHEN salary > 70000 THEN 1 ELSE 0 END) AS high_count
FROM employee_salary
GROUP BY dept_id;


SELECT
    CASE
        WHEN salary < 40000 THEN 'Low'
        WHEN salary <= 70000 THEN 'Medium'
        ELSE 'High'
    END AS salary_band,
    COUNT(*) AS employee_count,
    AVG(salary) AS average_salary
FROM employee_salary
GROUP BY
    CASE
        WHEN salary < 40000 THEN 'Low'
        WHEN salary <= 70000 THEN 'Medium'
        ELSE 'High'
    END;
    
    
SELECT first_name, salary
FROM employee_salary
WHERE salary > (
    SELECT AVG(salary)
    FROM employee_salary
);


SELECT first_name, salary,
    (SELECT AVG(salary) FROM employee_salary) AS company_average
FROM employee_salary;

SELECT first_name, salary, dept_id
FROM employee_salary
WHERE dept_id = (
    SELECT dept_id
    FROM parks_departments
    WHERE department_name = 'Finance'
);



SELECT first_name, dept_id
FROM employee_salary
WHERE dept_id IN (
    SELECT dept_id
    FROM parks_departments
    WHERE department_name IN ('Finance', 'Parks')
);


SELECT summary.dept_id, summary.average_salary
FROM (
    SELECT dept_id, AVG(salary) AS average_salary
    FROM employee_salary
    GROUP BY dept_id
) AS summary
WHERE summary.average_salary > 60000;


SELECT first_name, salary,
    (SELECT AVG(salary) FROM employee_salary) AS company_average,
    salary - (SELECT AVG(salary) FROM employee_salary) AS difference
FROM employee_salary;


SELECT e.first_name, e.dept_id, e.salary
FROM employee_salary AS e
WHERE e.salary > (
    SELECT AVG(s.salary)
    FROM employee_salary AS s
    WHERE s.dept_id = e.dept_id
);

SELECT d.department_id, d.department_name
FROM parks_departments AS d
WHERE EXISTS (
    SELECT 1
    FROM employee_salary AS e
    WHERE e.dept_id = d.department_id
);


CREATE TEMPORARY TABLE high_salary_employees AS
SELECT employee_id, first_name, last_name, salary, dept_id
FROM employee_salary
WHERE salary >= 70000;

SELECT *
FROM high_salary_employees
ORDER BY salary DESC;


SELECT dept_id, COUNT(*) AS employee_count, AVG(salary) AS average_salary
FROM high_salary_employees
GROUP BY dept_id;

CREATE TEMPORARY TABLE analyst_working_table (
    employee_id INT,
    employee_name VARCHAR(100),
    salary DECIMAL(10,2),
    salary_band VARCHAR(20)
);

INSERT INTO analyst_working_table
    (employee_id, employee_name, salary, salary_band)
SELECT employee_id,
       CONCAT(first_name, ' ', last_name),
       salary,
       CASE
           WHEN salary < 40000 THEN 'Low'
           WHEN salary <= 70000 THEN 'Medium'
           ELSE 'High'
       END
FROM employee_salary;


DROP TEMPORARY TABLE IF EXISTS high_salary_employees;

DELIMITER $$

CREATE PROCEDURE show_all_employees()
BEGIN
    SELECT *
    FROM employee_salary;
END $$

DELIMITER ;

CALL show_all_employees();


DELIMITER $$

CREATE PROCEDURE large_salary_report()
BEGIN
    SELECT first_name, last_name, salary
    FROM employee_salary
    WHERE salary >= 70000
    ORDER BY salary DESC;
END $$

DELIMITER ;

CALL large_salary_report();


DELIMITER $$

CREATE PROCEDURE department_reports()
BEGIN
    SELECT dept_id, COUNT(*) AS employee_count
    FROM employee_salary
    GROUP BY dept_id;

    SELECT dept_id, AVG(salary) AS average_salary
    FROM employee_salary
    GROUP BY dept_id;
END $$

DELIMITER ;

call department_reports()



DELIMITER $$

CREATE PROCEDURE get_employee_salary(IN p_employee_id INT)
BEGIN
    SELECT employee_id, first_name, last_name, salary
    FROM employee_salary
    WHERE employee_id = p_employee_id;
END $$

DELIMITER ;

CALL get_employee_salary(1);
CALL get_employee_salary(7);



DELIMITER $$

CREATE PROCEDURE get_employees_above_salary(IN p_min_salary DECIMAL(10,2))
BEGIN
    SELECT first_name, last_name, salary
    FROM employee_salary
    WHERE salary >= p_min_salary
    ORDER BY salary DESC;
END $$

DELIMITER ;

CALL get_employees_above_salary(50000);
CALL get_employees_above_salary(75000);




DELIMITER $$

CREATE PROCEDURE count_employees(OUT p_employee_count INT)
BEGIN
    SELECT COUNT(*)
    INTO p_employee_count
    FROM employee_salary;
END $$

DELIMITER ;

CALL count_employees(@total_employees);
SELECT @total_employees;

