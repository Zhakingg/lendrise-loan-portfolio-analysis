USE LendriseDB;
GO
-- Q1. How many loans were disbursed between 2023 and 2026?
-- Q2. What is the total value of loans disbursed?
-- Q4. What is the average loan amount?
SELECT COUNT(*) AS total_loans,
  SUM(amount_ngn) AS total_disbursed,
  CAST(AVG(amount_ngn) AS decimal(18,2)) AS avg_loan
FROM dbo.loans
WHERE disbursed_date >= '2023-01-01' AND disbursed_date < '2027-01-01';

-- Q3. Which loan products account for the highest disbursement value?
SELECT product,
  COUNT(*) AS loans,
  SUM(amount_ngn) AS total_disbursed,
  CAST(AVG(amount_ngn) AS decimal(18,2)) AS avg_loan,
  CAST(100.0 * SUM(amount_ngn) / SUM(SUM(amount_ngn)) OVER () AS decimal(5,2)) AS pct_of_value
FROM dbo.loans
GROUP BY product
ORDER BY total_disbursed DESC;


-- Q5. How has loan disbursement changed year by year?
WITH y AS (
  SELECT YEAR(disbursed_date) AS yr,
    COUNT(*) AS loans,
    SUM(amount_ngn) AS disbursed
  FROM dbo.loans
  GROUP BY YEAR(disbursed_date)
)
SELECT yr, loans, disbursed,
  CAST(100.0 * (disbursed - LAG(disbursed) OVER (ORDER BY yr))
    / LAG(disbursed) OVER (ORDER BY yr) AS decimal(6,2)) AS growth_pct
FROM y
ORDER BY yr;

-- Q6. Which customer segments receive the highest loan amounts?
SELECT c.employment_type,
  COUNT(*) AS loans,
  SUM(l.amount_ngn) AS disbursed,
  CAST(AVG(l.amount_ngn) AS decimal(18,2)) AS avg_loan
FROM dbo.loans l
JOIN dbo.customers c ON c.customer_id = l.customer_id
GROUP BY c.employment_type
ORDER BY disbursed DESC;