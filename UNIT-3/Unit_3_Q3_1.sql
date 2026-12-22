-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML & Constraints

DROP TABLE IF EXISTS Enrollment, Course, Faculty, Student, Department CASCADE;

CREATE TABLE Department (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    department_id INT NOT NULL REFERENCES Department(department_id)
);

CREATE TABLE Faculty (
    faculty_id INT PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    department_id INT NOT NULL REFERENCES Department(department_id)
);

CREATE TABLE Course (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    department_id INT NOT NULL REFERENCES Department(department_id),
    faculty_id INT NOT NULL REFERENCES Faculty(faculty_id)
);

CREATE TABLE Enrollment (
    enrollment_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES Student(student_id),
    course_id INT NOT NULL REFERENCES Course(course_id),
    semester INT NOT NULL CHECK (semester BETWEEN 1 AND 8),
    grade VARCHAR(2),
    UNIQUE (student_id, course_id, semester)
);

INSERT INTO Department VALUES
(1, 'Computer Science'), (2, 'Information Technology'), (3, 'Electronics');

INSERT INTO Student VALUES
(101, 'Aarav Sharma', 'aarav@college.edu', 1),
(102, 'Diya Sen', 'diya@college.edu', 1),
(103, 'Rohan Das', 'rohan@college.edu', 2),
(104, 'Isha Roy', 'isha@college.edu', 2),
(105, 'Kabir Singh', 'kabir@college.edu', 3),
(106, 'Mira Paul', 'mira@college.edu', 3),
(107, 'Arjun Bose', 'arjun@college.edu', 1),
(108, 'Tara Ghosh', 'tara@college.edu', 2);

INSERT INTO Faculty VALUES
(201, 'Dr. Anil Kumar', 'anil@college.edu', 1),
(202, 'Dr. Rina Sen', 'rina@college.edu', 2),
(203, 'Prof. Mohan Das', 'mohan@college.edu', 3),
(204, 'Prof. Neha Roy', 'neha@college.edu', 1);

INSERT INTO Course VALUES
(301, 'DBMS', 4, 1, 201),
(302, 'Data Structures', 4, 1, 204),
(303, 'Computer Networks', 3, 2, 202),
(304, 'Web Technology', 3, 2, 202),
(305, 'Digital Electronics', 4, 3, 203),
(306, 'Programming in Python', 3, 1, 201);

INSERT INTO Enrollment VALUES
(1,101,301,3,'A'), (2,102,301,3,'B+'), (3,103,303,3,'A'),
(4,104,304,3,'B'), (5,105,305,3,'A'), (6,106,305,3,'B+'),
(7,107,302,3,'A'), (8,108,303,3,'A'),
(9,101,306,3,'A'), (10,102,302,3,'B'),
(11,103,304,3,'A'), (12,104,303,3,'B+');

-- ALTER operation
ALTER TABLE Student ADD COLUMN phone VARCHAR(15);
UPDATE Student SET phone = '9000000' || student_id::TEXT;

-- UPDATE operation
UPDATE Course SET credits = 4 WHERE course_id = 304;

-- Safe DELETE: remove one enrollment row only.
DELETE FROM Enrollment WHERE enrollment_id = 12;

-- Constraint demonstration: uncomment separately to observe rejection.
-- INSERT INTO Student VALUES (109, 'Invalid Student', 'aarav@college.edu', 1, NULL);
-- INSERT INTO Course VALUES (399, 'Invalid Course', 9, 1, 201);

-- Verification counts
SELECT 'Department' AS table_name, COUNT(*) AS total FROM Department
UNION ALL SELECT 'Student', COUNT(*) FROM Student
UNION ALL SELECT 'Faculty', COUNT(*) FROM Faculty
UNION ALL SELECT 'Course', COUNT(*) FROM Course
UNION ALL SELECT 'Enrollment', COUNT(*) FROM Enrollment;

SELECT s.student_name, c.course_name, e.semester, e.grade
FROM Enrollment e
JOIN Student s ON s.student_id = e.student_id
JOIN Course c ON c.course_id = e.course_id
ORDER BY s.student_id, c.course_id;
