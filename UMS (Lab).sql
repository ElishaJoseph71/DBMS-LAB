-- =========================================
-- UNIVERSITY MANAGEMENT SYSTEM (UMS)
-- FINAL IMPROVED SQL SERVER PROJECT
-- =========================================
-- =========================================
-- DATABASE CREATION
-- =========================================
USE master;
GO

IF DB_ID('UMS') IS NOT NULL
BEGIN
    ALTER DATABASE UMS
    SET SINGLE_USER
    WITH ROLLBACK IMMEDIATE;

    DROP DATABASE UMS;
END
GO

CREATE DATABASE UMS;
GO

USE UMS;
GO
-- =========================================
-- DEPARTMENTS TABLE
-- =========================================
CREATE TABLE Departments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(50) UNIQUE NOT NULL
);
-- =========================================
-- STUDENTS TABLE
-- =========================================
CREATE TABLE Students (
    StudentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    DepartmentID INT NOT NULL,

    FOREIGN KEY (DepartmentID)
    REFERENCES Departments(DepartmentID)
);
-- =========================================
-- TEACHERS TABLE
-- =========================================

CREATE TABLE Teachers (
    TeacherID INT IDENTITY(1,1) PRIMARY KEY,
    TeacherName VARCHAR(50) NOT NULL,
    DepartmentID INT NOT NULL,

    FOREIGN KEY (DepartmentID)
    REFERENCES Departments(DepartmentID)
);
-- =========================================
-- COURSES TABLE
-- ONE TEACHER CAN TEACH MANY COURSES
-- =========================================

CREATE TABLE Courses (
    CourseID INT IDENTITY(101,1) PRIMARY KEY,
    CourseName VARCHAR(50) NOT NULL,

    CreditHours INT
    CHECK (CreditHours BETWEEN 1 AND 5),
    TeacherID INT NOT NULL,

    FOREIGN KEY (TeacherID)
    REFERENCES Teachers(TeacherID)
);
-- =========================================
-- ENROLLMENTS TABLE
-- MANY STUDENTS <-> MANY COURSES
-- =========================================

CREATE TABLE Enrollments (
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,

    StudentID INT NOT NULL,
    CourseID INT NOT NULL,

    FOREIGN KEY (StudentID)
    REFERENCES Students(StudentID)
    ON DELETE CASCADE,

    FOREIGN KEY (CourseID)
    REFERENCES Courses(CourseID)
    ON DELETE CASCADE,

    UNIQUE(StudentID, CourseID)
);
-- =========================================
-- RESULTS TABLE
-- PREVENT DUPLICATE RESULTS
-- =========================================
CREATE TABLE Results (
    ResultID INT IDENTITY(1,1) PRIMARY KEY,

    StudentID INT NOT NULL,
    CourseID INT NOT NULL,

    Marks INT
    CHECK (Marks BETWEEN 0 AND 100),

    FOREIGN KEY (StudentID)
    REFERENCES Students(StudentID)
    ON DELETE CASCADE,

    FOREIGN KEY (CourseID)
    REFERENCES Courses(CourseID)
    ON DELETE CASCADE,

    UNIQUE(StudentID, CourseID)
);
-- =========================================
-- ATTENDANCE TABLE
-- =========================================
CREATE TABLE Attendance (
    AttendanceID INT IDENTITY(1,1) PRIMARY KEY,

    StudentID INT NOT NULL,
    CourseID INT NOT NULL,

    AttendanceDate DATE DEFAULT GETDATE(),

    Status VARCHAR(10)
    DEFAULT 'Present'
    CHECK (Status IN ('Present', 'Absent')),

    FOREIGN KEY (StudentID)
    REFERENCES Students(StudentID)
    ON DELETE CASCADE,

    FOREIGN KEY (CourseID)
    REFERENCES Courses(CourseID)
    ON DELETE CASCADE
);
-- =========================================
-- INSERT SAMPLE DATA
-- =========================================
-- DEPARTMENTS
INSERT INTO Departments(DepartmentName)
VALUES
('CS'),
('IT'),
('SE');

-- STUDENTS
INSERT INTO Students(StudentName, Email, DepartmentID)
VALUES
('Ali Khan', 'ali@gmail.com', 1),
('Sara Ahmed', 'sara@gmail.com', 2),
('Ahmed Raza', 'ahmed@gmail.com', 3);

-- TEACHERS
INSERT INTO Teachers(TeacherName, DepartmentID)
VALUES
('Sir Ahmed', 1),
('Sir Bilal', 2),
('Sir Hamza', 3);

-- COURSES
INSERT INTO Courses(CourseName, CreditHours, TeacherID)
VALUES
('DBMS', 3, 1),
('OOP', 4, 2),
('Data Structures', 3, 3);

-- ENROLLMENTS
INSERT INTO Enrollments(StudentID, CourseID)
VALUES
(1, 101),
(1, 102),
(2, 101),
(2, 103),
(3, 102);

-- RESULTS
INSERT INTO Results(StudentID, CourseID, Marks)
VALUES
(1, 101, 85),
(1, 102, 90),
(2, 101, 78),
(2, 103, 88),
(3, 102, 92);

-- ATTENDANCE
INSERT INTO Attendance(StudentID, CourseID, Status)
VALUES
(1, 101, 'Present'),
(1, 101, 'Absent'),
(1, 102, 'Present'),
(2, 101, 'Present'),
(2, 103, 'Present'),
(3, 102, 'Absent');
-- =========================================
-- TRIGGER
-- PREVENT ATTENDANCE FOR NON-ENROLLED STUDENTS
-- =========================================
GO

CREATE TRIGGER trg_CheckEnrollmentBeforeAttendance
ON Attendance
INSTEAD OF INSERT
AS
BEGIN

    IF EXISTS (
        SELECT *
        FROM inserted i
        LEFT JOIN Enrollments e
        ON i.StudentID = e.StudentID
        AND i.CourseID = e.CourseID
        WHERE e.EnrollmentID IS NULL
    )
    BEGIN
        PRINT 'Student is not enrolled in this course.';
        RETURN;
    END

    INSERT INTO Attendance(StudentID, CourseID, AttendanceDate, Status)
    SELECT
        StudentID,
        CourseID,
        AttendanceDate,
        Status
    FROM inserted;

END;

GO
-- =========================================
-- CRUD OPERATIONS
-- =========================================
-- INSERT
INSERT INTO Students(StudentName, Email, DepartmentID)
VALUES ('Hassan Ali', 'hassan@gmail.com', 1);

-- READ
SELECT * FROM Students;

-- UPDATE
UPDATE Students
SET StudentName = 'Hassan Raza'
WHERE StudentID = 4;

-- DELETE
DELETE FROM Students
WHERE StudentID = 4;
-- =========================================
-- SEARCH QUERY
-- =========================================
SELECT *
FROM Students
WHERE StudentName LIKE '%Ali%';
-- =========================================
-- JOIN QUERY
-- VIEW ENROLLED STUDENTS
-- =========================================
SELECT
    s.StudentID,
    s.StudentName,
    c.CourseName

FROM Students s
JOIN Enrollments e
ON s.StudentID = e.StudentID
JOIN Courses c
ON e.CourseID = c.CourseID;
-- =========================================
-- COURSE DROP EXAMPLE
-- =========================================
DELETE FROM Enrollments
WHERE StudentID = 1
AND CourseID = 101;

-- =========================================
-- STUDENT TRANSCRIPT
-- IMPROVED VERSION
-- =========================================

SELECT
    s.StudentName,
    c.CourseName,
    c.CreditHours,
    r.Marks,

    CASE
        WHEN r.Marks >= 90 THEN 'A'
        WHEN r.Marks >= 80 THEN 'B'
        WHEN r.Marks >= 70 THEN 'C'
        ELSE 'F'
    END AS Grade,

    CASE
        WHEN r.Marks >= 90 THEN 4.0
        WHEN r.Marks >= 80 THEN 3.0
        WHEN r.Marks >= 70 THEN 2.0
        ELSE 0.0
    END AS GPA_Points

FROM Students s
JOIN Results r
ON s.StudentID = r.StudentID
JOIN Courses c
ON r.CourseID = c.CourseID;
-- =========================================
-- COURSE-WISE PERFORMANCE
-- =========================================
SELECT
    c.CourseName,
    AVG(r.Marks) AS AverageMarks

FROM Courses c
JOIN Results r
ON c.CourseID = r.CourseID

GROUP BY c.CourseName;
-- =========================================
-- GPA CALCULATION
-- =========================================
SELECT
    StudentID,

    AVG(
        CASE
            WHEN Marks >= 90 THEN 4.0
            WHEN Marks >= 80 THEN 3.0
            WHEN Marks >= 70 THEN 2.0
            ELSE 0.0
        END
    ) AS GPA

FROM Results

GROUP BY StudentID;
-- =========================================
-- ATTENDANCE REPORT
-- =========================================
SELECT
    StudentID,

    SUM(
        CASE
            WHEN Status = 'Present' THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*) AS AttendancePercentage

FROM Attendance

GROUP BY StudentID;
-- =========================================
-- TOTAL CLASSES REPORT
-- =========================================
SELECT
    StudentID,
    COUNT(*) AS TotalClasses

FROM Attendance

GROUP BY StudentID;

-- =========================================
-- TOPPER REPORT
-- =========================================

SELECT TOP 1
    s.StudentName,
    r.Marks

FROM Students s
JOIN Results r
ON s.StudentID = r.StudentID

ORDER BY r.Marks DESC;
-- =========================================
-- STUDENT COUNT BY DEPARTMENT
-- =========================================
SELECT
    d.DepartmentName,
    COUNT(s.StudentID) AS TotalStudents

FROM Departments d
LEFT JOIN Students s
ON d.DepartmentID = s.DepartmentID

GROUP BY d.DepartmentName;
-- =========================================
-- TEACHER COURSE REPORT
-- =========================================
SELECT
    t.TeacherName,
    c.CourseName

FROM Teachers t
JOIN Courses c
ON t.TeacherID = c.TeacherID;
-- =========================================
-- VIEW CREATION
-- =========================================
GO

CREATE VIEW StudentTranscriptView AS

SELECT
    s.StudentName,
    c.CourseName,
    c.CreditHours,
    r.Marks

FROM Students s
JOIN Results r
ON s.StudentID = r.StudentID
JOIN Courses c
ON r.CourseID = c.CourseID;

GO

-- VIEW EXECUTION
SELECT * FROM StudentTranscriptView;

-- =========================================
-- STORED PROCEDURE
-- GPA CALCULATION
-- =========================================
GO

CREATE PROCEDURE CalculateGPA
    @StudentID INT
AS
BEGIN

    SELECT
        StudentID,

        AVG(
            CASE
                WHEN Marks >= 90 THEN 4.0
                WHEN Marks >= 80 THEN 3.0
                WHEN Marks >= 70 THEN 2.0
                ELSE 0.0
            END
        ) AS GPA

    FROM Results

    WHERE StudentID = @StudentID

    GROUP BY StudentID;

END;

GO
-- =========================================
-- STORED PROCEDURE
-- ADD STUDENT
-- =========================================
CREATE PROCEDURE AddStudent
    @StudentName VARCHAR(50),
    @Email VARCHAR(100),
    @DepartmentID INT
AS
BEGIN

    INSERT INTO Students(StudentName, Email, DepartmentID)
    VALUES(@StudentName, @Email, @DepartmentID);

END;

GO
-- =========================================
-- STORED PROCEDURE
-- SEARCH STUDENT
-- =========================================
CREATE PROCEDURE SearchStudent
    @Name VARCHAR(50)
AS
BEGIN

    SELECT *
    FROM Students
    WHERE StudentName LIKE '%' + @Name + '%';

END;

GO
-- =========================================
-- EXECUTE PROCEDURES
-- =========================================
EXEC CalculateGPA @StudentID = 1;

EXEC AddStudent
    @StudentName = 'Zain Ali',
    @Email = 'zain@gmail.com',
    @DepartmentID = 1;

EXEC SearchStudent @Name = 'Ali';
-- =========================================
-- TRANSACTION EXAMPLE
-- =========================================
BEGIN TRANSACTION;

INSERT INTO Students(StudentName, Email, DepartmentID)
VALUES ('Transaction Student', 'transaction@gmail.com', 2);

COMMIT;

-- =========================================
-- FOREIGN KEY TEST
-- THIS SHOULD GIVE ERROR
-- =========================================

/*
INSERT INTO Enrollments(StudentID, CourseID)
VALUES (99, 101);
*/
-- =========================================
-- TRIGGER TEST
-- THIS SHOULD GIVE ERROR
-- =========================================
/*
INSERT INTO Attendance(StudentID, CourseID, Status)
VALUES (1, 103, 'Present');
*/
-- =========================================
-- VIEW ALL TABLES
-- =========================================
SELECT * FROM Departments;
SELECT * FROM Students;
SELECT * FROM Teachers;
SELECT * FROM Courses;
SELECT * FROM Enrollments;
SELECT * FROM Results;
SELECT * FROM Attendance;
-- =========================================
-- END OF PROJECT
-- =========================================
