# Lendrise Loan Portfolio Analysis (2023–2026)

An end-to-end data analysis of a Nigerian digital lender's loan book, covering data cleaning in **Excel Power Query**, business questions in **SQL Server**, an interactive **Power BI** dashboard, and a report with recommendations.

*MT-X Data, Data Analytics Internship, Project 01. Lendrise is a fictional company and all data is synthetic.*

![Executive Overview dashboard](images/dashboard/01_executive_overview.png)

## Contents

- [The problem](#the-problem)
- [Key findings](#key-findings)
- [Recommendations](#recommendations)
- [Dashboard](#dashboard)
- [Data](#data)
- [Data cleaning in Excel](#data-cleaning-in-excel)
- [SQL analysis](#sql-analysis)
- [How the rates are defined](#how-the-rates-are-defined)
- [Repository structure](#repository-structure)
- [How to use this project](#how-to-use-this-project)
- [Limitations](#limitations)

## The problem

Lendrise offers four loan products: Salary Advance, Personal Loan, SME Loan and Buy Now Pay Later. Management wants to know how the portfolio is performing, where the credit risk sits, and what to do about it.

## Key findings

| Measure | Result |
| --- | --- |
| Total disbursed | ₦15.38bn across 46,173 loans |
| Loans due that were repaid on time | 86.30% |
| Default rate | 7.70% |
| Outstanding balance | ₦1.07bn |
| Written-off balance | ₦879.82m |

1. **Growth has slowed.** Lending grew 36.34% in 2024, then 2.25% in 2025 and 1.79% in 2026.
2. **SME Loans bring the most value and the most risk.** They make up 31.97% of the amount lent and have the highest default rate, 10.37%.
3. **Salary Advance repays best,** with 90.79% repaid on time and a 5.29% default rate.
4. **First-time borrowers are the clearest risk.** They default at 11.59%, against 5.11% for repeat borrowers.
5. **Unemployed customers and students struggle most,** with default rates of 18.22% and 14.55%.
6. **Lagos has the largest outstanding balance** (₦321.26m), but Oyo has the highest default rate (8.84%).

## Recommendations

- Check first-time borrowers more carefully, especially students and unemployed customers.
- Raise loan limits gradually, after customers have repaid earlier loans on time.
- Review how SME Loans are approved, and tighten Buy Now Pay Later for new customers.
- Contact customers as soon as a payment is missed. Late payers in this data settled within 89 days.
- Make product, status and repayment date compulsory fields when loans are recorded.

The full explanation is in the [business insights and recommendations report](report/Lendrise_Business_Insights_and_Recommendations.pdf).

## Dashboard

The dashboard has four pages, with slicers for year, product, state and loan status. Open [`Lendrise_Dashboard.pbix`](powerbi/Lendrise_Dashboard.pbix) in Power BI Desktop to explore it.

**Loan Portfolio Performance**

![Loan Portfolio Performance page](images/dashboard/02_loan_portfolio_performance.png)

**Customer Analysis**

![Customer Analysis page](images/dashboard/03_customer_analysis.png)

**Credit Risk and Repayment**

![Credit Risk and Repayment page](images/dashboard/04_credit_risk_and_repayment.png)

## Data

| File | Raw rows | Rows removed | Clean rows | One row is |
| --- | ---: | ---: | ---: | --- |
| customers | 20,150 | 150 | 20,000 | One customer |
| loans | 46,523 | 350 | 46,173 | One loan |
| repayments | 69,502 | 400 | 69,102 | One payment |

One customer can have many loans, and one loan can have many payments. Column meanings are in the [data dictionary](data/raw/DATA_DICTIONARY.md).

## Data cleaning in Excel

I cleaned the files in Power Query, so every step is recorded and can be repeated. The original files were not changed. Each issue, decision and row count is in the [data profiling and cleaning report](report/Lendrise_Data_Profiling_and_Cleaning_Report.docx).

| Problem | What I did |
| --- | --- |
| Duplicate rows and repeated IDs | Removed 900 rows, keeping the most complete copy of each ID |
| Different spellings of states, gender and payment methods | Standardised to one spelling each |
| Impossible ages and zero incomes | Left blank and flagged, not guessed |
| Missing categories | Labelled "Unknown" |
| Wrong or inconsistent product names | Set from the interest rate, because each product has one fixed rate |
| Zero or negative loan amounts | Recalculated from total due, fee, rate and tenor (59 loans) |
| Missing status, repaid date or days past due | Worked out from dates and payments |
| Zero payments, and payments after 31 December 2026 | Kept and flagged |

**The most important fix was the product name.** Some loans had a product name that didn't match their interest rate, so correcting the spelling alone would have put them under the wrong product.

![Power Query formula that sets the product from the interest rate](images/cleaning/14_loans_product_clean.png)

<details>
<summary><b>Customers: cleaning steps (7 screenshots)</b></summary>

**1. Turn blank cells into null**

![Replace blanks with null](images/cleaning/01_customers_blanks_to_null.png)

**2. Standardise gender**

![Gender formula](images/cleaning/02_customers_gender_clean.png)

**3. Flag missing and impossible ages**

![Age flag formula](images/cleaning/03_customers_age_flag.png)

**4. Flag missing and zero incomes**

![Income flag formula](images/cleaning/04_customers_income_flag.png)

**5. Check the new columns**

![Cleaned customer columns](images/cleaning/05_customers_cleaned_columns.png)

**6. Label missing employment types as Unknown**

![Employment type replacement](images/cleaning/06_customers_employment_type_unknown.png)

**7. Label missing signup channels as Unknown**

![Signup channel replacement](images/cleaning/07_customers_signup_channel_unknown.png)

</details>

<details>
<summary><b>Repayments: cleaning steps (3 screenshots)</b></summary>

**1. Score each row, so the best copy of a repeated payment is kept**

![Row score formula](images/cleaning/08_repayments_row_score.png)

**2. Standardise payment methods**

![Payment method formula](images/cleaning/09_repayments_payment_method_clean.png)

**3. Flag payments made after the reporting period**

![Date flag formula](images/cleaning/10_repayments_date_flag.png)

</details>

<details>
<summary><b>Loans: cleaning steps (9 more screenshots)</b></summary>

**1. Turn blank cells into null**

![Replace blanks with null](images/cleaning/11_loans_blanks_to_null.png)

**2. Find the last payment date for each loan**

![Group by loan ID](images/cleaning/12_loans_last_payment_group_by.png)

**3. Merge the last payment date into loans**

46,172 of 46,173 loans matched. The other loan was never repaid at all, so it has no payments.

![Merge queries](images/cleaning/13_loans_merge_last_payment.png)

**4. Recalculate zero and negative amounts**

![Amount formula](images/cleaning/15_loans_amount_clean.png)

**5. Flag the recalculated amounts**

![Amount flag formula](images/cleaning/16_loans_amount_flag.png)

**6. Fill in missing repaid dates**

![Repaid date formula](images/cleaning/17_loans_repaid_date_clean.png)

**7. Fill in missing statuses**

![Status formula](images/cleaning/18_loans_status_clean.png)

**8. Fill in missing days past due**

![Days past due formula](images/cleaning/19_loans_days_past_due_clean.png)

**9. Check the total amount lent (₦15,375,967,000)**

![Total amount check](images/cleaning/20_loans_total_amount_check.png)

</details>

## SQL analysis

I loaded the cleaned files into SQL Server, added primary and foreign keys, and checked the row counts and totals before answering the questions. Open each section to see the query and its result.

![Keys and import check](images/sql/00b_keys_and_import_check.png)

<details>
<summary><b>Choosing data types during the import (repayments)</b></summary>

![Import column types](images/sql/00a_import_column_types.png)

</details>

### 1. Customer analysis

Script: [`01_customer_analysis.sql`](sql/01_customer_analysis.sql)

| Question | Answer |
| --- | --- |
| How many unique customers are there? | 20,000 |
| Which states have the most customers? | Lagos 6,111, FCT 2,384, Rivers 1,429 |
| Which employment type is largest? | Salaried, 8,378 (41.89%) |
| Which signup channel attracts the most customers? | App, 13,562 (67.81%) |
| What is the largest age group? | 25–34, 8,905 (44.53%) |

<details>
<summary><b>See the queries and results</b></summary>

**Q1. How many unique customers does Lendrise have?**

![Total customers](images/sql/01_customers_q1_total_customers.png)

**Q2. Which states have the highest number of customers?**

![Customers by state](images/sql/01_customers_q2_by_state.png)

**Q3. Which employment categories account for the largest customer base?**

![Customers by employment type](images/sql/01_customers_q3_by_employment.png)

**Q4. Which signup channel attracts the most customers?**

![Customers by signup channel](images/sql/01_customers_q4_by_signup_channel.png)

**Q5. What is the distribution of customers by age group?**

![Customers by age group](images/sql/01_customers_q5_by_age_group.png)

</details>

### 2. Loan portfolio analysis

Script: [`02_loan_portfolio_analysis.sql`](sql/02_loan_portfolio_analysis.sql)

| Question | Answer |
| --- | --- |
| How many loans were disbursed? | 46,173 |
| What is the total value? | ₦15,375,967,000 |
| Which products have the highest value? | SME Loan ₦4.92bn, Personal Loan ₦4.43bn |
| What is the average loan? | ₦333,007.75 |
| How has lending changed each year? | +36.34% in 2024, +2.25% in 2025, +1.79% in 2026 |
| Which segment receives the most? | Self-employed customers, ₦7.25bn |

<details>
<summary><b>See the queries and results</b></summary>

**Q1, Q2 and Q4. Number of loans, total value and average loan**

![Loan totals and average](images/sql/02_loans_q1_q2_q4_totals_and_average.png)

**Q3. Which loan products account for the highest disbursement value?**

![Value by product](images/sql/02_loans_q3_value_by_product.png)

**Q5. How has loan disbursement changed year by year?**

![Yearly growth](images/sql/02_loans_q5_yearly_growth.png)

**Q6. Which customer segments receive the highest loan amounts?**

![Loans by customer segment](images/sql/02_loans_q6_by_customer_segment.png)

</details>

### 3. Repayment analysis

Script: [`03_repayment_analysis.sql`](sql/03_repayment_analysis.sql)

| Question | Answer |
| --- | --- |
| What is the total repaid? | ₦15,746,249,083, including interest and fees |
| What share of due loans was repaid on time? | 86.30% (37,643 of 43,617) |
| How many loans were repaid late? | 2,615, by 46.3 days on average |
| How many loans are active? | 2,556 |
| How many are defaulted or written off? | 356 defaulted, 3,003 written off |
| Which payment method is used most? | Bank Transfer, 30,696 payments (44.47%) |

<details>
<summary><b>See the queries and results</b></summary>

**Q1. What is the total amount repaid?**

![Total repaid](images/sql/03_repayment_q1_total_repaid.png)

**Q2. What proportion of loans that have reached their due date were repaid on time?**

![On-time rate](images/sql/03_repayment_q2_on_time_rate.png)

**Q3. How many loans were repaid late?**

![Repaid late](images/sql/03_repayment_q3_repaid_late.png)

**Q4. How many loans are currently active?**

![Active loans](images/sql/03_repayment_q4_active_loans.png)

**Q5. How many loans are defaulted or written off?**

![Defaulted and written off](images/sql/03_repayment_q5_defaulted_written_off.png)

**Q6. Which repayment methods are most frequently used?**

![Payment methods](images/sql/03_repayment_q6_payment_methods.png)

</details>

### 4. Credit-risk analysis

Script: [`04_credit_risk_analysis.sql`](sql/04_credit_risk_analysis.sql)

| Question | Answer |
| --- | --- |
| Which products have the highest default rates? | SME Loan 10.37%, Buy Now Pay Later 9.72% |
| Which segments have the most difficulty? | Unemployed 18.22%, students 14.55%, income under ₦100k 12.86% |
| Which states owe the most? | Lagos ₦321.26m, FCT ₦110.30m, Rivers ₦88.48m |
| Does loan size affect repayment? | Loans under ₦100k default most (13.19%), ₦250k–₦499k least (5.52%) |
| Do repeat borrowers repay better? | Yes. 91.02% on time, against 79.22% for first-time borrowers |

<details>
<summary><b>See the queries and results</b></summary>

**Q1. Which loan products have the highest default rates?**

![Default rate by product](images/sql/04_risk_q1_default_by_product.png)

**Q2a. Repayment difficulty by employment type**

![Risk by employment type](images/sql/04_risk_q2a_by_employment.png)

**Q2b. Repayment difficulty by age group**

![Risk by age group](images/sql/04_risk_q2b_by_age_group.png)

**Q2c. Repayment difficulty by income**

![Risk by income](images/sql/04_risk_q2c_by_income.png)

**Q2d. Repayment difficulty by signup channel**

![Risk by signup channel](images/sql/04_risk_q2d_by_signup_channel.png)

**Q3a. Which states contribute the most to outstanding loan balances?**

![Outstanding balance by state](images/sql/04_risk_q3a_outstanding_by_state.png)

**Q3b. Default rate by state**

![Default rate by state](images/sql/04_risk_q3b_default_by_state.png)

**Q4a. What is the relationship between loan amount and repayment performance?**

![Risk by loan amount](images/sql/04_risk_q4a_by_loan_amount.png)

**Q4b. The same question within each product**

![Risk by loan amount and product](images/sql/04_risk_q4b_by_amount_and_product.png)

**Q5a. Are repeat borrowers more or less likely to repay on time than first-time borrowers?**

![First-time and repeat borrowers](images/sql/04_risk_q5a_first_time_vs_repeat.png)

**Q5b. The same question within each product**

![Borrower type by product](images/sql/04_risk_q5b_borrower_type_by_product.png)

</details>

## How the rates are defined

All rates use the **43,617 loans due by 31 December 2026**. Loans that aren't due yet are left out, because those customers still have time to pay.

| Measure | Definition |
| --- | --- |
| On-time rate | Loans repaid on time ÷ loans due |
| Default rate | Defaulted and written-off loans ÷ loans due |
| Outstanding balance | Total due less amount repaid, for Active and Defaulted loans |

## Repository structure

```
lendrise-loan-portfolio-analysis/
├── data/
│   ├── raw/          Original CSV files and data dictionary
│   └── cleaned/      Cleaned CSV files used for the analysis
├── images/
│   ├── cleaning/     Power Query screenshots
│   ├── dashboard/    Power BI page screenshots
│   └── sql/          SQL queries and results
├── powerbi/          Power BI dashboard (.pbix)
├── report/           Business insights report (PDF) and data cleaning report (Word)
├── sql/              SQL scripts, one per section
└── README.md
```

## How to use this project

1. **Dashboard:** open the `.pbix` file in Power BI Desktop. The data is already loaded, so you don't need SQL Server to view it.
2. **SQL:** create a database called `LendriseDB` and import the three files in `data/cleaned` as `customers`, `loans` and `repayments`. Add the keys at the top of script 01, then run the queries in order. In script 04, create the view first.

## Limitations

- The data is synthetic, so the results don't describe a real company.
- The analysis shows which groups default more, not why.
- Some loans due in the last three months of 2026 may still be repaid late.
- Total repaid includes 44 payments dated 1 January 2027, worth ₦3,389,157.

## Author

**Joshua Akhigbe Adomokhai**, Data Analyst

[LinkedIn](https://www.linkedin.com/in/joshua-akhigbe-733400284/) · [GitHub](https://github.com/Zhakingg)
