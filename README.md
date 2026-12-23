# Healthcare Admissions Analysis (SQL Server)

SQL and Python practice project on 54,860 patient admission records.

**Data note:** this [Kaggle dataset](https://www.kaggle.com/datasets/prasad22/healthcare-dataset) appears to be synthetic. The results show the analysis method, not real hospital performance.

## Tools
Python (pandas), Microsoft SQL Server (T-SQL)

## What I did
- Cleaned data: columns names, text, dates, duplicates and erroneous bill amounts.
- Annotated the data: admissions, bills and LOS analysis using aggregations, CASE, subqueries, CTE, window functions (RANK, DENSE_RANK, ROW_NUMBER, PERCENT_RANK, LAG) and a view.
- Decomposed the flat table to create patients, admissions and bills tables using primary and foreign keys.
- Created parameterized stored procedures for generating hospital statistics, top bills per condition and monthwise bills.
- Created an indexing code that compares a non-sargable filter with a range filter on the date column.

## Findings
| Measure | Result |
|---|---|
| Average billing per admission | $25,595 |
| Average length of stay | 15.5 days |
| Average billing across medical conditions | $25,206 to $25,859 |
| Average stay across medical conditions | 15.4 to 15.7 days |

Billing and stay differ very little between conditions, so this data does not support targeting one condition for cost reduction.

## How to run
1. Run `data_cleaning.ipynb`, or use the cleaned `healthcare_dataset.csv`.
2. In SQL Server, create a database named `HEALTHCARE` and import the CSV as `healthcare_data`.
3. Run `queries.sql` from top to bottom on a fresh database.
4. Run `stored_procedures.sql` to create and test the procedures.
5. Run `optimization.sql` and compare logical reads in the Messages tab.
