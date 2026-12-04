# 🏥 Hospital Healthcare Analytics — T-SQL Project

A comprehensive end-to-end **SQL Server (T-SQL)** data analytics project built on a relational hospital database (`HospitalTrainingDB`). This project demonstrates progressive analytical querying—ranging from foundational aggregations and subqueries to advanced Common Table Expressions (CTEs), Window Functions, Patient Lifetime Value (LTV) modeling, and executive KPI reporting.

---

## 🗄️ Database Schema (`HospitalTrainingDB`)

The relational database consists of **6 normalized tables** modeling core hospital operations:

| Table Name | Description | Key Columns |
| :--- | :--- | :--- |
| **`Departments`** | Hospital medical departments | `DepartmentID` (PK), `DepartmentName` |
| **`Doctors`** | Medical staff profiles and department assignments | `DoctorID` (PK), `FirstName`, `LastName`, `Specialty`, `HireDate`, `DepartmentID` (FK) |
| **`Patients`** | Patient demographics and registration records | `PatientID` (PK), `FirstName`, `LastName`, `Gender`, `DateOfBirth`, `City`, `RegistrationDate` |
| **`Appointments`** | Scheduled and completed patient visits | `AppointmentID` (PK), `PatientID` (FK), `DoctorID` (FK), `AppointmentDate`, `AppointmentStatus` |
| **`Treatments`** | Medical procedures and associated costs per visit | `TreatmentID` (PK), `AppointmentID` (FK), `TreatmentName`, `Cost`, `TreatmentDate` |
| **`Prescriptions`** | Prescribed medications, dosages, and durations | `PrescriptionID` (PK), `AppointmentID` (FK), `MedicationName`, `Dosage`, `DurationDays` |

---

## 🎯 Key Analytical Modules (16 Business Queries)

### 1. Aggregations & Subqueries (`Q1 – Q4`)
* Multi-table joins (`INNER JOIN`) to evaluate multi-doctor patient visits and doctor-level average treatment costs.
* Scalar and correlated subqueries with `HAVING` clauses to benchmark individual patient spending and doctor appointment volume against overall averages.

### 2. CTEs & Window Functions (`Q5 – Q10`)
* **Temporal Analysis:** Monthly appointment aggregation using `YEAR()`, `MONTH()`, and `CTE` structures to identify peak operational months.
* **Partitioned Metrics:** Calculating per-patient average treatment costs alongside individual procedure costs using `AVG() OVER (PARTITION BY ...)` without collapsing rows.
* **Sequential Tracking:** Using `LAG()` and `LEAD()` to track previous and upcoming patient appointment dates, and `ROW_NUMBER()` to isolate first-time visits.
* **Revenue Contribution:** Computing each patient's percentage share of total hospital revenue via `SUM() OVER ()`.

### 3. Advanced Business Intelligence & KPI Reporting (`Q11 – Q16`)
* **Spending Leaderboard & Loyalty Segmentation:** Ranking patients with `DENSE_RANK()` and isolating loyal high-value patients (3+ visits and above-average spend).
* **Doctor & Department Performance:** Combining multiple `CTEs` to prevent Cartesian fan-out while ranking doctors by revenue overall and identifying the top-earning doctor per department.
* **Patient Lifetime Value (LTV):** Consolidating visits, treatments, prescriptions, and total spend per patient using `LEFT JOIN` and `ISNULL()`.
* **Executive Dashboard:** Single-query summary delivering total patients, doctors, appointments, treatments, total revenue, and average revenue per patient (`NULLIF` protected).

---

## 🛠️ Technical Skills & SQL Concepts Applied

* **Database Engine:** Microsoft SQL Server (T-SQL)
* **Joins & Set Logic:** `INNER JOIN`, `LEFT JOIN`, multi-CTE isolation to prevent fan-out duplication
* **Window Functions:** `OVER()`, `PARTITION BY`, `ROW_NUMBER()`, `DENSE_RANK()`, `LAG()`, `LEAD()`, `SUM() OVER()`, `AVG() OVER()`
* **Data Hygiene & Math:** `ISNULL()`, `NULLIF()`, `ROUND()`, `COUNT(DISTINCT ...)`

---

## 🚀 How to Run This Project

1. Open **SQL Server Management Studio (SSMS)** or Azure Data Studio.
2. Run `HospitalTrainingDB.sql` to create the database, tables, foreign keys, and sample records.
3. Run `Deaa_Salama_Hospital_SQL_Project.sql` to execute all 16 analytical queries sequentially.

---

## 👤 Author

**Deaa Ahmad Salama**  
*Artificial Intelligence Undergraduate | Data Analytics & SQL*  
*Amman, Jordan*
