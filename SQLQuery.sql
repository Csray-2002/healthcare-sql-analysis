
use HEALTHCARE
--basic 
select * from healthcare_data
--count the total patient
select count(*) as total_patients from healthcare_data
-- distinct medical condition 
select distinct(medical_condition) from healthcare_data

-- find the patient whose admission type is emergency
select name, age, hospital, admission_type from healthcare_data where 
Admission_Type = 'Emergency'

-- give the average, maximum, minimum billing amount 
select ROUND(AVG(billing_amount),2) as average_billing,
Round(MAX(billing_amount),2) as max_biling, 
round(min(billing_amount),2) as min_biling from healthcare_data

--gender count
select gender, count(*) as patient_count,
ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 1) AS pct_of_total
from healthcare_data
group by Gender

-- find patient who is senior citizen
select name, age, Medical_Condition from healthcare_data
where age>60 order by age desc
-- give the insurance provider name who is providing the insurance
select distinct(Insurance_Provider) from healthcare_data


-- find avg billing amount among each medical condition
select Medical_Condition,round(avg(Billing_Amount),2) as billing_avg
from healthcare_data
group by Medical_Condition
order by billing_avg desc

-- most common medical condition
SELECT TOP 1 Medical_Condition, COUNT(*) AS total_cases
FROM healthcare_data
GROUP BY Medical_Condition
ORDER BY total_cases DESC;


-- hospital with total revenue
SELECT TOP 1 Hospital, ROUND(SUM(Billing_Amount), 2) AS total_revenue
FROM healthcare_data
GROUP BY Hospital
ORDER BY total_revenue DESC;

-- find the top 5 doctors who trated maximum patient 
SELECT top 5 Doctor, COUNT(*) AS patients_treated
FROM healthcare_data
GROUP BY Doctor
ORDER BY patients_treated DESC

-- find the admission of patient with each hospital
select Hospital, count(*) as total_admission
from healthcare_data
group by Hospital
order by total_admission desc


-- find avg length of the stay of each medical_condition
select Medical_Condition, ROUND(AVG(DATEDIFF(DAY, Discharge_Date, Date_of_Admission)), 1) 
AS avg_stay_days 
from healthcare_data
group by Medical_Condition
order by avg_stay_days desc

-- insurance company have the highest total revenue 
select Insurance_Provider, round(sum(billing_amount),2) as billing_amount from healthcare_data
group by Insurance_Provider
order by billing_amount desc

-- monthly asmission trend; i.e count of admission per month
SELECT
    FORMAT(Date_of_Admission, 'yyyy-MM') AS admission_month,
    COUNT(*) AS total_admissions
FROM healthcare_data
GROUP BY FORMAT(Date_of_Admission, 'yyyy-MM')
ORDER BY admission_month;

-- peak admission month
SELECT TOP 1 CONVERT(varchar(7), Date_of_Admission, 120) AS month, 
COUNT(*) AS admissions
FROM healthcare_data
GROUP BY CONVERT(varchar(7), Date_of_Admission, 120)
ORDER BY admissions DESC;


-- partition  the patient into the age group by giving the tag 
select 
case
    when Age between 0 and 18 then '0-18'
    when Age between 19 and 35 then '19-35'
    when age between 36 and 60 then '36-45'
    else '60+'
end as age_group, 
    count(*) as count_of_patient
    from healthcare_data
    group by case
    when Age between 0 and 18 then '0-18'
    when Age between 19 and 35 then '19-35'
    when age between 36 and 60 then '36-45'
    else '60+'
end
    order by age_group




-- rank each doctor within the hospital by total biling 
select Hospital, Doctor, sum(Billing_Amount) as total_billing_amount,
rank() over(partition by doctor order by sum(Billing_Amount)) as rn
from healthcare_data
GROUP BY Hospital, Doctor



-- Flag whether each patient's length of stay is above the overall average
select
name, DATEDIFF(day, Discharge_Date, Date_of_Admission) as stay_days,
case 
    when DATEDIFF(day, Discharge_Date, Date_of_Admission) > 
    (select (avg(DATEDIFF(day, Discharge_Date, Date_of_Admission)))
    from healthcare_data)
    then 'above average'
    else 'average'
    end as stay_flag
from healthcare_data


-- Top 3 highest-billed patients per medical condition
with patient_ranked as (
select name, Medical_Condition, Billing_Amount,
ROW_NUMBER() over (partition by medical_condition order by billing_amount desc) as rn
from healthcare_data
)
select name, medical_condition, billing_amount 
from patient_ranked
where rn <=3

-- find the running total of billing amount over time, order by admission date
select
Date_of_Admission, Billing_Amount,
sum(billing_amount) over (order by date_of_admission) as running_total_bill
from healthcare_data
order by date_of_admission


-- comparing each patient billing to the previous admission to the hospital
select name,
Billing_Amount, Hospital, Date_of_Admission,
LAG(billing_amount) over (partition by hospital order by date_of_admission) as prev
from healthcare_data


--find the patient whose billing amount is above 90percentile
with ranked as (
select 
name, Billing_Amount, PERCENT_RANK() over (order by billing_amount) as prcnt_rnk 
from healthcare_data)
select name, billing_amount, prcnt_rnk from ranked where prcnt_rnk > 0.90
order by billing_amount desc


--creating view for summarizing the hospital performance
CREATE or alter view hospital_performance_summary AS
SELECT
    Hospital,
    COUNT(*) AS total_patients,
    ROUND(AVG(Billing_Amount), 2) AS avg_billing,
    ROUND(AVG(DATEDIFF(day,Date_of_Admission, Discharge_Date )), 1) AS avg_stay_days
FROM healthcare_data
GROUP BY Hospital;

SELECT * FROM hospital_performance_summary ORDER BY avg_billing DESC;



--month-over-month revenue 
WITH monthly_revenue AS (
    SELECT
        CONVERT(varchar(7), Date_of_Admission, 120) AS month,
        SUM(Billing_Amount) AS total_revenue
    FROM healthcare_data
    GROUP BY CONVERT(varchar(7), Date_of_Admission, 120)
),
with_lag AS (
    SELECT
        month,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY month) AS prev_month_revenue
    FROM monthly_revenue
)
SELECT
    month,
    total_revenue,
    prev_month_revenue,
    ROUND(100.0 * (total_revenue - prev_month_revenue) / prev_month_revenue, 1) 
    AS mom_growth_pct
FROM with_lag
ORDER BY month;

-- doctor with highest revenue 
SELECT TOP 1 Doctor, ROUND(SUM(Billing_Amount), 2) AS total_revenue
FROM healthcare_data
GROUP BY Doctor
ORDER BY total_revenue DESC;

-- find doctor with the highest billing in each hospital
with doctor_billing as (
select Hospital, Doctor,
round(sum(Billing_Amount),2) as total_billing,
row_number() over (partition by hospital order by sum(billing_amount)) as rn
from healthcare_data
group by Hospital, Doctor
)
select Hospital, Doctor, total_billing from doctor_billing
where rn = 1
order by total_billing desc



--staging the data
select *,
ROW_NUMBER() over (order by name, date_of_admission) as admission_id,
DENSE_RANK() over (order by name, age, gender, blood_type) as patient_id
into staging
from healthcare_data


SELECT DISTINCT
    patient_id,
    Name,
    Age,
    Gender,
    Blood_Type
INTO patients
FROM staging;

ALTER TABLE patients ALTER COLUMN patient_id INT NOT NULL;
ALTER TABLE patients ADD PRIMARY KEY (patient_id);

SELECT
    admission_id,
    patient_id,
    Doctor,
    Hospital,
    Date_of_Admission,
    Discharge_Date,
    Admission_Type,
    Room_Number,
    Medical_Condition,
    Medication,
    Test_Results
INTO admissions
FROM staging;
ALTER TABLE admissions ALTER COLUMN admission_id INT NOT NULL;
ALTER TABLE admissions ADD PRIMARY KEY (admission_id);
ALTER TABLE admissions ALTER COLUMN patient_id INT NOT NULL;
ALTER TABLE admissions ADD FOREIGN KEY (patient_id) REFERENCES patients(patient_id);


SELECT
    admission_id,
    Insurance_Provider,
    Billing_Amount
INTO billing
FROM staging;
ALTER TABLE billing ALTER COLUMN admission_id INT NOT NULL;
ALTER TABLE billing ADD PRIMARY KEY (admission_id);
ALTER TABLE billing ADD FOREIGN KEY (admission_id) REFERENCES admissions(admission_id);

drop table staging
-- gather the patient in which hospital they have treated as well s the billing amount
SELECT
    p.Name,
    p.Age,
    p.Gender,
    a.Hospital,
    a.Doctor,
    a.Medical_Condition,
    a.Date_of_Admission,
    a.Discharge_Date,
    b.Insurance_Provider,
    b.Billing_Amount
FROM patients p
JOIN admissions a ON p.patient_id = a.patient_id
JOIN billing b ON a.admission_id = b.admission_id;


-- find the patient who have admitted more than once
select
    p.patient_id,
    p.Name,
    COUNT(a.admission_id) AS total_admissions
FROM patients p
JOIN admissions a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.Name
HAVING COUNT(a.admission_id) > 1
ORDER BY total_admissions DESC;

--find the patient with no billing record using the left join
SELECT
    p.Name,
    a.admission_id,
    b.Billing_Amount
FROM patients p
LEFT JOIN admissions a ON p.patient_id = a.patient_id
LEFT JOIN billing b ON a.admission_id = b.admission_id
WHERE b.Billing_Amount IS NULL;