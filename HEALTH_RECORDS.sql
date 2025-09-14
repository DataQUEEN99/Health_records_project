-- 1. Patients
CREATE TABLE patients (
    patient_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    date_of_birth DATE,
    gender VARCHAR(10),
    contact_number VARCHAR(15)
);

-- 2. Departments
CREATE TABLE departments (
    dept_id SERIAL PRIMARY KEY,
    dept_name VARCHAR(100)
);

-- 3. Doctors
CREATE TABLE doctors (
    doctor_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(100),
    dept_id INT REFERENCES departments(dept_id)
);

-- 4. Staff
CREATE TABLE staff (
    staff_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    role VARCHAR(50)
);

-- 5. Appointments
CREATE TABLE appointments (
    appt_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    doctor_id INT REFERENCES doctors(doctor_id),
    appt_date TIMESTAMP,
    status VARCHAR(20) CHECK (status IN ('Scheduled','Completed','Cancelled'))
);

-- 6. Visits
CREATE TABLE visits (
    visit_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    doctor_id INT REFERENCES doctors(doctor_id),
    visit_date DATE,
    diagnosis VARCHAR(255),
    treatment TEXT
);

-- 7. Lab Tests
CREATE TABLE lab_tests (
    test_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    staff_id INT REFERENCES staff(staff_id),
    test_name VARCHAR(100),
    test_date DATE,
    result VARCHAR(100)
);

-- 8. Medications
CREATE TABLE medications (
    med_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    medication_name VARCHAR(100),
    dosage VARCHAR(50),
    start_date DATE,
    end_date DATE
);

-- 9. Insurance
CREATE TABLE insurance (
    insurance_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    provider_name VARCHAR(100),
    policy_number VARCHAR(50),
    coverage_amount DECIMAL(10,2)
);

-- 10. Billing
CREATE TABLE billing (
    bill_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    visit_id INT REFERENCES visits(visit_id),
    amount DECIMAL(10,2),
    payment_status VARCHAR(20) CHECK (payment_status IN ('Paid','Pending'))
);



--insert values--
-- Departments
INSERT INTO departments (dept_name) VALUES
('Cardiology'), ('Neurology'), ('Oncology');

-- Doctors (link to departments)
INSERT INTO doctors (first_name, last_name, specialization, dept_id)
VALUES
('Meera','Singh','Cardiologist',1),
('Raj','Gupta','Neurologist',2),
('Anil','Kumar','Oncologist',3);

-- Patients
INSERT INTO patients (first_name, last_name, date_of_birth, gender, contact_number)
VALUES
('Amit','Sharma','1990-05-12','Male','9876543210'),
('Priya','Verma','1985-08-23','Female','9123456780'),
('Rohan','Patel','2000-02-10','Male','9988776655'),
('Neha','Singh','1995-12-05','Female','9112233445');

-- Staff
INSERT INTO staff (first_name, last_name, role)
VALUES
('Sita','Rao','Nurse'),
('Vikas','Mehta','Technician'),
('Pooja','Nair','Receptionist');

SELECT * FROM doctors;
SELECT * FROM patients;
SELECT * FROM staff;


-- Appointments
INSERT INTO appointments (patient_id, doctor_id, appt_date, status)
VALUES
(1, 1, '2024-01-09 10:30:00', 'Completed'),
(2, 2, '2024-02-14 11:00:00', 'Completed'),
(3, 1, '2024-03-19 14:00:00', 'Scheduled'),
(4, 3, '2024-03-22 15:00:00', 'Cancelled');

-- Visits
INSERT INTO visits (patient_id, doctor_id, visit_date, diagnosis, treatment)
VALUES
(1, 1, '2024-01-10', 'Hypertension', 'Prescribed BP medicine'),
(2, 2, '2024-02-15', 'Migraine', 'Advised MRI Scan'),
(4, 3, '2024-03-21', 'Lung Cancer', 'Chemotherapy Cycle 1');

-- Lab Tests
INSERT INTO lab_tests (patient_id, staff_id, test_name, test_date, result)
VALUES
(1, 2, 'Blood Test', '2024-01-11', 'Normal'),
(2, 2, 'MRI Scan', '2024-02-16', 'Minor Issues');

-- Medications
INSERT INTO medications (patient_id, medication_name, dosage, start_date, end_date)
VALUES
(1, 'Amlodipine', '5mg', '2024-01-11', '2024-02-11'),
(2, 'Paracetamol', '500mg', '2024-02-15', '2024-02-20'),
(4, 'Cisplatin', '70mg', '2024-03-22', '2024-04-22');

-- Insurance
INSERT INTO insurance (patient_id, provider_name, policy_number, coverage_amount)
VALUES
(1, 'LIC Health', 'POL123', 50000.00),
(2, 'Star Health', 'POL456', 100000.00),
(3, 'ICICI Lombard', 'POL789', 75000.00);

-- Billing (after visits exist)
INSERT INTO billing (patient_id, visit_id, amount, payment_status)
VALUES
(1, 1, 2500.00, 'Paid'),
(2, 2, 5000.00, 'Pending'),
(4, 3, 12000.00, 'Paid');


SELECT * FROM patients;
SELECT * FROM doctors;
SELECT * FROM visits;
SELECT * FROM appointments;
SELECT * FROM billing;



--queries-
--Total number of patients
SELECT COUNT(*) AS total_patients
FROM patients;


--Total number of doctors per department
SELECT d.dept_name, COUNT(*) AS num_doctors
FROM doctors doc
JOIN departments d ON doc.dept_id = d.dept_id
GROUP BY d.dept_name;

--List of upcoming appointments
SELECT a.appt_id, p.first_name || ' ' || p.last_name AS patient_name,
       doc.first_name || ' ' || doc.last_name AS doctor_name,
       a.appt_date, a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors doc ON a.doctor_id = doc.doctor_id
WHERE a.status = 'Scheduled'
ORDER BY a.appt_date;

--Number of visits per doctor
SELECT doc.first_name || ' ' || doc.last_name AS doctor_name,
       COUNT(*) AS total_visits
FROM visits v
JOIN doctors doc ON v.doctor_id = doc.doctor_id
GROUP BY doc.first_name, doc.last_name;

--Average billing amount per visit
SELECT AVG(amount) AS average_bill
FROM billing;

--Patients with multiple visits
SELECT p.first_name || ' ' || p.last_name AS patient_name,
       COUNT(*) AS visit_count
FROM visits v
JOIN patients p ON v.patient_id = p.patient_id
GROUP BY p.first_name, p.last_name
HAVING COUNT(*) > 1;



--Total revenue per doctor
SELECT doc.first_name || ' ' || doc.last_name AS doctor_name,
       SUM(b.amount) AS total_revenue
FROM billing b
JOIN visits v ON b.visit_id = v.visit_id
JOIN doctors doc ON v.doctor_id = doc.doctor_id
GROUP BY doc.first_name, doc.last_name
ORDER BY total_revenue DESC;

--Most common diagnosis
SELECT diagnosis, COUNT(*) AS count
FROM visits
GROUP BY diagnosis
ORDER BY count DESC
LIMIT 5;

--Patients with pending bills
SELECT p.first_name || ' ' || p.last_name AS patient_name,
       b.amount, b.payment_status
FROM billing b
JOIN patients p ON b.patient_id = p.patient_id
WHERE b.payment_status = 'Pending';


-- Lab tests performed per staff
SELECT s.first_name || ' ' || s.last_name AS staff_name,
       COUNT(*) AS tests_performed
FROM lab_tests lt
JOIN staff s ON lt.staff_id = s.staff_id
GROUP BY s.first_name, s.last_name;


--Medications per patient
SELECT p.first_name || ' ' || p.last_name AS patient_name,
       COUNT(*) AS meds_count
FROM medications m
JOIN patients p ON m.patient_id = p.patient_id
GROUP BY p.first_name, p.last_name;

--Total coverage by insurance provider
SELECT provider_name, SUM(coverage_amount) AS total_coverage
FROM insurance
GROUP BY provider_name;

--Appointments per department
SELECT d.dept_name, COUNT(a.appt_id) AS total_appointments
FROM appointments a
JOIN doctors doc ON a.doctor_id = doc.doctor_id
JOIN departments d ON doc.dept_id = d.dept_id
GROUP BY d.dept_name;

--SELECT d.dept_name, SUM(b.amount) AS total_revenue
FROM billing b
JOIN visits v ON b.visit_id = v.visit_id
JOIN doctors doc ON v.doctor_id = doc.doctor_id
JOIN departments d ON doc.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY total_revenue DESC;

--Patients with lab tests in the last month
SELECT d.dept_name, SUM(b.amount) AS total_revenue
FROM billing b
JOIN visits v ON b.visit_id = v.visit_id
JOIN doctors doc ON v.doctor_id = doc.doctor_id
JOIN departments d ON doc.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY total_revenue DESC;
