SELECT 
    P.PatientID,
    P.FirstName + ' ' + P.LastName AS PatientName,
    COUNT(DISTINCT A.DoctorID) AS DoctorsCount
FROM Patients P
JOIN Appointments A ON P.PatientID = A.PatientID
GROUP BY P.PatientID, P.FirstName, P.LastName
HAVING COUNT(DISTINCT A.DoctorID) > 1;
GO
-- Q2
SELECT TOP 1
    D.DoctorID,
    D.FirstName + ' ' + D.LastName AS DoctorName,
    AVG(T.Cost) AS AvgTreatmentCost
FROM Doctors D
JOIN Appointments A ON D.DoctorID = A.DoctorID
JOIN Treatments T ON A.AppointmentID = T.AppointmentID
GROUP BY D.DoctorID, D.FirstName, D.LastName
ORDER BY AvgTreatmentCost DESC;
GO

-- Q3
SELECT 
    P.PatientID,
    P.FirstName + ' ' + P.LastName AS PatientName,
    SUM(T.Cost) AS TotalSpending
FROM Patients P
JOIN Appointments A ON P.PatientID = A.PatientID
JOIN Treatments T ON A.AppointmentID = T.AppointmentID
GROUP BY P.PatientID, P.FirstName, P.LastName
HAVING SUM(T.Cost) > (
    SELECT AVG(PatientTotal)
    FROM (
        SELECT SUM(T2.Cost) AS PatientTotal
        FROM Appointments A2
        JOIN Treatments T2 ON A2.AppointmentID = T2.AppointmentID
        GROUP BY A2.PatientID
    ) AS Sub
);
GO

-- Q4
SELECT 
    D.DoctorID,
    D.FirstName + ' ' + D.LastName AS DoctorName,
    COUNT(A.AppointmentID) AS TotalAppointments
FROM Doctors D
JOIN Appointments A ON D.DoctorID = A.DoctorID
GROUP BY D.DoctorID, D.FirstName, D.LastName
HAVING COUNT(A.AppointmentID) > (
    SELECT AVG(CAST(DocAppts AS FLOAT))
    FROM (
        SELECT COUNT(AppointmentID) AS DocAppts
        FROM Appointments
        GROUP BY DoctorID
    ) AS Sub
);
GO

-- Q5
WITH MonthlyAppointments AS (
    SELECT 
        YEAR(AppointmentDate) AS ApptYear,
        MONTH(AppointmentDate) AS ApptMonth,
        COUNT(AppointmentID) AS TotalAppointments
    FROM Appointments
    GROUP BY YEAR(AppointmentDate), MONTH(AppointmentDate)
)
SELECT TOP 1
    ApptYear,
    ApptMonth,
    TotalAppointments
FROM MonthlyAppointments
ORDER BY TotalAppointments DESC;
GO

-- Q6
SELECT 
    T.TreatmentID,
    T.TreatmentName,
    P.FirstName + ' ' + P.LastName AS PatientName,
    T.Cost AS TreatmentCost,
    AVG(T.Cost) OVER (PARTITION BY A.PatientID) AS AvgPatientCost
FROM Treatments T
JOIN Appointments A ON T.AppointmentID = A.AppointmentID
JOIN Patients P ON A.PatientID = P.PatientID;
GO

-- Q7
SELECT 
    P.PatientID,
    P.FirstName + ' ' + P.LastName AS PatientName,
    A.AppointmentDate AS CurrentAppointment,
    LAG(A.AppointmentDate) OVER (PARTITION BY A.PatientID ORDER BY A.AppointmentDate) AS PreviousAppointment
FROM Patients P
JOIN Appointments A ON P.PatientID = A.PatientID;
GO

-- Q8
SELECT 
    P.PatientID,
    P.FirstName + ' ' + P.LastName AS PatientName,
    A.AppointmentDate AS CurrentAppointment,
    LEAD(A.AppointmentDate) OVER (PARTITION BY A.PatientID ORDER BY A.AppointmentDate) AS NextAppointment
FROM Patients P
JOIN Appointments A ON P.PatientID = A.PatientID;
GO

-- Q9
WITH FirstApptCTE AS (
    SELECT 
        P.PatientID,
        P.FirstName + ' ' + P.LastName AS PatientName,
        A.AppointmentID,
        A.AppointmentDate,
        ROW_NUMBER() OVER (PARTITION BY A.PatientID ORDER BY A.AppointmentDate ASC) AS RowNum
    FROM Patients P
    JOIN Appointments A ON P.PatientID = A.PatientID
)
SELECT 
    PatientID,
    PatientName,
    AppointmentID,
    AppointmentDate AS FirstAppointmentDate
FROM FirstApptCTE
WHERE RowNum = 1;
GO

-- Q10
WITH PatientSpendingCTE AS (
    SELECT 
        P.PatientID,
        P.FirstName + ' ' + P.LastName AS PatientName,
        ISNULL(SUM(T.Cost), 0) AS TotalSpending
    FROM Patients P
    LEFT JOIN Appointments A ON P.PatientID = A.PatientID
    LEFT JOIN Treatments T ON A.AppointmentID = T.AppointmentID
    GROUP BY P.PatientID, P.FirstName, P.LastName
)
SELECT 
    PatientID,
    PatientName,
    TotalSpending,
    ROUND((TotalSpending * 100.0) / SUM(TotalSpending) OVER (), 2) AS RevenuePercentage
FROM PatientSpendingCTE
ORDER BY TotalSpending DESC;
GO

-- Q11
WITH LeaderboardCTE AS (
    SELECT 
        P.PatientID,
        P.FirstName + ' ' + P.LastName AS PatientName,
        ISNULL(SUM(T.Cost), 0) AS TotalSpending
    FROM Patients P
    LEFT JOIN Appointments A ON P.PatientID = A.PatientID
    LEFT JOIN Treatments T ON A.AppointmentID = T.AppointmentID
    GROUP BY P.PatientID, P.FirstName, P.LastName
)
SELECT 
    DENSE_RANK() OVER (ORDER BY TotalSpending DESC) AS SpendingRank,
    PatientName,
    TotalSpending,
    ROUND((TotalSpending * 100.0) / SUM(TotalSpending) OVER (), 2) AS PercentageOfRevenue
FROM LeaderboardCTE
ORDER BY SpendingRank ASC;
GO

-- Q12
WITH LoyalPatientsCTE AS (
    SELECT 
        P.PatientID,
        P.FirstName + ' ' + P.LastName AS PatientName,
        COUNT(DISTINCT A.AppointmentID) AS VisitCount,
        ISNULL(SUM(T.Cost), 0) AS TotalSpending
    FROM Patients P
    LEFT JOIN Appointments A ON P.PatientID = A.PatientID
    LEFT JOIN Treatments T ON A.AppointmentID = T.AppointmentID
    GROUP BY P.PatientID, P.FirstName, P.LastName
)
SELECT 
    PatientID,
    PatientName,
    VisitCount,
    TotalSpending
FROM LoyalPatientsCTE
WHERE VisitCount >= 3
  AND TotalSpending > (SELECT AVG(TotalSpending) FROM LoyalPatientsCTE);
GO

-- Q13
WITH DoctorVisitsCTE AS (
    SELECT 
        D.DoctorID,
        D.FirstName + ' ' + D.LastName AS DoctorName,
        COUNT(DISTINCT A.PatientID) AS NumberOfPatients,
        COUNT(A.AppointmentID) AS NumberOfAppointments
    FROM Doctors D
    LEFT JOIN Appointments A ON D.DoctorID = A.DoctorID
    GROUP BY D.DoctorID, D.FirstName, D.LastName
),
DoctorRevenueCTE AS (
    SELECT 
        A.DoctorID,
        ISNULL(SUM(T.Cost), 0) AS RevenueGenerated
    FROM Appointments A
    LEFT JOIN Treatments T ON A.AppointmentID = T.AppointmentID
    GROUP BY A.DoctorID
)
SELECT 
    V.DoctorName,
    V.NumberOfPatients,
    V.NumberOfAppointments,
    ISNULL(R.RevenueGenerated, 0) AS RevenueGenerated,
    DENSE_RANK() OVER (ORDER BY ISNULL(R.RevenueGenerated, 0) DESC) AS RevenueRank
FROM DoctorVisitsCTE V
LEFT JOIN DoctorRevenueCTE R ON V.DoctorID = R.DoctorID
ORDER BY RevenueRank ASC;
GO

-- Q14
WITH DeptTopDoctorCTE AS (
    SELECT 
        DEPT.DepartmentID,
        DEPT.DepartmentName,
        D.FirstName + ' ' + D.LastName AS DoctorName,
        ISNULL(SUM(T.Cost), 0) AS RevenueAmount,
        ROW_NUMBER() OVER (PARTITION BY DEPT.DepartmentID ORDER BY ISNULL(SUM(T.Cost), 0) DESC) AS RowNum
    FROM Departments DEPT
    JOIN Doctors D ON DEPT.DepartmentID = D.DepartmentID
    LEFT JOIN Appointments A ON D.DoctorID = A.DoctorID
    LEFT JOIN Treatments T ON A.AppointmentID = T.AppointmentID
    GROUP BY DEPT.DepartmentID, DEPT.DepartmentName, D.DoctorID, D.FirstName, D.LastName
)
SELECT 
    DepartmentName,
    DoctorName AS TopDoctorByRevenue,
    RevenueAmount
FROM DeptTopDoctorCTE
WHERE RowNum = 1;
GO

-- Q15
WITH VisitsCTE AS (
    SELECT PatientID, COUNT(AppointmentID) AS TotalVisits
    FROM Appointments
    GROUP BY PatientID
),
TreatmentsCTE AS (
    SELECT A.PatientID, COUNT(T.TreatmentID) AS TotalTreatments, SUM(T.Cost) AS TotalSpending
    FROM Appointments A
    JOIN Treatments T ON A.AppointmentID = T.AppointmentID
    GROUP BY A.PatientID
),
PrescriptionsCTE AS (
    SELECT A.PatientID, COUNT(PR.PrescriptionID) AS TotalPrescriptions
    FROM Appointments A
    JOIN Prescriptions PR ON A.AppointmentID = PR.AppointmentID
    GROUP BY A.PatientID
)
SELECT 
    P.PatientID,
    P.FirstName + ' ' + P.LastName AS PatientName,
    ISNULL(V.TotalVisits, 0) AS TotalVisits,
    ISNULL(T.TotalTreatments, 0) AS TotalTreatments,
    ISNULL(PR.TotalPrescriptions, 0) AS TotalPrescriptions,
    ISNULL(T.TotalSpending, 0) AS TotalSpending
FROM Patients P
LEFT JOIN VisitsCTE V ON P.PatientID = V.PatientID
LEFT JOIN TreatmentsCTE T ON P.PatientID = T.PatientID
LEFT JOIN PrescriptionsCTE PR ON P.PatientID = PR.PatientID
ORDER BY TotalSpending DESC;
GO

-- Q16
SELECT 
    (SELECT COUNT(*) FROM Patients) AS TotalPatients,
    (SELECT COUNT(*) FROM Doctors) AS TotalDoctors,
    (SELECT COUNT(*) FROM Appointments) AS TotalAppointments,
    (SELECT COUNT(*) FROM Treatments) AS TotalTreatments,
    (SELECT ISNULL(SUM(Cost), 0) FROM Treatments) AS TotalRevenue,
    ROUND(
        (SELECT ISNULL(SUM(Cost), 0) FROM Treatments) * 1.0 / 
        NULLIF((SELECT COUNT(*) FROM Patients), 0), 
    2) AS AverageRevenuePerPatient;
GO
