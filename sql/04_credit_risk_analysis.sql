USE LendriseDB;
GO

-- Helper view: one row per loan that has reached its due date
CREATE OR ALTER VIEW dbo.vw_due_loans AS
SELECT l.loan_id, l.product, l.amount_ngn, l.status,
  c.state, c.employment_type, c.signup_channel,
  CASE WHEN c.age IS NULL THEN 'Unknown'
    WHEN c.age <= 24 THEN '18-24'
    WHEN c.age <= 34 THEN '25-34'
    WHEN c.age <= 44 THEN '35-44'
    WHEN c.age <= 54 THEN '45-54'
    ELSE '55+' END AS age_group,
  CASE WHEN c.monthly_income_ngn IS NULL THEN 'Unknown'
    WHEN c.monthly_income_ngn < 100000 THEN '1. Under 100k'
    WHEN c.monthly_income_ngn < 200000 THEN '2. 100k-199k'
    WHEN c.monthly_income_ngn < 300000 THEN '3. 200k-299k'
    ELSE '4. 300k and above' END AS income_band,
  CASE WHEN l.amount_ngn < 100000 THEN '1. Under 100k'
    WHEN l.amount_ngn < 250000 THEN '2. 100k-249k'
    WHEN l.amount_ngn < 500000 THEN '3. 250k-499k'
    WHEN l.amount_ngn < 1000000 THEN '4. 500k-999k'
    ELSE '5. 1m and above' END AS amount_band,
  CASE WHEN l.loan_number = 1 THEN 'First-time' ELSE 'Repeat' END AS borrower_type,
  CASE WHEN l.status = 'Repaid On Time' THEN 1 ELSE 0 END AS is_on_time,
  CASE WHEN l.status = 'Repaid Late' THEN 1 ELSE 0 END AS is_late,
  CASE WHEN l.status IN ('Defaulted', 'Written Off') THEN 1 ELSE 0 END AS is_bad
FROM dbo.loans l
JOIN dbo.customers c ON c.customer_id = l.customer_id
WHERE l.due_date <= '2026-12-31';
GO

-- Q1. Which loan products have the highest default rates?
SELECT product,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY product
ORDER BY default_pct DESC;

-- Q2a. Which customer segments have the highest repayment difficulties? (employment type)
SELECT employment_type,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY employment_type
ORDER BY default_pct DESC;

-- Q2b. Which customer segments have the highest repayment difficulties? (age group)
SELECT age_group,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY age_group
ORDER BY default_pct DESC;

-- Q2c. Which customer segments have the highest repayment difficulties? (income band)
SELECT income_band,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY income_band
ORDER BY default_pct DESC;

-- Q2d. Which customer segments have the highest repayment difficulties? (signup channel)
SELECT signup_channel,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY signup_channel
ORDER BY default_pct DESC;

-- Q3a. Which states contribute the most to outstanding loan balances?
-- Outstanding = Active + Defaulted. Written-off balances are shown separately.
SELECT c.state,
  SUM(CASE WHEN l.status IN ('Active', 'Defaulted') THEN l.total_due_ngn - l.amount_repaid_ngn ELSE 0 END) AS outstanding,
  SUM(CASE WHEN l.status = 'Defaulted' THEN l.total_due_ngn - l.amount_repaid_ngn ELSE 0 END) AS of_which_overdue,
  SUM(CASE WHEN l.status = 'Written Off' THEN l.total_due_ngn - l.amount_repaid_ngn ELSE 0 END) AS written_off
FROM dbo.loans l
JOIN dbo.customers c ON c.customer_id = l.customer_id
GROUP BY c.state
ORDER BY outstanding DESC;

-- Q3b. Default rate by state (supports the geographical question in the report)
SELECT state,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY state
ORDER BY default_pct DESC;

-- Q4a. What is the relationship between loan amount and repayment performance?
SELECT amount_band,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY amount_band
ORDER BY amount_band;

-- Q4b. Same question within each product, so product mix does not distort it
SELECT product, amount_band,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY product, amount_band
ORDER BY product, amount_band;

-- Q5a. Are repeat borrowers more or less likely to repay on time than first-time borrowers?
SELECT borrower_type,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY borrower_type
ORDER BY default_pct DESC;

-- Q5b. Same question within each product
SELECT product, borrower_type,
  COUNT(*) AS loans_due,
  SUM(is_bad) AS defaulted_or_written_off,
  CAST(100.0 * SUM(is_on_time) / COUNT(*) AS decimal(5,2)) AS on_time_pct,
  CAST(100.0 * SUM(is_late) / COUNT(*) AS decimal(5,2)) AS late_pct,
  CAST(100.0 * SUM(is_bad) / COUNT(*) AS decimal(5,2)) AS default_pct
FROM dbo.vw_due_loans
GROUP BY product, borrower_type
ORDER BY product, borrower_type;