-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic

CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    date_of_birth DATE
);

CREATE TABLE Doctor (
    doctor_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(80) NOT NULL
);

CREATE TABLE Appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES Patient(patient_id),
    doctor_id INT NOT NULL REFERENCES Doctor(doctor_id),
    appointment_time TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
        CHECK (status IN ('Scheduled', 'Completed', 'Cancelled'))
);

CREATE TABLE Prescription (
    prescription_id INT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE REFERENCES Appointment(appointment_id),
    medicines TEXT NOT NULL,
    notes TEXT
);

CREATE TABLE Bill (
    bill_id INT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE REFERENCES Appointment(appointment_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Unpaid'
        CHECK (payment_status IN ('Unpaid', 'Paid', 'Partially Paid'))
);

INSERT INTO Patient VALUES
(1, 'Ananya Das', '9876543210', '2002-05-10'),
(2, 'Rahul Roy', '9876543211', '1998-11-22');

INSERT INTO Doctor VALUES
(101, 'Dr. Meera Sen', 'General Medicine'),
(102, 'Dr. Arjun Paul', 'Dermatology');

INSERT INTO Appointment VALUES
(1001, 1, 101, '2026-12-23 10:00:00', 'Scheduled'),
(1002, 2, 102, '2026-12-23 11:30:00', 'Completed');

INSERT INTO Prescription VALUES
(501, 1002, 'Apply prescribed ointment twice daily', 'Follow up after one week');

INSERT INTO Bill VALUES
(801, 1001, 500.00, 'Unpaid'),
(802, 1002, 750.00, 'Paid');

SELECT a.appointment_id, p.full_name AS patient,
       d.full_name AS doctor, d.specialization,
       a.appointment_time, a.status
FROM Appointment a
JOIN Patient p ON p.patient_id = a.patient_id
JOIN Doctor d ON d.doctor_id = a.doctor_id
ORDER BY a.appointment_time;

SELECT b.bill_id, p.full_name, b.amount, b.payment_status
FROM Bill b
JOIN Appointment a ON a.appointment_id = b.appointment_id
JOIN Patient p ON p.patient_id = a.patient_id;
