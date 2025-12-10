--Stage 1: SQL Foundations (Adjusted Exercises)
--🔹 Project 2: Window Functions (Rolling Averages & Analytics)

SELECT FirstName, LastName, Age,------------------------------Rank applicants by age.
       ROW_NUMBER() OVER (ORDER BY Age DESC) AS AgeRank
FROM Applicants;

go
SELECT City, FirstName, LastName, Age,-----------------------------------Rank applicants by age within each city.
       RANK() OVER (PARTITION BY City ORDER BY Age DESC) AS CityAgeRank
FROM Applicants;

go
SELECT Grade, Age,-------------------------------------------------Show each applicant’s age compared to their grade’s average.
       AVG(Age) OVER (PARTITION BY Grade) AS AvgGradeAge
FROM Applicants;

go
SELECT City, Age,--------------------------------------------------------------------------------Rolling average age across applicants.
       AVG(Age) OVER (ORDER BY Age ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS RollingAvgAge
FROM Applicants;

go
SELECT City, Hight,----------------------------------------Divide applicants into 4 quartiles by height.
       NTILE(4) OVER (ORDER BY Hight) AS HightQuartile
FROM Applicants;

go


--Project 3: Joins & Subqueries (Multi‑Table Analysis)
--(Assume Applicants2 table with same schema for practice)

go
SELECT a.StudentID, a.FirstName, a.LastName, a.City, a2.Grade---Applicants matched across two datasets
FROM Applicants a
INNER JOIN Applicants2 a2 ON a.StudentID = a2.StudentID;

go
SELECT FirstName, LastName------------------------------------Applicants older than average.
FROM Applicants
WHERE Age > (SELECT AVG(Age) FROM Applicants);

go
SELECT City, COUNT(*) AS ApplicantCount-----------------------Cities appearing in both tables.
FROM Applicants
WHERE City IN (SELECT City FROM Applicants2)
GROUP BY City;

go
SELECT a.City, a.Grade, COUNT(*) AS ApplicantCount------------City‑grade distribution across both tables.
FROM Applicants a
INNER JOIN Applicants2 a2 ON a.StudentID = a2.StudentID
GROUP BY a.City, a.Grade;

go
SELECT FirstName, LastName, Age--------------------------Applicants(table1)  matching the max age in Applicants2(table2).
FROM Applicants
WHERE Age = (SELECT MAX(Age) FROM Applicants2);



--Project 4: Schema Design (Normalization vs Denormalization)
--(Conceptual + SQL DDL exercises)

CREATE TABLE Applicants_Normalized (----------------Separate core identity info.
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50)
);

CREATE TABLE Applicant_Demographics (--------------Split demographics into a separate table.
    StudentID INT PRIMARY KEY,
    Age INT,
    City VARCHAR(50),
    Gender VARCHAR(10)
);

CREATE TABLE Applicant_PhysicalStats (------------------Normalize physical stats.
    StudentID INT PRIMARY KEY,
    Height INT,
    Weight INT,
    Eye_Colour VARCHAR(20)
);

--Denormalized table, this is example only, because table already exists and this is info only for denormalize & denormalize
CREATE TABLE Applicants (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Age INT,
    City VARCHAR(50),
    Grade VARCHAR(5),
    Height INT,
    Weight INT,
    Eye_Colour VARCHAR(20),
    Gender VARCHAR(10)
);

-----------------------------------------------Command for Normalized table----------------------------------------------------------
-- Identity
CREATE TABLE Applicants (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50)
);

-- Demographics
CREATE TABLE Demographics (
    StudentID INT PRIMARY KEY,
    Age INT,
    City VARCHAR(50),
    Gender VARCHAR(10),
    FOREIGN KEY (StudentID) REFERENCES Applicants(StudentID)
);

-- Physical Stats
CREATE TABLE PhysicalStats (
    StudentID INT PRIMARY KEY,
    Height INT,
    Weight INT,
    Eye_Colour VARCHAR(20),
    FOREIGN KEY (StudentID) REFERENCES Applicants(StudentID)
);

-- Grades Lookup
CREATE TABLE Grades (
    GradeCode VARCHAR(5) PRIMARY KEY,
    Description VARCHAR(50)
);

-- Applicant Grade Mapping
CREATE TABLE ApplicantGrades (
    StudentID INT,
    GradeCode VARCHAR(5),
    FOREIGN KEY (StudentID) REFERENCES Applicants(StudentID),
    FOREIGN KEY (GradeCode) REFERENCES Grades(GradeCode)
);

go
SELECT a.StudentID, a.FirstName, a.LastName,---------“joining with conditions” intuition comes in — normalization requires JOINs to recombine data.
       d.Age, d.City, d.Gender,
       p.Height, p.Weight, p.Eye_Colour,
       g.Description AS GradeDescription
FROM Applicants a
INNER JOIN Demographics d ON a.StudentID = d.StudentID
INNER JOIN PhysicalStats p ON a.StudentID = p.StudentID
INNER JOIN ApplicantGrades ag ON a.StudentID = ag.StudentID
INNER JOIN Grades g ON ag.GradeCode = g.GradeCode;

-------------------------------------------If performance or simplicity is more important than storage efficiency, than keep table denormalized!
CREATE TABLE Applicants_Denormalized (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Age INT,
    City VARCHAR(50),
    Gender VARCHAR(10),
    Height INT,
    Weight INT,
    Eye_Colour VARCHAR(20),
    GradeCode VARCHAR(5),
    GradeDescription VARCHAR(50)
);

-- For SQL Server-------------------------how to check primary keys & foreign keys
SELECT 
    fk.name AS FK_Name,
    tp.name AS ParentTable,
    cp.name AS ParentColumn,
    tr.name AS ReferencedTable,
    cr.name AS ReferencedColumn
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
JOIN sys.tables tp ON fkc.parent_object_id = tp.object_id
JOIN sys.columns cp ON fkc.parent_object_id = cp.object_id AND fkc.parent_column_id = cp.column_id
JOIN sys.tables tr ON fkc.referenced_object_id = tr.object_id
JOIN sys.columns cr ON fkc.referenced_object_id = cr.object_id AND fkc.referenced_column_id = cr.column_id;


------------Checking Table Types-------------------
--•	PK check = uniqueness test.
--•	FK check = existence test (does the value exist in the referenced table?).



SELECT t.name AS TableName-- checking primary tables
FROM sys.tables t
WHERE NOT EXISTS (
    SELECT 1 FROM sys.foreign_keys fk
    WHERE fk.parent_object_id = t.object_id
);

SELECT t.name AS DependentTable, fk.name AS FK_Name, rt.name AS ReferencedTable----- checking secondary table/ referenced table
FROM sys.foreign_keys fk
JOIN sys.tables t ON fk.parent_object_id = t.object_id
JOIN sys.tables rt ON fk.referenced_object_id = rt.object_id;

SELECT t.name AS BridgeTable -------checking bridge table
FROM sys.tables t
JOIN sys.indexes i ON t.object_id = i.object_id
WHERE i.is_primary_key = 1
  AND EXISTS (SELECT 1 FROM sys.foreign_keys fk WHERE fk.parent_object_id = t.object_id)
  AND (SELECT COUNT(*) FROM sys.foreign_keys fk WHERE fk.parent_object_id = t.object_id) >= 2;


 -- Project 5 — Exercises on Indexing & Query Optimization
--🔹 Exercise 1: Baseline Query Performance

