CREATE DATABASE LendriseDB;
GO

USE LendriseDB;
GO

-- Import the three cleaned CSV files as customers, loans and repayments before running the rest.

ALTER TABLE dbo.customers  ADD CONSTRAINT PK_customers  PRIMARY KEY (customer_id);
ALTER TABLE dbo.loans      ADD CONSTRAINT PK_loans      PRIMARY KEY (loan_id);
ALTER TABLE dbo.repayments ADD CONSTRAINT PK_repayments PRIMARY KEY (payment_id);
GO
ALTER TABLE dbo.loans ADD CONSTRAINT FK_loans_customers
  FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id);
ALTER TABLE dbo.repayments ADD CONSTRAINT FK_repayments_loans
  FOREIGN KEY (loan_id) REFERENCES dbo.loans(loan_id);

SELECT
  (SELECT COUNT(*) FROM dbo.customers)  AS customers,
  (SELECT COUNT(*) FROM dbo.loans)      AS loans,
  (SELECT COUNT(*) FROM dbo.repayments) AS repayments,
  (SELECT SUM(amount_ngn) FROM dbo.loans) AS total_lent,
  (SELECT COUNT(*) FROM dbo.loans WHERE fully_repaid_date IS NULL) AS not_fully_repaid,
  (SELECT COUNT(*) FROM dbo.loans WHERE due_date <= '2026-12-31')  AS loans_due;

-- Q1. How many unique customers does Lendrise have?
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM dbo.customers;

-- Q2. Which states have the highest number of customers?
SELECT state, COUNT(*) AS customers,
  CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS decimal(5,2)) AS pct
FROM dbo.customers
GROUP BY state
ORDER BY customers DESC;


-- Q3. Which employment categories account for the largest customer base?
SELECT employment_type, COUNT(*) AS customers,
  CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS decimal(5,2)) AS pct
FROM dbo.customers
GROUP BY employment_type
ORDER BY customers DESC;


-- Q4. Which signup channel attracts the most customers?
SELECT signup_channel, COUNT(*) AS customers,
  CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS decimal(5,2)) AS pct
FROM dbo.customers
GROUP BY signup_channel
ORDER BY customers DESC;


-- Q5. What is the distribution of customers by age group?
WITH a AS (
  SELECT CASE
    WHEN age IS NULL THEN 'Unknown'
    WHEN age <= 24 THEN '18-24'
    WHEN age <= 34 THEN '25-34'
    WHEN age <= 44 THEN '35-44'
    WHEN age <= 54 THEN '45-54'
    ELSE '55+' END AS age_group
  FROM dbo.customers
)
SELECT age_group, COUNT(*) AS customers,
  CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS decimal(5,2)) AS pct
FROM a
GROUP BY age_group
ORDER BY age_group;