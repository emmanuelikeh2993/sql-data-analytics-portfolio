-- ==============================================================================
-- Employee HR Analytics
-- ==============================================================================

-- 1. Table Creation
CREATE TABLE employee_hr (
    emp_id bigserial,
    satisfaction numeric(3, 1),
    evaluation numeric(3, 1),
    number_of_projects smallint,
    average_monthly_hours smallint,
    time_spent_company smallint,
    work_accident smallint,
    promotion smallint,
    department varchar(25),
    salary_inr int,
    churn varchar(1)
);

-- 2. Data Import
-- NOTE: Update the file path to match your local machine directory
COPY employee_hr
FROM 'C:\Users\Emmanuel\Desktop\INSIGHT PORTFOLIO\CSV FILES\Employee_HR.csv'
WITH (FORMAT CSV, HEADER);

-- 3. Table Aggregates: Salary Extremes
SELECT min(salary_inr) AS lowest_annual_salary,
       max(salary_inr) AS highest_annual_salary
FROM employee_hr;

-- 4. Averages: Monthly hours worked
SELECT round(avg(average_monthly_hours), 1) AS average_hours
FROM employee_hr;

-- 5. Median Calculation (Using Continuous Percentile)
SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY salary_inr) AS median_salary
FROM employee_hr;

-- 6. Exploratory Analysis: Checking for Correlation
-- Pulling top 10 overworked employees to observe promotion trends
SELECT emp_id, 
       number_of_projects, 
       average_monthly_hours,
       promotion
FROM employee_hr
ORDER BY number_of_projects DESC, average_monthly_hours DESC
LIMIT 10;

-- 7. Distinct Values: Project counts
SELECT DISTINCT(number_of_projects)
FROM employee_hr
ORDER BY number_of_projects ASC;

-- 8. Advanced Pattern Matching (ILIKE)
SELECT emp_id, 
       department, 
       salary_inr
FROM employee_hr
WHERE department ILIKE '%man%' OR department ILIKE 's%';

-- 9. Combining Math and Filters: High Performer Churn Salary
SELECT round(avg(salary_inr), 2) AS average_high_performer_churn_salary 
FROM employee_hr
WHERE CAST(churn AS numeric) = 1 
  AND evaluation > 0.8;

-- 10. Math with Modulo: Finding Even Employee IDs
SELECT emp_id, 
       department
FROM employee_hr
WHERE emp_id % 2 = 0;

-- 11. Complex Filtering: Identifying Extreme Burnout
SELECT * 
FROM employee_hr
WHERE average_monthly_hours > 250 
  AND satisfaction < 0.50 
  AND time_spent_company >= 3
  AND promotion = 0
ORDER BY time_spent_company DESC, average_monthly_hours DESC;
-- NOTE: Output is none based on current dataset constraints.

-- 12. Calculated Columns & Multi-Condition Logic: Burnout Risk Score
SELECT emp_id, 
       department,
       (average_monthly_hours * number_of_projects) AS burnout_risk_score
FROM employee_hr
WHERE department IN ('sales', 'technical', 'support')
  AND time_spent_company > 4
  AND (average_monthly_hours * number_of_projects) > 1000
ORDER BY burnout_risk_score DESC;