USE HEALTHCARE;
GO

-- 1. Hospital summary for a date range
CREATE OR ALTER PROCEDURE usp_HospitalSummary
    @StartDate DATE,
    @EndDate   DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate > @EndDate
        THROW 50001, 'Start date must be on or before end date.', 1;

    SELECT Hospital,
           COUNT(*) AS admissions,
           ROUND(SUM(Billing_Amount), 2) AS total_billing,
           ROUND(AVG(DATEDIFF(DAY, Date_of_Admission, Discharge_Date) * 1.0), 1) AS avg_stay_days
    FROM healthcare_data
    WHERE Date_of_Admission BETWEEN @StartDate AND @EndDate
    GROUP BY Hospital
    ORDER BY total_billing DESC;
END;
GO

-- 2. Top N bills for a medical condition
CREATE OR ALTER PROCEDURE usp_TopBillsByCondition
    @Condition NVARCHAR(50),
    @TopN      INT = 3
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@TopN) Name, Hospital, Date_of_Admission, Billing_Amount
    FROM healthcare_data
    WHERE Medical_Condition = @Condition
    ORDER BY Billing_Amount DESC;
END;
GO

-- 3. Monthly billing and month-over-month growth
CREATE OR ALTER PROCEDURE usp_MonthlyBillingTrend
    @Year INT
AS
BEGIN
    SET NOCOUNT ON;

    WITH monthly AS (
        SELECT MONTH(Date_of_Admission) AS month_no,
               SUM(Billing_Amount) AS total_billing
        FROM healthcare_data
        WHERE Date_of_Admission >= DATEFROMPARTS(@Year, 1, 1)
          AND Date_of_Admission <  DATEFROMPARTS(@Year + 1, 1, 1)
        GROUP BY MONTH(Date_of_Admission)
    )
    SELECT month_no,
           total_billing,
           ROUND(100.0 * (total_billing - LAG(total_billing) OVER (ORDER BY month_no))
                 / NULLIF(LAG(total_billing) OVER (ORDER BY month_no), 0), 1) AS growth_pct
    FROM monthly
    ORDER BY month_no;
END;
GO

-- Testing
EXEC usp_HospitalSummary @StartDate = '2023-01-01', @EndDate = '2023-12-31';
EXEC usp_TopBillsByCondition @Condition = 'Cancer', @TopN = 5;
EXEC usp_MonthlyBillingTrend @Year = 2023;
