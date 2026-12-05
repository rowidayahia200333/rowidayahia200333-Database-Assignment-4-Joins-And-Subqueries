-- Task 1
SELECT
    c.Code AS CourseCode,
    UPPER(c.Title) AS CourseName,
    d.Name AS DepartmentName,
    CAST(CAST(c.CreditHours AS INT) AS VARCHAR(10)) + ' credit hours' AS CreditHours,
    CAST(CAST(c.Price AS DECIMAL(10, 2)) AS VARCHAR(20)) + ' EGP' AS Price
FROM academic.Courses c
INNER JOIN academic.Departments d
    ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
ORDER BY
    c.Price DESC,
    c.Code ASC;

-- Task 2
SELECT
    d.Code AS DeptCode,
    d.Name AS Department,
    c.Code AS CourseCode,
    COALESCE(c.Title, 'No Courses Available') AS Course
FROM academic.Departments d
LEFT JOIN academic.Courses c
    ON d.Id = c.DepartmentId
ORDER BY
    d.Name ASC,
    c.Title ASC;

--Task 3
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    u.Email AS Email,
    COALESCE(NULLIF(LTRIM(RTRIM(u.PhoneNumber)), ''), 'Not Provided') AS Phone,
    sp.AdmissionDate AS Admitted,
    DATEDIFF(DAY, sp.AdmissionDate, CAST(SYSUTCDATETIME() AS DATE)) AS DaysSinceAdmission,
    sp.CurrentGpa AS GPA
FROM [identity].StudentProfiles sp
INNER JOIN [identity].Users u
    ON sp.UserId = u.Id
ORDER BY
    sp.AdmissionDate DESC,
    sp.StudentNumber ASC;

--Task 4
SELECT
    c.Code AS Code,
    c.Title AS Course,
    CAST(c.CreditHours AS INT) AS CreditHours,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses c
WHERE c.IsActive = 1
  AND NOT EXISTS (
      SELECT 1
      FROM content.CourseModules cm
      WHERE cm.CourseId = c.Id
  )
ORDER BY
    c.CreditHours DESC,
    c.Title ASC;

--Task 5
SELECT
    sp.StudentNumber AS StudentNo,
    i.InvoiceNumber AS Invoice,
    CAST(i.TotalAmount AS DECIMAL(10, 2)) AS Total,
    CAST(i.PaidAmount AS DECIMAL(10, 2)) AS Paid,
    CAST(i.TotalAmount - i.PaidAmount AS DECIMAL(10, 2)) AS Remaining,
    i.DueAtUtc AS DueUtc,
    DATEDIFF(
        DAY,
        CAST(SYSUTCDATETIME() AS DATE),
        CAST(i.DueAtUtc AS DATE)
    ) AS DaysUntilDue
FROM finance.Invoices i
INNER JOIN [identity].StudentProfiles sp
    ON i.StudentId = sp.Id
WHERE (i.TotalAmount - i.PaidAmount) > 0
ORDER BY
    (i.TotalAmount - i.PaidAmount) DESC,
    i.InvoiceNumber ASC;

--Task 6
SELECT
    i.InvoiceNumber AS Invoice,
    CAST(i.TotalAmount AS DECIMAL(10, 2)) AS InvoiceTotal,
    COALESCE(CAST(p.Amount AS DECIMAL(10, 2)), CAST(0.00 AS DECIMAL(10, 2))) AS Payment,
    p.PaidAtUtc AS PaidAtUtc,
    CASE
        WHEN p.Id IS NOT NULL THEN 'Payment Recorded'
        ELSE 'No Qualifying Payment'
    END AS Status
FROM finance.Invoices i
LEFT JOIN finance.Payments p
    ON p.InvoiceId = i.Id
   AND p.Amount >= 500
ORDER BY
    i.InvoiceNumber ASC,
    p.PaidAtUtc DESC;

--Task 7
SELECT
    c.Title AS Course,
    CONCAT(c.Code, '-', s.SectionCode) AS Section,
    t.Name AS Term,
    CAST(s.Capacity AS INT) AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS TermLengthDays
FROM delivery.Sections s
INNER JOIN academic.Courses c
    ON s.CourseId = c.Id
INNER JOIN delivery.AcademicTerms t
    ON s.TermId = t.Id
WHERE c.IsActive = 1
ORDER BY
    t.StartDate DESC,
    CONCAT(c.Code, '-', s.SectionCode) ASC;

--Task 8
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ',u.LastName) AS FullName,
    s.SectionCode AS Section,
    e.EnrolledAtUtc AS EnrolledAtUtc,
    CAST(e.FinalScore AS DECIMAL(10, 2)) AS FinalScore,
    COALESCE(NULLIF(e.FinalGrade, ''), 'Pending') AS Grade
FROM delivery.Enrollments e
INNER JOIN [identity].StudentProfiles sp
    ON e.StudentId = sp.Id
INNER JOIN [identity].Users u
    ON sp.UserId = u.Id
INNER JOIN delivery.Sections s
    ON e.SectionId = s.Id
ORDER BY
    CASE WHEN e.FinalScore IS NULL THEN 1 ELSE 0 END ASC,
    e.FinalScore DESC,
    sp.StudentNumber ASC;

--Task 9
SELECT
    c.Title AS Course,
    cm.Title AS Module,
    l.Title AS Lesson,
    COALESCE(CAST(l.EstimatedMinutes AS INT), 0) AS Minutes,
    CASE
        WHEN cm.Id IS NULL THEN 'Module Missing'
        WHEN l.Id IS NULL THEN 'Lesson Missing'
        WHEN l.IsPublished = 1 THEN 'Ready'
        ELSE 'Draft'
    END AS Status
FROM academic.Courses c
LEFT JOIN content.CourseModules cm
    ON cm.CourseId = c.Id
LEFT JOIN content.Lessons l
    ON l.ModuleId = cm.Id
ORDER BY
    c.Title ASC,
    cm.SortOrder ASC,
    l.SortOrder ASC;

--Task 10
SELECT
    ip.EmployeeNumber AS EmployeeNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Instructor,
    COALESCE(NULLIF(LTRIM(RTRIM(ip.AcademicTitle)), ''), 'Instructor') AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, ip.HireDate, CAST(SYSUTCDATETIME() AS DATE)) AS MonthsOfService,
    CASE
        WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
        ELSE 'Supporting Instructor'
    END AS Responsibility
FROM delivery.SectionInstructors si
INNER JOIN [identity].InstructorProfiles ip
    ON si.InstructorId = ip.Id
INNER JOIN [identity].Users u
    ON ip.UserId = u.Id
INNER JOIN delivery.Sections s
    ON si.SectionId = s.Id
INNER JOIN academic.Courses c
    ON s.CourseId = c.Id
ORDER BY
    ip.HireDate ASC,
    CONCAT(u.FirstName, ' ', u.LastName) ASC;

--Task 11
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Name,
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    CAST(c.PassingScore AS DECIMAL(10, 2)) AS PassMark,
    CAST(e.FinalScore AS DECIMAL(10, 2)) AS Score,
    CAST(e.FinalScore - c.PassingScore AS DECIMAL(10, 2)) AS Difference,
    CASE
        WHEN e.FinalScore IS NULL THEN 'Pending'
        WHEN e.FinalScore >= c.PassingScore THEN 'Passed'
        ELSE 'Failed'
    END AS Result
FROM delivery.Enrollments e
INNER JOIN [identity].StudentProfiles sp
    ON e.StudentId = sp.Id
INNER JOIN [identity].Users u
    ON sp.UserId = u.Id
INNER JOIN delivery.Sections s
    ON e.SectionId = s.Id
INNER JOIN academic.Courses c
    ON s.CourseId = c.Id
ORDER BY
    c.Title ASC,
    CASE WHEN e.FinalScore IS NULL THEN 1 ELSE 0 END ASC,
    e.FinalScore DESC,
    sp.StudentNumber ASC;

--Task 12
SELECT
    c.Title AS Course,
    s.SectionCode AS Section,
    s.Capacity AS Capacity,
    COUNT(es.Id) AS SeatsTaken,
    s.Capacity - COUNT(es.Id) AS SeatsLeft,
    CAST(COUNT(es.Id) * 100.0 / NULLIF(s.Capacity, 0) AS DECIMAL(10, 2)) AS OccupancyPercent
FROM delivery.Sections s
INNER JOIN academic.Courses c
    ON s.CourseId = c.Id
LEFT JOIN delivery.Enrollments e
    ON e.SectionId = s.Id
LEFT JOIN ref.EnrollmentStatuses es
    ON e.EnrollmentStatusId = es.Id
   AND es.CountsTowardCapacity = 1
WHERE c.IsActive = 1
GROUP BY
    s.Id,
    c.Title,
    s.SectionCode,
    s.Capacity
HAVING
    COUNT(es.Id) >= 20
ORDER BY
    CASE WHEN s.Capacity IS NULL OR s.Capacity = 0 THEN 1 ELSE 0 END ASC,
    CAST(COUNT(es.Id) * 100.0 / NULLIF(s.Capacity, 0) AS DECIMAL(10, 2)) DESC,
    s.SectionCode ASC;

--Task 13
SELECT
    c.Code AS Code,
    c.Title AS Course,
    COUNT(*) AS Graded,
    CAST(MAX(e.FinalScore) AS DECIMAL(10, 2)) AS Highest,
    CAST(MIN(e.FinalScore) AS DECIMAL(10, 2)) AS Lowest,
    CAST(AVG(e.FinalScore) AS DECIMAL(10, 2)) AS Average,
    SUM(CASE WHEN e.FinalScore >= c.PassingScore THEN 1 ELSE 0 END) AS Passed,
    SUM(CASE WHEN e.FinalScore < c.PassingScore THEN 1 ELSE 0 END) AS Failed
FROM academic.Courses c
INNER JOIN delivery.Sections s
    ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments e
    ON e.SectionId = s.Id
WHERE c.IsActive = 1
  AND e.FinalScore IS NOT NULL
GROUP BY
    c.Id,
    c.Code,
    c.Title,
    c.PassingScore
HAVING
    COUNT(*) >= 10
    AND AVG(e.FinalScore) >= 85
ORDER BY
    AVG(e.FinalScore) DESC,
    c.Code ASC;


--Task 14
SELECT
    YEAR(e.EnrolledAtUtc) AS [Year],
    MONTH(e.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, e.EnrolledAtUtc) AS [Month],
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT e.StudentId) AS Students,
    COUNT(DISTINCT s.CourseId) AS Courses
FROM delivery.Enrollments e
INNER JOIN delivery.Sections s
    ON e.SectionId = s.Id
WHERE e.EnrolledAtUtc IS NOT NULL
  AND YEAR(e.EnrolledAtUtc) = YEAR(SYSUTCDATETIME())
GROUP BY
    YEAR(e.EnrolledAtUtc),
    MONTH(e.EnrolledAtUtc),
    DATENAME(MONTH, e.EnrolledAtUtc)
HAVING
    COUNT(*) >= 20
ORDER BY
    YEAR(e.EnrolledAtUtc) ASC,
    MONTH(e.EnrolledAtUtc) ASC;
 
 --Task 15
SELECT
    c.Code AS Code,
    c.Title AS Title,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses c
WHERE c.IsActive = 1
  AND c.Price IS NOT NULL
  AND c.Price > (
      SELECT AVG(CAST(c2.Price AS DECIMAL(18, 6)))
      FROM academic.Courses c2
      WHERE c2.IsActive = 1
        AND c2.Price IS NOT NULL
  )
ORDER BY
    c.Price DESC,
    c.Code ASC;

--Task 16
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses c
WHERE c.IsActive = 1
  AND c.CreditHours IS NOT NULL
  AND c.CreditHours IN (
      SELECT DISTINCT TOP 2 c2.CreditHours
      FROM academic.Courses c2
      WHERE c2.IsActive = 1
        AND c2.CreditHours IS NOT NULL
      ORDER BY c2.CreditHours DESC
  )
ORDER BY
    c.CreditHours DESC,
    c.Price DESC,
    c.Code ASC;

--task 17
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses c
WHERE c.IsActive = 1
  AND c.Price IS NOT NULL
  AND c.Price = (
      SELECT MAX(c2.Price)
      FROM academic.Courses c2
      WHERE c2.IsActive = 1
        AND c2.Price IS NOT NULL
        AND c2.Price < (
            SELECT MAX(c3.Price)
            FROM academic.Courses c3
            WHERE c3.IsActive = 1
              AND c3.Price IS NOT NULL
        )
  )
ORDER BY
    c.CreditHours DESC,
    c.Title ASC,
    c.Code ASC;

--task 18
SELECT
    d.Name AS Department,
    c.Code AS Code,
    c.Title AS Course,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses c
INNER JOIN academic.Departments d
    ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
  AND c.Price IS NOT NULL
  AND c.Price = (
      SELECT MAX(c2.Price)
      FROM academic.Courses c2
      WHERE c2.IsActive = 1
        AND c2.Price IS NOT NULL
        AND c2.DepartmentId = c.DepartmentId
  )
ORDER BY
    d.Name ASC,
    c.Title ASC,
    c.Code ASC;

--Task 19
SELECT
    ca.DepartmentName AS Department,
    COUNT(*) AS GradedCourses,
    CAST(AVG(ca.CourseAvg) AS DECIMAL(10, 2)) AS DepartmentAverage
FROM (
    SELECT
        c.Id AS CourseId,
        c.DepartmentId AS DepartmentId,
        d.Name AS DepartmentName,
        AVG(CAST(e.FinalScore AS DECIMAL(10, 4))) AS CourseAvg
    FROM academic.Courses c
    INNER JOIN academic.Departments d
        ON c.DepartmentId = d.Id
    INNER JOIN delivery.Sections s
        ON s.CourseId = c.Id
    INNER JOIN delivery.Enrollments e
        ON e.SectionId = s.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY
        c.Id,
        c.DepartmentId,
        d.Name
) AS ca
GROUP BY
    ca.DepartmentId,
    ca.DepartmentName
ORDER BY
    DepartmentAverage DESC,
    ca.DepartmentName ASC;

--Task 20

--dev A
SET STATISTICS IO ON; 
 SET STATISTICS TIME ON;

SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

SET STATISTICS IO Off; 
 SET STATISTICS TIME Off;

--dev B
SET STATISTICS IO ON; 
 SET STATISTICS TIME ON;

SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;

SET STATISTICS IO Off; 
 SET STATISTICS TIME Off;

 --20.1
 -- two develober a & b returns 41 rows 

 SELECT DISTINCT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
EXCEPT
SELECT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id);
 -- there is no result here so there are have the same number of rows


SELECT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
EXCEPT
SELECT DISTINCT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id;
  -- there is no result here so there are have the same number of rows


 --20.3
 -- what it does and why SQL Server chose it.?
 -- بيمر علي كل الصفوف في الجداول عشان يجيب المطلوب nonclustered index
 -- stream aggregate بيشيل التكرار علي البيانات المترتبة اختاره لانه سريع ومش محتاج ذاكرة لما تكةن البيانات مترتبة 
 -- parallisim يعيد توزيع الصفوف علي ال threads اختارة عشان يوزع الحمل البيانات علي اكتر من نواه 
 -- hash match بيشيل التكرار في البيانات لكنه بياخد من الذاكرة عشان يعمل hash function لتؤتيبهم 
 --Bitmap بيعمل فلتر يصف القيم اللي شبه بعض لتقليل الصفوف غير الضرورية بعدين 
 -- hash match inner join بيعمل الربط بيت الجدولين اختارة لانه مناسب لحجم البيانات اللي في كل جدول اللي محتاجها وهو اوفر تكلفة في الحالة دي البيانات كبيرة نسبيا 
 -- paralisim بيجمع المخرجات اللي في ال threads اختارة لاعاده تجميع النتيجة النهائية 

  --logical from physical operators??
  -- scan قراءة البيانات كلها كل الصفوف 
  --agregate بيشيل هنا التكرار في البيانات 
  --distrubute stream بيوزع الصفوف عبرال thresds 
  -- Bitmap بيصفي البيانات باستخدام خريطة 
  -- inner join بيربطلي بين جدولين 
  -- sort بيرتبلي البيانات حسب المطلوب 
  -- gather stream بيجمعلي البيانات في الاخر النتيجة 


  --20.4
  -- Explain how each query gets rid of students with many enrollments. Where in the plan does it happen؟؟
  -- in developer a بيشيل التكرار باستخدام select distincit  -> iner join ,, in excution plan in stream aggreagate and hash match 
  -- in developer b بيشيل لتكرار باستخدام were exisit -> semi join ,, in excution plan in stream aggreagate and hash match 

  --20.5
  -- Say whether you see an Index Seek, Index Scan, Table Scan, Sort or Aggregate, and on which table??
  -- there is only index scan on studentsprofiles table and there is sort للترتيب and aggregate لازالة التكرار في البيانات 

  --20.6
  -- Compare logical and physical reads from STATISTICS IO, and CPU and elapsed time from STATISTICS TIME??
  --logical reads for A & B : 2.343 
  --physical read for a & b : 0
  -- CPU for a : 1.516 , for b : 1.546  -> all in the memory (cash)
  -- elapsed for a : 1.736 , for b : 1.985
  -- متقاربين وفرق بسيط جدا بينهم 

  --20.7
 --  Warm up both queries. Then run each one 5 times under the same conditions, alternating which runs first.

 -- elapsed for a : 1985, 1812, 1817, 1777, 1899
 -- elapsed for b : 1828, 1815, 1788, 1887, 1825

--Average the elapsed time
-- for developer a : 1858ms
--for developer b : 1828.6ms


--20.8
 --Decide which query is faster and explain why. Then explain whether that answer could flip if the data grows or the indexes change??
 -- query B is faster لكن بفارق بسيط جدا لان ال where exisit بتوقف اول ما تلاقي النتيجية اللي هي عيزاها علي طول مش بتكمل تدير في معلومتت هي خلاص مش محتاجاها -> semi join 
 -- لكن ال inner join بتفضل تدور تكمل في كل المعلومات في البيانات 
 -- لكن اذا زادت المعلومات بشكل كبير مثلا ممكن يغير ال excution plan ف مش شرط ابدا يفضل هو الاسرع دايما او لو مكفتش الميموري كمان 
 -- وممكن طبعا مع تغيير ال index ف يقرر مثلا يغيره مع زياده البيانات 