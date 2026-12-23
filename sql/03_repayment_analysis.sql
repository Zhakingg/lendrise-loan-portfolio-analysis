USE LendriseDB;

-- Q1. What is the total amount repaid?
-- Taken from loans because 31 payments in repayments have a zero value.
-- Includes 44 payments dated 1 January 2027 (NGN 3,389,157).
SELECT SUM(amount_repaid_ngn) AS total_repaid,
  SUM(total_due_ngn) AS total_due,
  CAST(100.0 * SUM(amount_repaid_ngn) / SUM(total_due_ngn) AS decimal(5,2)) AS pct_collected_so_far
FROM dbo.loans;

-- Q2. What proportion of loans that have reached their due date were repaid on time?
SELECT COUNT(*) AS loans_due,
  SUM(CASE WHEN status = 'Repaid On Time' THEN 1 ELSE 0 END) AS repaid_on_time,
  CAST(100.0 * SUM(CASE WHEN status = 'Repaid On Time' THEN 1 ELSE 0 END)
    / COUNT(*) AS decimal(5,2)) AS on_time_pct
FROM dbo.loans
WHERE due_date <= '2026-12-31';

-- Q3. How many loans were repaid late?
SELECT COUNT(*) AS repaid_late,
  CAST(AVG(1.0 * days_past_due) AS decimal(6,1)) AS avg_days_late,
  MAX(days_past_due) AS max_days_late
FROM dbo.loans
WHERE status = 'Repaid Late';

-- Q4. How many loans are currently active?
SELECT COUNT(*) AS active_loans,
  SUM(total_due_ngn - amount_repaid_ngn) AS balance_not_yet_due
FROM dbo.loans
WHERE status = 'Active';

-- Q5. How many loans are defaulted or written off?
SELECT status, COUNT(*) AS loans,
  SUM(total_due_ngn - amount_repaid_ngn) AS unpaid_balance
FROM dbo.loans
WHERE status IN ('Defaulted', 'Written Off')
GROUP BY status;

-- Q6. Which repayment methods are most frequently used?
-- Excludes zero-value payments and payments after the status date.
SELECT payment_method,
  COUNT(*) AS payments,
  SUM(amount_ngn) AS total_paid,
  CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS decimal(5,2)) AS pct_of_payments
FROM dbo.repayments
WHERE amount_ngn > 0 AND payment_date <= '2026-12-31'
GROUP BY payment_method
ORDER BY payments DESC;