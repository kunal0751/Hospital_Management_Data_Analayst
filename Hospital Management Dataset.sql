CREATE TABLE appointments (
    appointment_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    doctor_id VARCHAR(10),
    appointment_date DATE,
    appointment_time TIME,
    reason_for_visit VARCHAR(50),
    status VARCHAR(20)
);

CREATE TABLE billing (
    bill_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    treatment VARCHAR(10),
    bill_date DATE,
    amount DECIMAL(10,2),
    payment_method VARCHAR(30),
    payment_status VARCHAR(20)
);

CREATE TABLE doctors (
    doctor_id VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(50),
    phone_number VARCHAR(15),
    years_exp INT,
    hospital_branch VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE patients (
    patient_id VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender CHAR(1),
    date_of_birth DATE,
    contact_number VARCHAR(15),
    address VARCHAR(255),
    registration_date DATE,
    insurance_provider VARCHAR(100),
    insurance_id VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE treatments (
    treatment_id VARCHAR(10) PRIMARY KEY,
    appointment_id VARCHAR(10),
    treatment_name VARCHAR(100),
    description VARCHAR(255),
    cost DECIMAL(10,2),
    treatment_date DATE
);


select * from appointments
select * from billing
select * from doctors
select * from patients
select * from treatments

-- LEVEL 1: Basics

-- 1. How many patients are registered in each insurance provider?
select 
insurance_provider,
count(*) as Total_patient
from patients
group by insurance_provider
order by Total_patient desc;
-- 2. What is the gender-wise count of patients?
select 
gender,
count(*)as Total_patients
from patients
group by gender;
-- 3. How many doctors work in each hospital branch?
select 
hospital_branch,
count(*) as total_doctors
from doctors
group by hospital_branch;

-- 4. List all doctors with more than 15 years of experience, ordered by experience (highest first).
select * from doctors;

select 
doctor_name
from doctors
where years_exp >15
order by years_exp desc;

-- 5. How many appointments fall under each status (Completed, Cancelled, No-show, Scheduled)?
select 
status,
count(*) as Total_appointment
from appointments
group by status;
-- 6. Which reason_for_visit is the most common across all appointments?
select 
reason_for_visit,
count(*) as total_appointments
from appointments
group by reason_for_visit
order by total_appointments desc
limit 1;

-- 7. What is the average, minimum and maximum treatment cost for each treatment type?
select 
treatment_name,
round(avg(cost)::numeric ,2) as avg_cost,
min(cost) as min_cost,
max(cost) as max_cost
from treatments
group by treatment_name
order by avg_cost desc;

-- 8. How many bills are there for each payment method and payment status?
select
payment_method,
payment_status,
count(*) as total_number
from billing
group by payment_status,payment_method;


-- LEVEL 2: JOINs and aggregations

-- 9. List each appointment with the patient's full name, doctor's full name and specialization.
select
a.appointment_id,
concat(p.first_name,' ',p.last_name) as patient_full_name,
reason_for_visit,
d.doctor_name,
d.specialization
from appointments a
join patients p on a.patient_id = p.patient_id
join doctors d on a.doctor_id = d.doctor_id
order by a.appointment_id;

-- 10. Find the total number of appointments handled by each doctor, highest first.4
select 
d.doctor_name,
count(*)as total_appointment
from appointments a
join doctors d on a.doctor_id = d.doctor_id
group by d.doctor_name
order by total_appointment desc;

-- 11. Find the total revenue (sum of amount) from bills with status Paid, for each hospital branch.


select 
    d.hospital_branch,
    round(sum(b.amount)::numeric, 2) as total_revenue
from billing b
join treatments t on b.treatment = t.treatment_id
join appointments a on t.appointment_id = a.appointment_id
join doctors d on a.doctor_id = d.doctor_id
where b.payment_status = 'Paid'
group by d.hospital_branch
order by total_revenue desc;


-- 12. Which specialization generates the highest total treatment cost?
select * from billing;
select * from doctors
select * from appointments;

select
d.specialization,
round(sum(t.cost)::numeric,2) as treatment_cost
from treatments t
join appointments a on  t.appointment_id = a.appointment_id
join doctors d on a.doctor_id= d.doctor_id
group by d.specialization
order  by treatment_cost desc;


-- 13. Show each patient's total billed amount, and list the top 10 patients.
select * from patients
select * from billing;
 
select
concat(p.first_name,' ',p.last_name) as patient_full_name,
round(sum(b.amount)::numeric,2) as total_bills,
b.payment_status
from patients p
join billing b on p.patient_id= b.patient_id
group by patient_full_name,payment_status
order by total_bills;

-- 14. Which insurance provider has the highest total Pending or Failed billing amount?
select 
p.insurance_provider,
b.payment_status,
round(sum(b.amount)::numeric,2) as total_bills
from patients p
join billing b on p.patient_id= b.patient_id
where b.payment_status in ('Pending', 'Failed')
group by p.insurance_provider,b.payment_status
order by total_bills desc;
-- 15. List patients who have never had a Completed appointment.

select 
    p.patient_id,
    concat(p.first_name, ' ', p.last_name) as full_name
from patients p
left join appointments a 
    on p.patient_id = a.patient_id 
   and a.status = 'Completed'
where a.appointment_id is null;


-- 16. Find doctors who have not had any appointments.

select 
d.doctor_id,
d.doctor_name,
d.specialization
from doctors d
left join appointments a on d.doctor_id = a.doctor_id
where a.appointment_id is null;

-- LEVEL 3: Dates and trends
-- 17. Show the monthly appointment count for 2023 and identify the busiest month.


select 
extract(year from appointment_date::date) as years,
extract(month from appointment_date::date) as month_number,
count(Patient_id) as total_customer
from appointments 
where extract(year from appointment_date::date)= 2023
group by years,month_number
order by month_number;

-- 18. Calculate the monthly revenue from Paid bills, with month name.

select 
extract(month from bill_date:: date) as month_number,
to_char(bill_date::date,'mon') as month_name,
round(sum(amount):: numeric,2) as montly_total_revenue
from billing
where payment_status ='Paid'
group by month_number,month_name
order by month_number;

-- 19. Calculate each patient's age from date_of_birth, then group them into age bands (0-18, 19-40, 41-60, 60+) and count patients per band.

select * from patients

with patient_age as (
    select 
        patient_id,
        extract(year from age(current_date, date_of_birth::date)) as age
    from patients
)

select 
    case 
        when age <= 18 then '0-18'
        when age <= 40 then '19-40'
        when age <= 60 then '41-60'
        else '60+'
    end as age_band,
    count(*) as total_patients
from patient_age
group by age_band
order by min(age);
-- 20. For each month, find the no-show rate as no_shows * 100.0 / total appointments.
select 
    extract(month from appointment_date::date) as month_number,
    to_char(appointment_date::date, 'Mon') as month_name,
    count(*) as total_appointments,
    count(case when status = 'No-show' then 1 end) as no_shows,
    round(count(case when status = 'No-show' then 1 end) * 100.0 / count(*), 2) as no_show_rate
from appointments
group by month_number, month_name
order by month_number;
-- 21. Find patients who registered in 2022 but had their first appointment more than 6 months after registration.

select
p.patient_id,
concat(p.first_name,' ',p.last_name)as full_name,
p.registration_date,
min(a.appointment_date::date)as first_appointment
from patients p
join appointments a on p.patient_id = a.patient_id
where extract(year from p.registration_date:: date)= 2022
group by p.patient_id,p.first_name,p.last_name,p.registration_date
having min(a.appointment_date::date)> p.registration_date::date+interval '6 month'
order by p.patient_id;

-- LEVEL 4: Business analysis

-- 22. Calculate the collection rate by payment method, i.e. Paid amount / total billed amount * 100.

select * from billing

select 
payment_method,
round(sum(amount)::numeric,2) as total_billing,
round(sum(case when payment_status ='Paid' then amount else 0 end)::numeric,2) as paid_amount,
round(sum(case when payment_status ='Paid' then amount else 0 end)::numeric * 100.0 /sum (amount)::numeric,2) as colletion_rate
from billing
group by payment_method
order by colletion_rate desc;

-- 23. Which doctor has the highest cancellation + no-show percentage?
select 
d.doctor_name,
count(*) as total_appointments,
count(case when a.status in ('Cancelled','No_show') then 1 end) as cancelled_or_noshow,
round(count(case when a.status in ('Cancelled','No-show') then 1 end) * 100.0 / count (*),2) as percentage
from appointments a
join doctors d on a.doctor_id = d.doctor_id
group by d.doctor_id, d.doctor_name
order by percentage desc;

-- 24. Find treatments where the billed amount differs from the treatment cost (treatments.cost vs billing.amount).
select * from treatments
select * from billing

select
t.treatment_id,
t.treatment_name,
t.cost as treatment_cost,
b.amount as billing_amount,
round((b.amount- t.cost):: numeric,2) as difference
from treatments t
join billing b on t.treatment_id = b.treatment
where b.amount<> t.cost;

-- 25. Find appointments that are Cancelled or No-show but still have a Paid bill (possible data inconsistency)
select * from appointments
select * from treatments


select
a.appointment_id,
a.patient_id,
a.status as appointment_status,
t.treatment_name,
b.bill_id,
b.amount,
b.payment_status
from billing b
join treatments t on b.treatment= t.treatment_id
join appointments a on t.appointment_id = a.appointment_id
where a.status in('Cancelled','No-show')
   and b.payment_status ='Paid'
order by a.appointment_id;

-- 26. Find patients with more than 5 appointments and show their total spend and the number of pending bills.


select 
    p.patient_id,
    concat(p.first_name, ' ', p.last_name) as full_name,
    count(distinct a.appointment_id) as total_appointments,
    round(sum(b.amount)::numeric, 2) as total_spend,
    count(case when b.payment_status = 'Pending' then 1 end) as pending_bills
from patients p
join appointments a on p.patient_id = a.patient_id
join billing b on a.patient_id = b.patient_id
group by p.patient_id, p.first_name, p.last_name
having count(distinct a.appointment_id) > 5
order by total_spend desc;

-- LEVEL 5: Advanced (window functions, CTEs, subqueries)

-- 27. Rank doctors by total revenue within each hospital branch using RANK() or DENSE_RANK().
select * from appointments
select * from billing
select * from doctors
select * from patients
select * from treatments

with doctor_revenue as (
    select 
        d.hospital_branch,
        d.doctor_name,
        round(sum(b.amount)::numeric, 2) as total_revenue
    from billing b
    join treatments t on b.treatment = t.treatment_id
    join appointments a on t.appointment_id = a.appointment_id
    join doctors d on a.doctor_id = d.doctor_id
    where b.payment_status = 'Paid'
    group by d.hospital_branch, d.doctor_id, d.doctor_name
)
select 
    hospital_branch,
    doctor_name,
    total_revenue,
    rank() over (partition by hospital_branch order by total_revenue desc) as revenue_rank
from doctor_revenue
order by hospital_branch, revenue_rank;
-- 28. Find the top 3 highest-billed patients in each insurance provider using ROW_NUMBER() or DENSE_RANK() in a CTE.
with patient_total as (
    select 
        p.insurance_provider,
        p.patient_id,
        concat(p.first_name, ' ', p.last_name) as full_name,
        sum(b.amount) as total_billed
    from patients p
    join billing b on p.patient_id = b.patient_id
    group by p.insurance_provider, p.patient_id, p.first_name, p.last_name
),
ranked as (
    select *,
           row_number() over (partition by insurance_provider order by total_billed desc) as rn
    from patient_total
)
select *
from ranked
where rn <= 3;
-- 29. Calculate the running total of monthly revenue and the month-over-month growth % using LAG().
with monthly as (
    select 
        extract(month from bill_date::date) as month_number,
        to_char(bill_date::date, 'Mon') as month_name,
        round(sum(amount)::numeric, 2) as monthly_revenue
    from billing
    where payment_status = 'Paid'
    group by month_number, month_name
)
select 
    month_number,
    month_name,
    monthly_revenue,
    sum(monthly_revenue) over (order by month_number) as running_total,
    lag(monthly_revenue) over (order by month_number) as prev_month_revenue,
    round((monthly_revenue - lag(monthly_revenue) over (order by month_number)) * 100.0 
          / lag(monthly_revenue) over (order by month_number), 2) as mom_growth_pct
from monthly
order by month_number;
-- 30. Using a CTE, find patients whose total billing is above the overall average patient billing, and show how far above they are.
with patient_total as (
    select 
        p.patient_id,
        concat(p.first_name, ' ', p.last_name) as full_name,
        sum(b.amount) as total_billing
    from patients p
    join billing b on p.patient_id = b.patient_id
    group by p.patient_id, p.first_name, p.last_name
),
with_avg as (
    select *, avg(total_billing) over () as avg_billing
    from patient_total
)
select 
    patient_id,
    full_name,
    round(total_billing::numeric, 2) as total_billing,
    round(avg_billing::numeric, 2) as avg_billing,
    round((total_billing - avg_billing)::numeric, 2) as above_avg_by
from with_avg
where total_billing > avg_billing
order by total_billing desc;