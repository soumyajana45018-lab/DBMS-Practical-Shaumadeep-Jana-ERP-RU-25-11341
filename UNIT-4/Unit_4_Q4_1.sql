-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer

-- The following SQL models the example relation and demonstrates the
-- chosen composite key. Functional-dependency closure is explained in
-- Practical_Writeup.md because FDs are conceptual schema rules.

CREATE TABLE University_Record (
    student_id INT NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    dept_name VARCHAR(80) NOT NULL,
    course_id INT NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    faculty_id INT NOT NULL,
    faculty_name VARCHAR(100) NOT NULL,
    grade VARCHAR(2),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO University_Record VALUES
(101,'Aarav Sharma',10,'Computer Science',501,'DBMS',201,'Dr. Anil Kumar','A'),
(101,'Aarav Sharma',10,'Computer Science',502,'Data Structures',202,'Dr. Rina Sen','B+'),
(102,'Diya Sen',20,'Information Technology',501,'DBMS',201,'Dr. Anil Kumar','A');

-- Closure result represented by the complete row for the selected key.
SELECT *
FROM University_Record
WHERE student_id = 101 AND course_id = 501;

-- Verify that the selected composite key is unique.
SELECT student_id, course_id, COUNT(*) AS occurrences
FROM University_Record
GROUP BY student_id, course_id
HAVING COUNT(*) > 1;
