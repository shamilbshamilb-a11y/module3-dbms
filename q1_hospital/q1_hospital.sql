
-- DBMS MODULE 3 ASSIGNMENT
-- QUESTION 1: HOSPITAL MANAGEMENT
-- MySQL 8.0+

-- Task 1: Create and select database
CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;

-- Remove old tables if they exist
DROP TABLE IF EXISTS doctor_camp;
DROP TABLE IF EXISTS camps;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;

-- Task 2: Create tables

CREATE TABLE departments (
    dept_id VARCHAR(10) PRIMARY KEY,
    dept_name VARCHAR(50),
    floor_no INT
);

CREATE TABLE doctors (
    doc_id VARCHAR(10) PRIMARY KEY,
    doc_name VARCHAR(50),
    dept_id VARCHAR(10),
    senior_id VARCHAR(10),
    consult_fee DECIMAL(10,2),
    city VARCHAR(50),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (senior_id) REFERENCES doctors(doc_id)
);

CREATE TABLE camps (
    camp_id VARCHAR(10) PRIMARY KEY,
    dept_id VARCHAR(10),
    camp_name VARCHAR(100),
    city VARCHAR(50),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE doctor_camp (
    doc_id VARCHAR(10),
    camp_id VARCHAR(10),
    hours INT,
    PRIMARY KEY (doc_id, camp_id),
    FOREIGN KEY (doc_id) REFERENCES doctors(doc_id),
    FOREIGN KEY (camp_id) REFERENCES camps(camp_id)
);

-- Task 3: Insert all records

INSERT INTO departments VALUES
('D01', 'Cardiology', 1),
('D02', 'Orthopedics', 2),
('D03', 'Pediatrics', 3),
('D04', 'Radiology', 4),
('D05', 'Neurology', 5);

INSERT INTO doctors VALUES
('DR01', 'Meera', 'D01', NULL, 900, 'Kochi'),
('DR02', 'Rahul', 'D01', 'DR01', 700, 'Thrissur'),
('DR03', 'Sneha', 'D02', NULL, 800, 'Kottayam'),
('DR04', 'Arjun', 'D03', 'DR03', 600, 'Kochi'),
('DR05', 'Tina', 'D03', 'DR04', 650, 'Aluva'),
('DR06', 'Imran', NULL, NULL, 500, 'Kochi');

INSERT INTO camps VALUES
('CP01', 'D01', 'Cardiac Checkup Camp', 'Kochi'),
('CP02', 'D02', 'Bone Density Camp', 'Thrissur'),
('CP03', 'D03', 'Child Vaccination Drive', 'Kottayam'),
('CP04', 'D03', 'Brain Health Study', 'Kochi');

INSERT INTO doctor_camp VALUES
('DR01', 'CP01', 10),
('DR02', 'CP01', 8),
('DR03', 'CP02', 12),
('DR04', 'CP03', 15),
('DR06', 'CP04', 6);

-- Task 4: INNER JOIN
SELECT d.doc_name, dep.dept_name
FROM doctors d
INNER JOIN departments dep
ON d.dept_id = dep.dept_id;

-- Task 5: LEFT JOIN
SELECT d.doc_name, dep.dept_name
FROM doctors d
LEFT JOIN departments dep
ON d.dept_id = dep.dept_id;

-- Task 6: RIGHT JOIN
SELECT dep.dept_name, d.doc_name
FROM doctors d
RIGHT JOIN departments dep
ON d.dept_id = dep.dept_id;

-- Task 7: FULL OUTER JOIN equivalent using UNION ALL
SELECT dep.dept_name, d.doc_name
FROM departments dep
LEFT JOIN doctors d
ON dep.dept_id = d.dept_id

UNION ALL

SELECT dep.dept_name, d.doc_name
FROM doctors d
LEFT JOIN departments dep
ON d.dept_id = dep.dept_id
WHERE dep.dept_id IS NULL;

-- Task 8: SELF JOIN
SELECT d.doc_name AS doctor_name,
       s.doc_name AS senior_name
FROM doctors d
LEFT JOIN doctors s
ON d.senior_id = s.doc_id;

-- Task 9: CROSS JOIN
SELECT dep.dept_name, c.camp_name
FROM departments dep
CROSS JOIN camps c;

-- Task 10: Subquery in WHERE
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > (
    SELECT AVG(consult_fee)
    FROM doctors
);

-- Task 11: Subquery in FROM
SELECT dep.dept_name, avg_dept.avg_fee
FROM (
    SELECT dept_id, AVG(consult_fee) AS avg_fee
    FROM doctors
    WHERE dept_id IS NOT NULL
    GROUP BY dept_id
) AS avg_dept
INNER JOIN departments dep
ON avg_dept.dept_id = dep.dept_id
WHERE avg_dept.avg_fee > 650;

-- Task 12: Subquery in SELECT
SELECT dep.dept_name,
       (
           SELECT COUNT(*)
           FROM doctors d
           WHERE d.dept_id = dep.dept_id
       ) AS doctor_count
FROM departments dep;

-- Task 13: Correlated subquery
SELECT d.doc_name, d.consult_fee, d.dept_id
FROM doctors d
WHERE d.dept_id IS NOT NULL
AND d.consult_fee > (
    SELECT AVG(d2.consult_fee)
    FROM doctors d2
    WHERE d2.dept_id = d.dept_id
);

-- Task 14: EXISTS
SELECT dept_name
FROM departments dep
WHERE EXISTS (
    SELECT 1
    FROM doctors d
    WHERE d.dept_id = dep.dept_id
);

-- Task 14: NOT EXISTS
SELECT dept_name
FROM departments dep
WHERE NOT EXISTS (
    SELECT 1
    FROM doctors d
    WHERE d.dept_id = dep.dept_id
);

-- Task 15: ANY
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > ANY (
    SELECT consult_fee
    FROM doctors
    WHERE dept_id = 'D02'
);

-- Task 16: ALL
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > ALL (
    SELECT consult_fee
    FROM doctors
    WHERE dept_id = 'D02'
);

-- Task 17: UNION
SELECT dept_id FROM doctors
UNION
SELECT dept_id FROM camps;

-- Task 17: UNION ALL
SELECT dept_id FROM doctors
UNION ALL
SELECT dept_id FROM camps;

-- Task 17: INTERSECT
SELECT dept_id FROM doctors
WHERE dept_id IS NOT NULL
INTERSECT
SELECT dept_id FROM camps;

-- Task 17: EXCEPT
SELECT dept_id FROM doctors
WHERE dept_id IS NOT NULL
EXCEPT
SELECT dept_id FROM camps;
