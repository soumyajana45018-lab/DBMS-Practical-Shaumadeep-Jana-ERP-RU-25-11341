-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE Subject (
    subject_id INT PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Exam (
    exam_id INT PRIMARY KEY,
    subject_id INT NOT NULL REFERENCES Subject(subject_id),
    exam_date DATE NOT NULL,
    total_marks INT NOT NULL CHECK (total_marks > 0)
);

CREATE TABLE Question (
    question_id INT PRIMARY KEY,
    exam_id INT NOT NULL REFERENCES Exam(exam_id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    max_marks INT NOT NULL CHECK (max_marks > 0)
);

CREATE TABLE Student_Response (
    response_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES Student(student_id),
    question_id INT NOT NULL REFERENCES Question(question_id),
    answer_text TEXT,
    marks_awarded NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (marks_awarded >= 0),
    UNIQUE (student_id, question_id)
);

INSERT INTO Student VALUES
(1, 'Aarav Sharma', 'aarav@example.com'),
(2, 'Diya Sen', 'diya@example.com');
INSERT INTO Subject VALUES (10, 'DBMS'), (20, 'Computer Networks');
INSERT INTO Exam VALUES (100, 10, '2026-12-28', 100);
INSERT INTO Question VALUES
(1001, 100, 'Define a primary key.', 5),
(1002, 100, 'Explain referential integrity.', 10);
INSERT INTO Student_Response VALUES
(5001, 1, 1001, 'A key that uniquely identifies each row.', 5),
(5002, 2, 1001, 'A unique identifier for a record.', 4);

-- Valid joined report.
SELECT s.student_name, sub.subject_name, e.exam_date,
       q.question_id, r.marks_awarded
FROM Student_Response r
JOIN Student s ON s.student_id = r.student_id
JOIN Question q ON q.question_id = r.question_id
JOIN Exam e ON e.exam_id = q.exam_id
JOIN Subject sub ON sub.subject_id = e.subject_id
ORDER BY s.student_id, q.question_id;

-- Invalid examples (run separately to observe the constraint errors):
-- INSERT INTO Exam VALUES (101, 999, '2026-12-30', 100);
-- Rejected: subject_id 999 does not exist.
-- INSERT INTO Exam VALUES (102, 10, '2026-12-30', -10);
-- Rejected: total_marks must be greater than zero.
-- INSERT INTO Student VALUES (3, 'Duplicate Email', 'aarav@example.com');
-- Rejected: email must be unique.
