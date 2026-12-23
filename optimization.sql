USE HEALTHCARE;
SET STATISTICS IO ON;

DROP INDEX IF EXISTS IX_healthcare_admission_date ON healthcare_data;

-- Before a function on the column prevents an index seek
SELECT SUM(Billing_Amount) AS revenue_2023
FROM healthcare_data
WHERE YEAR(Date_of_Admission) = 2023;

-- Covering index for date-based billing queries
CREATE NONCLUSTERED INDEX IX_healthcare_admission_date
ON healthcare_data (Date_of_Admission)
INCLUDE (Billing_Amount);

SELECT SUM(Billing_Amount) AS revenue_2023
FROM healthcare_data
WHERE Date_of_Admission >= '2023-01-01'
  AND Date_of_Admission <  '2024-01-01';
