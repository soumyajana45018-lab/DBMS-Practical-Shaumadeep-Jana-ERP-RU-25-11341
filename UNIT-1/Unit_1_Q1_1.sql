-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 1
-- Question Number: 1.1
-- Practical Title: University Database Blueprint

CREATE TABLE Department (
    Department_ID INT PRIMARY KEY,
    Department_Name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Student (
    Student_ID INT PRIMARY KEY,
    Student_Name VARCHAR(100) NOT NULL,
    Email VARCHAR(120) UNIQUE,
    Date_Of_Birth DATE,
    Department_ID INT REFERENCES Department(Department_ID)
);

CREATE TABLE Course (
    Course_ID INT PRIMARY KEY,
    Course_Name VARCHAR(100) NOT NULL,
    Credits INT NOT NULL CHECK (Credits BETWEEN 1 AND 6),
    Department_ID INT NOT NULL REFERENCES Department(Department_ID)
);

CREATE TABLE Enrollment (
    Student_ID INT REFERENCES Student(Student_ID),
    Course_ID INT REFERENCES Course(Course_ID),
    Semester INT NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    Academic_Year VARCHAR(9) NOT NULL,
    Grade VARCHAR(2),
    PRIMARY KEY (Student_ID, Course_ID, Semester, Academic_Year)
);

INSERT INTO Department VALUES
(10, 'Computer Science'),
(20, 'Information Technology');

INSERT INTO Student VALUES
(1001, 'Aarav Sharma', 'aarav@example.com', '2005-04-12', 10),
(1002, 'Diya Sen', 'diya@example.com', '2005-08-20', 20);

INSERT INTO Course VALUES
(501, 'Database Management Systems', 4, 10),
(502, 'Data Structures', 4, 10),
(503, 'Web Technology', 3, 20);

INSERT INTO Enrollment VALUES
(1001, 501, 3, '2026-2027', 'A'),
(1001, 502, 3, '2026-2027', 'B+'),
(1002, 503, 3, '2026-2027', 'A');

-- Example student-facing view: only non-sensitive academic details.
CREATE VIEW Student_Course_View AS
SELECT s.Student_ID, s.Student_Name, c.Course_Name,
       e.Semester, e.Academic_Year, e.Grade
FROM Student s
JOIN Enrollment e ON e.Student_ID = s.Student_ID
JOIN Course c ON c.Course_ID = e.Course_ID;

SELECT * FROM Student_Course_View ORDER BY Student_ID, Course_Name;
