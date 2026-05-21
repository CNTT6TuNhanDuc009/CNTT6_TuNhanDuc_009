CREATE DATABASE  CNTT6_TuNhanDuc_009;
USE CNTT6_TuNhanDuc_009;

CREATE TABLE employees (
	employee_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR (50) NOT NULL,
    email VARCHAR (100) NOT NULL UNIQUE,
    phone_number DECIMAL (15,2) UNIQUE,
    hire_date DATE NOT NULL DEFAULT (CURRENT_DATE) ,
    salary DECIMAL (10,2),
    CHECK (salary > 0)
);

CREATE TABLE employee_details (
	detail_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT,
    CONSTRAINT FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    citizen_id DECIMAL (15,2) UNIQUE,
    address VARCHAR(100) NOT NULL,
    working_status VARCHAR (50) NOT NULL DEFAULT 'Inactive' CHECK (working_status IN ('Active', 'Inactive'))
);

CREATE TABLE departments (
	department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR (50) NOT NULL UNIQUE,
    description TEXT NULL
);

CREATE TABLE projects (
	project_id INT PRIMARY KEY AUTO_INCREMENT,
    project_name VARCHAR (100) NOT NULL,
    department_id INT,
    CONSTRAINT FOREIGN KEY (department_id) REFERENCES departments (department_id),
    budget DECIMAL (10,2) CHECK (budget > 0),
    project_status VARCHAR (50) NOT NULL DEFAULT 'Pending' CHECK (project_status IN ('Pending', 'Doing', 'Done'))
);

CREATE TABLE work_assignments (
	assignment_id VARCHAR (5) PRIMARY KEY,
    employee_id INT,
    CONSTRAINT FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    project_id INT,
    CONSTRAINT FOREIGN KEY (project_id) REFERENCES projects (project_id),
    start_date DATE NOT NULL,
    deadline DATE NOT NULL,
    completed_date DATE NULL
);

INSERT INTO employees VALUES 
(1, 'Nguyen Van A', 'anv@gmail.com', 0901234567, '2022-01-15', 12000000),
(2, 'Tran Thi B', 'btt@gmail.com', 0912345678, '2022-05-20', 18000000),
(3, 'Le Van C', 'cle@gmail.com', 0922334455, '2022-02-10', 9500000),
(4, 'Pham Minh D', 'dpham@gmail.com', 0933445566, '2022-11-05', 22000000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', 0944556677, '2022-01-12', 15000000);

INSERT INTO employee_details VALUES
(1, 1, 123456789, 'Ha Noi', 'Active'),
(2, 2, 234567890, 'Hai Phong', 'Active'),
(3, 3, 345678901, 'Da Nang', 'Inactive'),
(4, 4, 456789012, 'Ho Chi Minh', 'Active'),
(5, 5, 567890123, 'Can Tho', 'Active');

INSERT INTO departments VALUES 
(1, 'IT', 'Phòng công nghệ thông tin'),
(2, 'HR', 'Phòng nhân sự'),
(3, 'Marketing', 'Phòng marketing'),
(4, 'Finance', 'Phòng tài chính'),
(5, 'Sales', 'Phòng kinh doanh');

INSERT INTO projects VALUES 
(1, 'Website Company', 1, 50000000, 'Doing'),
(2, 'Recruitment 2025', 2, 20000000, 'Pending'),
(3, 'Ads Campaign', 3, 30000000, 'Doing'),
(4, 'Accounting System', 4, 50000000, 'Done'),
(5, 'Customer Expansion', 5, 50000000, 'Pending');

INSERT INTO work_assignments VALUE 
(101, 1, 1, '2024-01-10', '2024-02-10', Null),
(102, 2, 2, '2024-02-01', '2024-03-01', '2024-02-25'),
(103, 3, 3, '2024-03-05', '2024-04-05', Null),
(104, 4, 4, '2023-10-10', '2024-12-10', '2023-12-05'),
(105, 5, 5, '2024-04-01', '2024-05-01', Null);

-- phan 2
-- cau 1
UPDATE projects 
SET budget = budget + 5000000
WHERE department_id = 
(SELECT department_id FROM departments
WHERE department_name = 'IT');

-- cau 2
SET SQL_SAFE_UPDATES = 0;

DELETE FROM work_assignments
WHERE completed_date IS NULL;

-- phan 3
-- cau 1
SELECT project_id, project_name, budget FROM projects
WHERE project_id = 
(SELECT department_id FROM departments
WHERE department_name = 'IT') 
AND budget > 30000000;

-- cau 2
SELECT employee_id, full_name, email FROM employees
WHERE hire_date = 2022 AND email IN ('@gmail.com%');

-- cau 3
SELECT employee_id, full_name, salary FROM employees
GROUP BY salary DESC 
LIMIT 3 OFFSET 2;

-- phan 4
-- cau 1
SELECT wa.assignment_id, e.full_name, p.project_name, wa.start_date, wa.completed_date
FROM work_assignments wa
JOIN employees e
ON wa.employee_id = e.employee_id
JOIN projects p
ON wa.project_id = p.project_id
WHERE wa.completed_date IS NULL;

-- cau 2
SELECT p.budget AS total_budget , d.department_name FROM projects p
JOIN departments d
ON d.department_id = p.department_id
WHERE p.budget > 40000000;

-- cau 3
SELECT e.employee_id, e.full_name, ed.working_status FROM employees e
JOIN employee_details ed
ON e.employee_id = ed.employee_id 
WHERE ed.working_status = 'Active';

-- phan 5
-- cau 1
CREATE INDEX idx_assignment_dates 
ON work_assignments (start_date, completed_date);

-- cau 2
CREATE VIEW vw_overdue_assignments AS
SELECT wa.assignment_id, e.full_name, p.project_name, wa.start_date, wa.completed_date
FROM work_assignments wa
JOIN employees e
ON wa.employee_id = e.employee_id
JOIN projects p
ON wa.project_id = p.project_id
WHERE p.project_status = 'Pending'AND wa.completed_date > (CURRENT_DATE) ;

SELECT * FROM vw_overdue_assignments

-- phan 6
-- cau 1
DELIMITER //
CREATE TRIGGER trg_after_assignment_insert
AFTER UPDATE ON work_assignments
FOR EACH ROW
BEGIN
	IF assignment_id = NEW.assignment_id THEN

	UPDATE projects
    SET project_status = 'Doing'
    WHERE project_id = NEW.project_id;
END IF;
END//
DELIMITER ;

-- cau 2 
DELI