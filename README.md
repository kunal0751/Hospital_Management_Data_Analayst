# Healthcare Operations Analysis (SQL + Power BI)

An end-to-end data analysis of one year (2023) of hospital data. I used **PostgreSQL** to answer 30 business questions and **Power BI** to build a 2-page dashboard, then checked every dashboard number against the SQL results.

## Business problem

Hospital managers need to know where patients are lost and where money is stuck. This project answers:

- How many booked appointments actually happen?
- How much of the billed amount is collected?
- Which branches, doctors, payment methods and insurers need attention?
- Which billing records look wrong and need a data check?

## Key findings

| Metric | Result |
|---|---|
| Completion rate | 23% (46 of 200 appointments) |
| No-show + cancellation rate | 51.5% (26% no-show, 25.5% cancelled) |
| Total billed | ₹5,51,249.85 |
| Paid revenue | ₹1,73,424.90 |
| Collection rate | 31.46% |
| Pending + failed | ₹3,77,824.95 |

- **Westside Clinic** has the weakest collection rate (20.33%) against 37.75% at Central Hospital.
- **No-shows** peak in January (40%) and are lowest in March (15.8%).
- **35 Paid bills (₹90,198)** belong to cancelled or no-show appointments, which needs a refund or data review.
- **MedCare Plus** has the largest pending and failed amount (₹1,59,983).
- 51 appointments from 2023 are still marked *Scheduled*, so their real outcome is unknown.

**Page 1** shows KPI cards (appointments, billed, completion rate, collection rate), monthly revenue, revenue and collection rate by branch, collection rate by payment method, and pending + failed amount by insurer.
**Page 2** shows paid revenue, pending + failed, revenue by treatment and gender, appointment status, reason for visit, and doctor-wise revenue. Filters: month, payment method, specialization.

## Dataset

Five CSV files, joined as `doctors → appointments → treatments → billing`, with `patients → appointments`.

| Table | Rows | Key columns |
|---|---|---|
| patients | 50 | patient_id, gender, date_of_birth, insurance_provider |
| doctors | 10 | doctor_id, specialization, hospital_branch, years_experience |
| appointments | 200 | appointment_id, patient_id, doctor_id, appointment_date, status |
| treatments | 200 | treatment_id, appointment_id, treatment_type, cost |
| billing | 200 | bill_id, patient_id, treatment_id, amount, payment_status |

## SQL questions covered

The 30 queries in [`sql/healthcare_queries.sql`](sql/healthcare_queries.sql) are grouped by difficulty:

1. **Basics (Q1–Q8):** `GROUP BY`, `WHERE`, counts and averages
2. **Joins (Q9–Q16):** multi-table joins, `LEFT JOIN ... IS NULL`
3. **Dates and trends (Q17–Q21):** `EXTRACT`, `TO_CHAR`, age bands with `CASE`, `HAVING`
4. **Business analysis (Q22–Q26):** conditional aggregation, collection rate, data quality checks
5. **Advanced (Q27–Q30):** CTEs, `RANK()`, `ROW_NUMBER()`, `LAG()`, running totals, subqueries

## Tools

PostgreSQL, Power BI (DAX, data modelling), PowerPoint, Git

## Repository structure

```
├── data/                  # 5 CSV files
├── sql/
│   └── healthcare_queries.sql
├── dashboard/
│   └── Healthcare_Dashboard.pbix
├── images/                # dashboard screenshots
├── docs/
│   ├── Business_Requirements.pptx
│   └── Healthcare_Operations_Analysis_Report_2023.pdf
└── README.md
```

## How to run

1. Create a PostgreSQL database and import the 5 CSV files from `data/`.
2. Run `sql/healthcare_queries.sql` to reproduce the results.
3. Open `dashboard/Healthcare_Dashboard.pbix` in Power BI Desktop and refresh the data source.

## Validation

Dashboard figures were reconciled with SQL output for branch totals, payment method, insurer, treatment type and doctor revenue. Branch totals add up to the overall total of ₹5,51,249.85.

## Limitations

- Only 200 appointments over one year, so monthly values can swing a lot.
- No check-in or consultation start time, so waiting time could not be calculated.
- No cost data, so profit could not be measured.

## Author

**Kunal Arya**, Aspiring data analyst.
