# Healthcare Data Analysis using SQL

## Project Overview
This project analyzes a real-world healthcare dataset containing ~55,500 patient
records to uncover insights around patient demographics, hospital performance,
billing trends, and treatment outcomes. The goal is to demonstrate SQL skills
across the full spectrum used in a Data Analyst role — from basic filtering to
window functions, CTEs, and analytical reporting.

## Dataset
- **Source:** [Healthcare Dataset – Kaggle](https://www.kaggle.com/datasets/prasad22/healthcare-dataset)
- **Size:** ~55,500 rows
- **Columns:**
  | Column | Description |
  |---|---|
  | Name | Patient name |
  | Age | Patient age |
  | Gender | Male / Female |
  | Blood Type | A+, O-, etc. |
  | Medical Condition | Diagnosis (Diabetes, Cancer, Asthma, etc.) |
  | Date of Admission | Date patient was admitted |
  | Doctor | Attending doctor |
  | Hospital | Hospital name |
  | Insurance Provider | Insurance company |
  | Billing Amount | Total billed amount (USD) |
  | Room Number | Room assigned |
  | Admission Type | Emergency / Elective / Urgent |
  | Discharge Date | Date patient was discharged |
  | Medication | Medication prescribed |
  | Test Results | Normal / Abnormal / Inconclusive |

## Tools Used
- SQL (MySQL / PostgreSQL compatible)
- Concepts covered: Filtering, Aggregation, GROUP BY/HAVING, CASE statements,
  Date functions, Subqueries, CTEs, Window Functions (RANK, ROW_NUMBER, LAG/LEAD,
  NTILE), Views

## Analysis Structure
The analysis is broken into 4 tiers of increasing complexity in `queries.sql`:
1. **Basic** — data exploration and filtering
2. **Intermediate** — aggregation, grouping, trend analysis
3. **Advanced** — window functions, CTEs, subqueries
4. **Expert** — real-world analyst scenarios (views, tiering, performance summaries)

## Key Insights (fill in after running the queries)
- Most common medical condition: Arthiris
- Hospital with highest revenue: Johnson PLC
- Average length of stay: 15
- Highest-billing insurance provider: Cigna
- Gender distribution - 50-50%
- Doctor generating the most revenue overall - Michael Smith
- Peak Admission Month - August-2020 (1014 Admissions)

## How to Run
1. Import `healthcare_dataset.csv` into MySQL/PostgreSQL as a table named `healthcare`.
2. Run the queries in `queries.sql` sequentially — each is commented with what it
   does and why it matters from an analyst's perspective.

## Author
Chirag Ray — Master of Applied Computing student, University of Windsor
Aspiring Data Analyst | SQL | Power BI | Python
