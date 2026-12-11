
-- DBMS MODULE 3 ASSIGNMENT
-- QUESTION 2: UNIVERSITY LIBRARY
-- MySQL 8.0+

-- Task 1: Create and select database
CREATE DATABASE IF NOT EXISTS library_db;
USE library_db;

-- Remove old tables if they exist
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS branches;

-- Task 2: Create tables

CREATE TABLE branches (
    branch_id VARCHAR(10) PRIMARY KEY,
    branch_name VARCHAR(50),
    location VARCHAR(50)
);

CREATE TABLE members (
    mem_id VARCHAR(10) PRIMARY KEY,
    mem_name VARCHAR(50),
    branch_id VARCHAR(10),
    referred_by VARCHAR(10),
    annual_fee DECIMAL(10,2),
    city VARCHAR(50),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    FOREIGN KEY (referred_by) REFERENCES members(mem_id)
);

CREATE TABLE books (
    book_id VARCHAR(10) PRIMARY KEY,
    title VARCHAR(100),
    branch_id VARCHAR(10),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE loans (
    mem_id VARCHAR(10),
    book_id VARCHAR(10),
    days_borrowed INT,
    PRIMARY KEY (mem_id, book_id),
    FOREIGN KEY (mem_id) REFERENCES members(mem_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

-- Task 3: Insert all records

INSERT INTO branches VALUES
('B01', 'Main Library', 'Block A'),
('B02', 'Science Library', 'Block B'),
('B03', 'Law Library', 'Block C'),
('B04', 'Digital Library', 'Block D'),
('B05', 'Archives', 'Block E');

INSERT INTO members VALUES
('M201', 'Nisha', 'B01', NULL, 1200, 'Kochi'),
('M202', 'Omar', 'B01', 'M201', 800, 'Thrissur'),
('M203', 'Pooja', 'B02', NULL, 1000, 'Kottayam'),
('M204', 'Qadir', 'B03', 'M203', 600, 'Kochi'),
('M205', 'Riya', 'B03', 'M204', 900, 'Aluva'),
('M206', 'Sanjay', NULL, 'M201', 500, 'Kochi');

INSERT INTO books VALUES
('BK01', 'Database Systems', 'B01'),
('BK02', 'Constitutional Law', 'B03'),
('BK03', 'Quantum Physics', 'B02'),
('BK04', 'Digital Archiving', 'B05');

INSERT INTO loans VALUES
('M201', 'BK01', 14),
('M202', 'BK01', 10),
('M203', 'BK03', 21),
('M204', 'BK02', 7),
('M206', 'BK04', 5);

-- Task 4: INNER JOIN
SELECT m.mem_name, b.branch_name
FROM members m
INNER JOIN branches b
ON m.branch_id = b.branch_id;

-- Task 5: LEFT JOIN
SELECT m.mem_name, b.branch_name
FROM members m
LEFT JOIN branches b
ON m.branch_id = b.branch_id;

-- Task 6: RIGHT JOIN
SELECT b.branch_name, m.mem_name
FROM members m
RIGHT JOIN branches b
ON m.branch_id = b.branch_id;

-- Task 7: FULL OUTER JOIN equivalent using UNION ALL
SELECT b.branch_name, m.mem_name
FROM branches b
LEFT JOIN members m
ON b.branch_id = m.branch_id

UNION ALL

SELECT b.branch_name, m.mem_name
FROM members m
LEFT JOIN branches b
ON m.branch_id = b.branch_id
WHERE b.branch_id IS NULL;

-- Task 8: SELF JOIN
SELECT m.mem_name AS member_name,
       r.mem_name AS referred_by_name
FROM members m
LEFT JOIN members r
ON m.referred_by = r.mem_id;

-- Task 9: CROSS JOIN
SELECT b.branch_name, bk.title
FROM branches b
CROSS JOIN books bk;

-- Task 10: Subquery in WHERE
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > (
    SELECT AVG(annual_fee)
    FROM members
);

-- Task 11: Subquery in FROM
SELECT b.branch_name, avg_branch.avg_fee
FROM (
    SELECT branch_id, AVG(annual_fee) AS avg_fee
    FROM members
    WHERE branch_id IS NOT NULL
    GROUP BY branch_id
) AS avg_branch
INNER JOIN branches b
ON avg_branch.branch_id = b.branch_id
WHERE avg_branch.avg_fee > 800;

-- Task 12: Subquery in SELECT
SELECT b.branch_name,
       (
           SELECT COUNT(*)
           FROM members m
           WHERE m.branch_id = b.branch_id
       ) AS member_count
FROM branches b;

-- Task 13: Correlated subquery
SELECT m.mem_name, m.annual_fee, m.branch_id
FROM members m
WHERE m.branch_id IS NOT NULL
AND m.annual_fee > (
    SELECT AVG(m2.annual_fee)
    FROM members m2
    WHERE m2.branch_id = m.branch_id
);

-- Task 14: EXISTS
SELECT branch_name
FROM branches b
WHERE EXISTS (
    SELECT 1
    FROM members m
    WHERE m.branch_id = b.branch_id
);

-- Task 14: NOT EXISTS
SELECT branch_name
FROM branches b
WHERE NOT EXISTS (
    SELECT 1
    FROM members m
    WHERE m.branch_id = b.branch_id
);

-- Task 15: ANY
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > ANY (
    SELECT annual_fee
    FROM members
    WHERE branch_id = 'B03'
);

-- Task 16: ALL
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > ALL (
    SELECT annual_fee
    FROM members
    WHERE branch_id = 'B03'
);

-- Task 17: UNION
SELECT branch_id FROM members
UNION
SELECT branch_id FROM books;

-- Task 17: UNION ALL
SELECT branch_id FROM members
UNION ALL
SELECT branch_id FROM books;

-- Task 17: INTERSECT
SELECT branch_id FROM members
WHERE branch_id IS NOT NULL
INTERSECT
SELECT branch_id FROM books;

-- Task 17: EXCEPT
SELECT branch_id FROM members
WHERE branch_id IS NOT NULL
EXCEPT
SELECT branch_id FROM books;
