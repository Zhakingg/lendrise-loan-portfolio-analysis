# Lendrise Loan Portfolio 2023–2026 – Synthetic Dataset

> **This is synthetic (made-up) data.** Lendrise is a fictional Nigerian digital lender. No real company, customer or loan is described here. The data was generated to look and behave like a real digital loan book, so it can be used to practise portfolio and credit-risk analysis.

**Period:** loans disbursed 1 January 2023 – 31 December 2026. Status is as at **31 December 2026**, so the latest loans are still Active.
**Currency:** Nigerian naira (₦).

## Files

| File | Rows | One row is… |
|---|---|---|
| `customers.csv` | 20,150 | one customer (with some duplicates) |
| `loans.csv` | 46,523 | one loan (with some duplicates) |
| `repayments.csv` | 69,502 | one payment towards a loan (with some duplicates) |

**How they link:** `customers.customer_id` → `loans.customer_id` (one customer, many loans) · `loans.loan_id` → `repayments.loan_id` (one loan, many payments).

## customers.csv

| Column | Meaning |
|---|---|
| customer_id | Unique customer ID |
| signup_date | Date the customer joined |
| state | State the customer lives in |
| gender | Female / Male |
| age | Age in years |
| employment_type | Salaried, Self-employed, Gig worker, Student, Unemployed |
| signup_channel | How they signed up: App, USSD or Agent |
| monthly_income_ngn | Monthly income the customer declared (₦) |

## loans.csv

| Column | Meaning |
|---|---|
| loan_id | Unique loan ID |
| customer_id | Who took the loan |
| disbursed_date | Date the money was paid out |
| product | Salary Advance, Personal Loan, SME Loan, Buy Now Pay Later |
| amount_ngn | Amount lent (₦) |
| tenor_days | Length of the loan in days |
| monthly_interest_rate | Interest per month (0.05 = 5%) |
| fee_ngn | One-off processing fee (₦) |
| total_due_ngn | Amount + interest + fee that the customer must repay |
| due_date | Date full repayment is due |
| status | Repaid On Time, Repaid Late, Active, Defaulted, Written Off |
| amount_repaid_ngn | Total repaid so far (₦) |
| days_past_due | Days late (0 if on time or still active) |
| fully_repaid_date | Date the loan was fully repaid (blank if not repaid) |
| loan_number | 1 = the customer's first loan, 2 = second, and so on |

**Status meanings:** *Active* = not yet due. *Defaulted* = overdue and unpaid. *Written Off* = more than 180 days overdue and treated as lost.

## repayments.csv

| Column | Meaning |
|---|---|
| payment_id | Unique payment ID |
| loan_id | Which loan the payment was for |
| payment_date | Date of the payment |
| amount_ngn | Amount paid (₦) |
| payment_method | Bank Transfer, Card, USSD, Wallet |

## Data quality issues to find and fix

Like real company data, this dataset is messy on purpose. Find and fix these before you analyse:
- **Duplicates** in all three files (whole rows repeated).
- **Missing values:** gender, age, employment type, sign-up channel and income (customers); interest rate, status, days past due, and repaid date on some repaid loans (loans); payment method (repayments).
- **Inconsistent text:** state names in different cases, with extra spaces or different spellings (e.g. "FCT" vs "Abuja (FCT)", "Lagos State" vs "Lagos"); gender as "F", "male" and so on; product names such as "BNPL" and "personal loan"; payment methods in mixed case.
- **Impossible values:** ages of 0, 7, 150 or 999; incomes of 0; loan amounts that are zero or negative; payments of 0.
