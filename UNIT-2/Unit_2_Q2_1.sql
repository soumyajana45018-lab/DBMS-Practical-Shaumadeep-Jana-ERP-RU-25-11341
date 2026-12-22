-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 2
-- Question Number: 2.1
-- Practical Title: ER Model for a Campus Placement System

CREATE TABLE Department (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(15),
    date_of_birth DATE,
    department_id INT NOT NULL REFERENCES Department(department_id)
);

CREATE TABLE Company (
    company_id INT PRIMARY KEY,
    company_name VARCHAR(120) NOT NULL,
    industry VARCHAR(80)
);

CREATE TABLE Job (
    job_id INT PRIMARY KEY,
    company_id INT NOT NULL REFERENCES Company(company_id),
    job_title VARCHAR(100) NOT NULL,
    package NUMERIC(10,2) CHECK (package >= 0),
    location VARCHAR(100)
);

CREATE TABLE Application (
    application_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES Student(student_id),
    job_id INT NOT NULL REFERENCES Job(job_id),
    applied_on DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'Applied'
        CHECK (status IN ('Applied', 'Shortlisted', 'Selected', 'Rejected')),
    UNIQUE (student_id, job_id)
);

CREATE TABLE Interview (
    interview_id INT PRIMARY KEY,
    application_id INT NOT NULL REFERENCES Application(application_id),
    interview_date TIMESTAMP NOT NULL,
    round_name VARCHAR(50) NOT NULL,
    result VARCHAR(20)
);

CREATE TABLE Student_Skill (
    student_id INT REFERENCES Student(student_id),
    skill VARCHAR(60) NOT NULL,
    PRIMARY KEY (student_id, skill)
);

INSERT INTO Department VALUES (1, 'Computer Science'), (2, 'Information Technology');
INSERT INTO Student VALUES
(101, 'Shaumadeep', 'Jana', 'shaumadeep@example.com', '9000000001', '2005-01-15', 1),
(102, 'Riya', 'Das', 'riya@example.com', '9000000002', '2005-06-11', 2);
INSERT INTO Company VALUES (10, 'TechNova', 'Information Technology'), (20, 'DataWorks', 'Analytics');
INSERT INTO Job VALUES
(100, 10, 'Software Developer', 450000, 'Kolkata'),
(200, 20, 'Data Analyst', 400000, 'Bengaluru');
INSERT INTO Application VALUES
(1000, 101, 100, CURRENT_DATE, 'Shortlisted'),
(2000, 102, 200, CURRENT_DATE, 'Applied');
INSERT INTO Interview VALUES
(5000, 1000, CURRENT_TIMESTAMP + INTERVAL '2 days', 'Technical', 'Pending');
INSERT INTO Student_Skill VALUES (101, 'SQL'), (101, 'Java'), (102, 'Python');

SELECT s.student_id, s.first_name, j.job_title, c.company_name, a.status
FROM Application a
JOIN Student s ON s.student_id = a.student_id
JOIN Job j ON j.job_id = a.job_id
JOIN Company c ON c.company_id = j.company_id
ORDER BY s.student_id;
