-- ============================================
-- 1. CREATE DATABASE & SCHEMA
-- ============================================

-- Create database
CREATE DATABASE healthcare_dw;

-- Use database
USE DATABASE healthcare_dw;

-- Create schema
CREATE SCHEMA healthcare_schema;

-- Use schema
USE SCHEMA healthcare_schema;


-- ============================================
-- 2. CREATE DIMENSION TABLES
-- ============================================

-- Patient Dimension Table
-- Stores patient details
CREATE TABLE dim_patient (
    patient_id INT PRIMARY KEY,
    patient_name STRING,
    age INT,
    gender STRING,
    city STRING
);

-- Doctor Dimension Table
-- Stores doctor details
CREATE TABLE dim_doctor (
    doctor_id INT PRIMARY KEY,
    doctor_name STRING,
    specialization STRING
);

-- Date Dimension Table
-- Stores date-related attributes
CREATE TABLE dim_date (
    date_id INT PRIMARY KEY,
    full_date DATE,
    day INT,
    month INT,
    year INT
);


-- ============================================
-- 3. CREATE FACT TABLE
-- ============================================

-- Appointment Fact Table
-- Stores transactional data (facts/measures)
CREATE TABLE fact_appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    date_id INT,
    treatment_cost NUMBER(10,2),

    -- Foreign key relationships
    FOREIGN KEY (patient_id) REFERENCES dim_patient(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES dim_doctor(doctor_id),
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id)
);


-- ============================================
-- 4. INSERT SAMPLE DATA
-- ============================================

-- Insert into Patient Dimension
INSERT INTO dim_patient VALUES
(1, 'Rahul Sharma', 30, 'M', 'Delhi'),
(2, 'Anita Verma', 25, 'F', 'Mumbai'),
(3, 'Amit Das', 40, 'M', 'Kolkata');

-- Insert into Doctor Dimension
INSERT INTO dim_doctor VALUES
(101, 'Dr. Mehta', 'Cardiology'),
(102, 'Dr. Singh', 'Dermatology'),
(103, 'Dr. Roy', 'Neurology');

-- Insert into Date Dimension
INSERT INTO dim_date VALUES
(1001, '2025-01-10', 10, 1, 2025),
(1002, '2025-01-11', 11, 1, 2025),
(1003, '2025-02-05', 5, 2, 2025);

-- Insert into Fact Table
INSERT INTO fact_appointment VALUES
(1, 1, 101, 1001, 5000),
(2, 2, 102, 1002, 2000),
(3, 1, 101, 1002, 7000),
(4, 3, 103, 1003, 9000),
(5, 2, 101, 1003, 3000);


-- ============================================
-- 5. ANALYTICAL QUERIES
-- ============================================

-- 5.1 Total Revenue
SELECT SUM(treatment_cost) AS total_revenue
FROM fact_appointment;


-- 5.2 Revenue by Doctor
SELECT 
    d.doctor_name,
    SUM(f.treatment_cost) AS total_revenue
FROM fact_appointment f
JOIN dim_doctor d ON f.doctor_id = d.doctor_id
GROUP BY d.doctor_name
ORDER BY total_revenue DESC;


-- 5.3 Revenue by Month
SELECT 
    dt.year,
    dt.month,
    SUM(f.treatment_cost) AS monthly_revenue
FROM fact_appointment f
JOIN dim_date dt ON f.date_id = dt.date_id
GROUP BY dt.year, dt.month
ORDER BY dt.year, dt.month;


-- 5.4 Top Spending Patients
SELECT 
    p.patient_name,
    SUM(f.treatment_cost) AS total_spent
FROM fact_appointment f
JOIN dim_patient p ON f.patient_id = p.patient_id
GROUP BY p.patient_name
ORDER BY total_spent DESC;


-- 5.5 Most Popular Doctor (by number of appointments)
SELECT 
    d.doctor_name,
    COUNT(*) AS total_appointments
FROM fact_appointment f
JOIN dim_doctor d ON f.doctor_id = d.doctor_id
GROUP BY d.doctor_name
ORDER BY total_appointments DESC;


-- 5.6 Average Treatment Cost by Specialization
SELECT 
    d.specialization,
    AVG(f.treatment_cost) AS avg_cost
FROM fact_appointment f
JOIN dim_doctor d ON f.doctor_id = d.doctor_id
GROUP BY d.specialization;


-- ============================================
-- END OF SCRIPT
-- ============================================
