CREATE DATABASE IF NOT EXISTS nexacore_hr;
USE nexacore_hr;
CREATE TABLE Departments (
    department_id       INT             PRIMARY KEY,
    department_name     VARCHAR(100)    NOT NULL,
    location            VARCHAR(50),                    -- Quality: some NULLs
    head_of_department  VARCHAR(100),                   -- Quality: extra spaces
    budget              DECIMAL(14,2)                   -- Quality: outliers
);

CREATE TABLE Managers (
    manager_id          INT             PRIMARY KEY,
    manager_name        VARCHAR(100)    NOT NULL,
    department_id       INT,
    manager_level       VARCHAR(30),                    -- Senior/Mid/Junior
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

CREATE TABLE Employees (
    employee_id         INT             PRIMARY KEY,
    employee_name       VARCHAR(100),                   -- Quality: NULLs, extra spaces
    gender              VARCHAR(20),                    -- Quality: mixed casing
    age                 INT,                            -- Quality: outliers (17, 85)
    department_id       INT,                            -- Quality: invalid references
    designation         VARCHAR(80),                    -- Quality: inconsistent spellings
    joining_date        DATE,                           -- Quality: future dates
    employment_type     VARCHAR(30),                    -- Quality: NULLs
    employee_status     VARCHAR(30),                    -- Quality: invalid labels
    manager_id          INT,                            -- Quality: missing IDs (2-5%)
    FOREIGN KEY (department_id) REFERENCES Departments(department_id),
    FOREIGN KEY (manager_id)    REFERENCES Managers(manager_id)
);

CREATE TABLE Attendance (
    attendance_id       BIGINT          PRIMARY KEY,
    employee_id         INT,                            -- Quality: invalid IDs
    attendance_date     DATE,                           -- Quality: future dates
    attendance_status   VARCHAR(20),                    -- Quality: mixed casing
    login_time          TIME,                           -- Quality: NULLs
    logout_time         TIME,                           -- Quality: logout before login
    overtime_hours      DECIMAL(5,2),                   -- Quality: extreme values
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Performance_Reviews (
    review_id           BIGINT          PRIMARY KEY,
    employee_id         INT,                            -- Quality: invalid IDs
    review_period       VARCHAR(20),                    -- Quality: invalid periods
    performance_score   DECIMAL(3,2),                   -- Quality: scores above 5
    manager_feedback    VARCHAR(300),                   -- Quality: NULLs
    promotion_recommended VARCHAR(10),                  -- Quality: mixed casing
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Salaries (
    salary_id           INT             PRIMARY KEY,
    employee_id         INT,
    effective_date      DATE,
    salary_amount       DECIMAL(12,2),                  -- Quality: negatives, outliers
    salary_grade        VARCHAR(20),
    currency            VARCHAR(10)     DEFAULT 'INR',
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Training_Records (
    training_id         INT             PRIMARY KEY,
    employee_id         INT,
    training_name       VARCHAR(150),
    training_date       DATE,
    training_status     VARCHAR(30),                    -- Completed/In Progress/Failed
    score               DECIMAL(5,2),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Promotions (
    promotion_id        INT             PRIMARY KEY,
    employee_id         INT,
    old_designation     VARCHAR(80),
    new_designation     VARCHAR(80),
    promotion_date      DATE,
    salary_hike_pct     DECIMAL(5,2),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Resignations (
    resignation_id      INT             PRIMARY KEY,
    employee_id         INT,
    resignation_date    DATE,
    last_working_date   DATE,
    exit_reason         VARCHAR(200),
    notice_period_served VARCHAR(10),                   -- Yes/No
    rehire_eligible     VARCHAR(10),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE Projects (
    project_id          INT             PRIMARY KEY,
    employee_id         INT,
    project_name        VARCHAR(150),
    start_date          DATE,
    end_date            DATE,
    project_status      VARCHAR(30),                    -- Ongoing/Completed/Delayed
    workload_hours      DECIMAL(7,2),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

-- Random integer between min and max
DELIMITER $$

CREATE FUNCTION rand_int(min_val INT, max_val INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN FLOOR(min_val + RAND() * (max_val - min_val + 1));
END $$

DELIMITER ;

-- Random date between two dates

DELIMITER $$
CREATE FUNCTION rand_date(start_dt DATE, end_dt DATE)
RETURNS DATE
DETERMINISTIC
BEGIN
    RETURN DATE_ADD(start_dt,
        INTERVAL FLOOR(RAND() * DATEDIFF(end_dt, start_dt)) DAY);
END$$

DELIMITER ;

 -- DEPARTMENTS (25 records)
INSERT INTO Departments (department_id, department_name, location, head_of_department, budget) VALUES
( 1, 'Software Engineering',   'Hyderabad',  'Rajesh Kumar',      45000000.00),
( 2, 'Data Analytics',         'Bangalore',  'Anita Reddy',       28000000.00),
( 3, 'Human Resources',        'Mumbai',     'Sneha Patel',       18000000.00),
( 4, 'Finance',                'Chennai',    'Vikram Nair',       22000000.00),
( 5, 'Sales',                  'Delhi',      'Priya Mehta',       35000000.00),
( 6, 'Customer Support',       'Pune',       'Arjun Sharma',      12000000.00),
( 7, 'Operations',             'Hyderabad',  'Kavitha Rao',       20000000.00),
( 8, 'Product Management',     'Bangalore',  'Rohit Verma',       25000000.00),
( 9, 'Quality Assurance',      'Mumbai',     'Deepa Iyer',        15000000.00),
(10, 'DevOps',                 'Chennai',    'Suresh Pillai',     17000000.00),
(11, 'Cybersecurity',          'Delhi',      'Meera Joshi',       21000000.00),
(12, 'Cloud Infrastructure',   'Pune',       'Arun Menon',        30000000.00),
(13, 'Business Intelligence',  'Hyderabad',  'Lakshmi Nair',      19000000.00),
(14, 'Machine Learning',       'Bangalore',  'Kiran Desai',       33000000.00),
(15, 'Mobile Development',     'Mumbai',     'Ravi Shankar',      24000000.00),
(16, 'UI/UX Design',           'Chennai',    'Pooja Gupta',       14000000.00),
(17, 'Project Management',     'Delhi',      'Naveen Rao',        16000000.00),
(18, 'Legal & Compliance',     NULL,         'Sujatha Krishnan',  10000000.00),  -- NULL location
(19, 'Marketing',              'Hyderabad',  'Divya Pillai',      20000000.00),
(20, 'Procurement',            'Bangalore',  'Sunil Jain',        11000000.00),
(21, 'Learning & Development', NULL,         '  Asha Nair  ',      9000000.00),  -- NULL + extra spaces
(22, 'Recruitment',            'Pune',       'Bala Subramanian',  13000000.00),
(23, 'IT Infrastructure',      'Hyderabad',  'Ganesh Murthy',     18000000.00),
(24, 'Research & Innovation',  'Bangalore',  'Preethi Venkat',    40000000.00),
(25, 'Administration',         'Mumbai',     'Shyam Sundar',     999999999.00); -- Outlier budget

-- MANAGERS (2,000 rows using procedure)

DELIMITER $$
CREATE PROCEDURE generate_managers()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE dept_id INT;
    DECLARE lvl VARCHAR(30);
    DECLARE names_first VARCHAR(500) DEFAULT 'Rahul,Priya,Arun,Kavitha,Suresh,Deepa,Rajesh,Sneha,Vikram,Meera,Rohit,Anita,Kiran,Lakshmi,Naveen,Pooja,Divya,Bala,Ganesh,Sujatha';
    DECLARE names_last  VARCHAR(500) DEFAULT 'Kumar,Sharma,Patel,Reddy,Nair,Rao,Iyer,Joshi,Menon,Desai,Verma,Gupta,Pillai,Krishnan,Jain,Murthy,Venkat,Sundar,Mehta,Singh';

    WHILE i <= 2000 DO
        SET dept_id = rand_int(1, 25);
        SET lvl = ELT(rand_int(1,3), 'Senior Manager', 'Mid Manager', 'Junior Manager');

        INSERT IGNORE INTO Managers (manager_id, manager_name, department_id, manager_level)
        VALUES (
            500 + i,
            CONCAT(
                ELT(rand_int(1,20), 'Rahul','Priya','Arun','Kavitha','Suresh','Deepa','Rajesh','Sneha','Vikram','Meera','Rohit','Anita','Kiran','Lakshmi','Naveen','Pooja','Divya','Bala','Ganesh','Sujatha'),
                ' ',
                ELT(rand_int(1,20), 'Kumar','Sharma','Patel','Reddy','Nair','Rao','Iyer','Joshi','Menon','Desai','Verma','Gupta','Pillai','Krishnan','Jain','Murthy','Venkat','Sundar','Mehta','Singh')
            ),
            dept_id,
            lvl
        );
        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL generate_managers();

select count(*) from managers;

-- EMPLOYEES (25,000 rows)
-- Rules:
--   - age: 22-60 (99%), outliers 17 or 85 (1%)
--   - employment_type: Full-Time 70%, Contract 20%, Intern 10%
--   - employee_status: Active 68%, Resigned 32%, On Leave ~5% of active
--   - manager_id: NULL for 3% (quality issue)
--   - designation: intentional typos for ~2%
--   - gender: mixed casing for ~2%
--   - joining_date: future dates for ~1%

DELIMITER $$
CREATE PROCEDURE generate_employees()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_dept INT;
    DECLARE v_mgr  INT;
    DECLARE v_age  INT;
    DECLARE v_emp_type VARCHAR(30);
    DECLARE v_status   VARCHAR(30);
    DECLARE v_gender   VARCHAR(20);
    DECLARE v_join_dt  DATE;
    DECLARE v_desig    VARCHAR(80);
    DECLARE v_name     VARCHAR(100);

    WHILE i <= 25000 DO

        -- Department
        SET v_dept = rand_int(1, 25);

        -- Manager (NULL for ~3%)
        IF RAND() < 0.03 THEN
            SET v_mgr = NULL;
        ELSE
            SET v_mgr = 500 + rand_int(1, 2000);
        END IF;

        -- Age: normal 22-60, outliers 1%
        IF RAND() < 0.01 THEN
            SET v_age = IF(RAND() < 0.5, 17, 85);
        ELSE
            SET v_age = rand_int(22, 60);
        END IF;

        -- Gender with mixed casing (~2%)
        SET v_gender = ELT(rand_int(1,3), 'Male','Female','Other');
        IF RAND() < 0.02 THEN
            SET v_gender = LOWER(v_gender);
        END IF;

        -- Employment type (2% NULL)
        IF RAND() < 0.02 THEN
            SET v_emp_type = NULL;
        ELSE
            SET v_emp_type = ELT(
                CASE
                    WHEN RAND() < 0.70 THEN 1
                    WHEN RAND() < 0.90 THEN 2
                    ELSE 3
                END,
                'Full-Time', 'Contract', 'Intern'
            );
        END IF;

        -- Status (invalid label for ~1%)
        IF RAND() < 0.01 THEN
            SET v_status = ELT(rand_int(1,2), 'Inactive', 'Exited');
        ELSE
            SET v_status = ELT(rand_int(1,3), 'Active','Active','Resigned');  -- ~67% Active
        END IF;

        -- Joining date (future for ~1%)
        IF RAND() < 0.01 THEN
            SET v_join_dt = DATE_ADD(CURDATE(), INTERVAL rand_int(1,300) DAY);
        ELSE
            SET v_join_dt = rand_date('2015-01-01', '2024-12-31');
        END IF;

        -- Designation (typos for ~2%)
        SET v_desig = ELT(rand_int(1,15),
            'Software Engineer','Data Analyst','HR Executive','Finance Analyst',
            'Sales Executive','QA Engineer','DevOps Engineer','Product Manager',
            'Business Analyst','Cloud Architect','Cybersecurity Analyst',
            'ML Engineer','UI Designer','Project Manager','Intern');
        IF RAND() < 0.02 THEN
            SET v_desig = CONCAT(v_desig, ' ');  -- trailing space as quality issue
        END IF;

        -- Name (NULL ~1%, extra spaces ~1%)
        SET v_name = CONCAT(
            ELT(rand_int(1,20),'Rahul','Priya','Arun','Kavitha','Suresh','Deepa','Rajesh','Sneha','Vikram','Meera','Rohit','Anita','Kiran','Lakshmi','Naveen','Pooja','Divya','Bala','Ganesh','Sujatha'),
            ' ',
            ELT(rand_int(1,20),'Kumar','Sharma','Patel','Reddy','Nair','Rao','Iyer','Joshi','Menon','Desai','Verma','Gupta','Pillai','Krishnan','Jain','Murthy','Venkat','Sundar','Mehta','Singh')
        );
        IF RAND() < 0.01 THEN SET v_name = NULL; END IF;
        IF RAND() < 0.01 THEN SET v_name = CONCAT('  ', v_name, '  '); END IF;

        INSERT INTO Employees
            (employee_id, employee_name, gender, age, department_id,
             designation, joining_date, employment_type, employee_status, manager_id)
        VALUES
            (10000 + i, v_name, v_gender, v_age, v_dept,
             v_desig, v_join_dt, v_emp_type, v_status, v_mgr);

        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL generate_employees();

select * from employees;


-- 4.4 ATTENDANCE (500,000 rows)
-- Rules:
--   - ~20 working days/month per employee
--   - status: Present 75%, WFH 10%, Leave 10%, Absent 5%
--   - overtime_hours: 0-4 normal, extreme >15 for ~1%
--   - logout before login for ~0.5%
--   - future dates ~0.5%
--   - duplicate records ~1%
-- -----------------------------------------------

DELIMITER $$
CREATE PROCEDURE generate_attendance1()
BEGIN
    DECLARE i BIGINT DEFAULT 1;
    DECLARE v_emp INT;
    DECLARE v_date DATE;
    DECLARE v_status VARCHAR(20);
    DECLARE v_login TIME;
    DECLARE v_logout TIME;
    DECLARE v_ot DECIMAL(5,2);

    WHILE i <= 500000 DO
        SET v_emp = 10000 + rand_int(1, 25000);

        -- Date (future ~0.5%)
        IF RAND() < 0.005 THEN
            SET v_date = DATE_ADD(CURDATE(), INTERVAL rand_int(1,60) DAY);
        ELSE
            SET v_date = rand_date('2022-01-01', '2024-12-31');
        END IF;

        -- Status mixed casing ~2%
        SET v_status = ELT(rand_int(1,10),
            'Present','Present','Present','Present','Present','Present','Present',
            'WFH','Leave','Absent');
        IF RAND() < 0.02 THEN SET v_status = LOWER(v_status); END IF;

        -- Login time (NULL ~2%)
        IF RAND() < 0.02 THEN
            SET v_login  = NULL;
            SET v_logout = NULL;
        ELSE
            SET v_login  = MAKETIME(rand_int(8,10), rand_int(0,59), 0);

            -- Logout before login ~0.5%
            IF RAND() < 0.005 THEN
                SET v_logout = MAKETIME(rand_int(6,7), rand_int(0,59), 0);
            ELSE
                SET v_logout = MAKETIME(rand_int(17,21), rand_int(0,59), 0);
            END IF;
        END IF;

        -- Overtime
        IF RAND() < 0.01 THEN
            SET v_ot = rand_int(16, 25);      -- extreme outlier
        ELSEIF v_status = 'Absent' THEN
            SET v_ot = 0;
        ELSE
            SET v_ot = ROUND(RAND() * 4, 2);
        END IF;

        INSERT INTO Attendance
            (attendance_id, employee_id, attendance_date, attendance_status,
             login_time, logout_time, overtime_hours)
        VALUES
            (9000000 + i, v_emp, v_date, v_status, v_login, v_logout, v_ot);

        -- Duplicate ~1%
        IF RAND() < 0.01 THEN
            INSERT INTO Attendance
                (attendance_id, employee_id, attendance_date, attendance_status,
                 login_time, logout_time, overtime_hours)
            VALUES
                (9000000 + i + 500001, v_emp, v_date, v_status, v_login, v_logout, v_ot);
        END IF;

        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL generate_attendance1();

select count(*) from attendance;

-- 4.5 PERFORMANCE REVIEWS (75,000 rows)
-- Rules:
--   - performance_score: 1.00-5.00 (99%), above 5 (~1%)
--   - promotion_recommended: Yes/No mixed casing ~2%
--   - invalid review_period ~1%
--   - manager_feedback NULL ~3%
-- -----------------------------------------------

DELIMITER $$
CREATE PROCEDURE generate_performance_reviews()
BEGIN
    DECLARE i BIGINT DEFAULT 1;
    DECLARE v_emp INT;
    DECLARE v_period VARCHAR(20);
    DECLARE v_score DECIMAL(3,2);
    DECLARE v_promo VARCHAR(10);
    DECLARE v_feedback VARCHAR(300);

    WHILE i <= 75000 DO
        SET v_emp = 10000 + rand_int(1, 25000);

        -- Period (invalid ~1%)
        IF RAND() < 0.01 THEN
            SET v_period = ELT(rand_int(1,2), 'Q5-2024', 'Q0-2023');
        ELSE
            SET v_period = CONCAT('Q', rand_int(1,4), '-', rand_int(2020, 2024));
        END IF;

        -- Score (above 5 ~1%)
        IF RAND() < 0.01 THEN
            SET v_score = ROUND(5 + RAND() * 2, 2);
        ELSE
            SET v_score = ROUND(1 + RAND() * 4, 2);
        END IF;

        -- Promotion (mixed casing ~2%)
        SET v_promo = IF(RAND() < 0.3, 'Yes', 'No');
        IF RAND() < 0.02 THEN SET v_promo = LOWER(v_promo); END IF;

        -- Feedback (NULL ~3%)
        IF RAND() < 0.03 THEN
            SET v_feedback = NULL;
        ELSE
            SET v_feedback = ELT(rand_int(1,6),
                'Strong technical performance and delivery.',
                'Needs improvement in communication skills.',
                'Consistently meets deadlines and quality benchmarks.',
                'Excellent leadership and team collaboration.',
                'Average performer with scope for growth.',
                'Exceeds expectations in most areas.'
            );
        END IF;

        INSERT INTO Performance_Reviews
            (review_id, employee_id, review_period, performance_score,
             manager_feedback, promotion_recommended)
        VALUES
            (7000000 + i, v_emp, v_period, v_score, v_feedback, v_promo);

        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL generate_performance_reviews();

SET GLOBAL net_read_timeout = 600;
SET GLOBAL net_write_timeout = 600;
SET GLOBAL wait_timeout = 600;
SET GLOBAL interactive_timeout = 600;


SELECT COUNT(*) FROM Performance_Reviews;

desc Performance_Reviews;

select count(*) from performance_reviews;

select * from departments;

select count(*) from employees;

select count(*) from managers;

select count(*) from attendance;

CREATE TABLE Salaries (
    salary_id BIGINT PRIMARY KEY,
    employee_id INT,
    salary_effective_date DATE,
    base_salary DECIMAL(14,2),
    bonus_amount DECIMAL(12,2),
    salary_band VARCHAR(20),
    increment_percentage DECIMAL(5,2),
    pay_frequency VARCHAR(20),
    market_salary_gap DECIMAL(8,2),
    currency VARCHAR(10),

    FOREIGN KEY (employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Training_Records (
    training_id BIGINT PRIMARY KEY,
    employee_id INT,
    training_name VARCHAR(150),
    training_category VARCHAR(80),
    enrollment_date DATE,
    completion_date DATE,
    completion_status VARCHAR(30),
    certification_score DECIMAL(5,2),
    training_cost DECIMAL(12,2),
    mandatory_flag VARCHAR(10),

    FOREIGN KEY (employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Promotions (
    promotion_id BIGINT PRIMARY KEY,
    employee_id INT,
    previous_designation VARCHAR(80),
    new_designation VARCHAR(80),
    promotion_date DATE,
    promotion_type VARCHAR(50),
    salary_change_percentage DECIMAL(5,2),
    promotion_cycle VARCHAR(20),
    approved_by_manager_id INT,
    promotion_reason VARCHAR(200),

    FOREIGN KEY (employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Resignations (
    resignation_id BIGINT PRIMARY KEY,
    employee_id INT,
    resignation_date DATE,
    last_working_date DATE,
    resignation_reason VARCHAR(100),
    notice_period_days INT,
    exit_interview_score DECIMAL(3,2),
    rehire_eligible VARCHAR(10),
    attrition_type VARCHAR(30),
    replacement_hired_flag VARCHAR(10),

    FOREIGN KEY (employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Projects (
    project_assignment_id BIGINT PRIMARY KEY,
    project_id INT,
    project_name VARCHAR(150),
    employee_id INT,
    project_role VARCHAR(80),
    allocation_percentage DECIMAL(5,2),
    project_start_date DATE,
    project_end_date DATE,
    project_status VARCHAR(30),
    workload_score DECIMAL(5,2),

    FOREIGN KEY (employee_id)
    REFERENCES Employees(employee_id)
);


SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE Managers;

SET FOREIGN_KEY_CHECKS = 1;

select count(*) from managers;

desc managers;


-- Alter the manager table

ALTER TABLE Managers

ADD experience_years INT,

ADD team_size INT,

ADD manager_rating DECIMAL(3,2),

ADD retention_score DECIMAL(5,2),

ADD location VARCHAR(50),

ADD active_status VARCHAR(20);

desc managers;

select count(*) from managers;


SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE managers;

SET FOREIGN_KEY_CHECKS = 1;

-- Insert the data in managers table
DELIMITER $$

CREATE PROCEDURE generate_managers()

BEGIN

    DECLARE i INT DEFAULT 1;

    DECLARE v_name VARCHAR(100);
    DECLARE v_dept INT;
    DECLARE v_level VARCHAR(50);
    DECLARE v_exp INT;
    DECLARE v_team INT;
    DECLARE v_rating DECIMAL(3,2);
    DECLARE v_retention DECIMAL(5,2);
    DECLARE v_location VARCHAR(50);
    DECLARE v_status VARCHAR(20);

    START TRANSACTION;

    WHILE i <= 2000 DO

        -- Manager Name
        SET v_name = CONCAT(
            ELT(rand_int(1,15),
                'Priya','Rahul','Anita','Kiran','Suresh',
                'Deepa','Rajesh','Sneha','Vikram','Meera',
                'Arun','Lakshmi','Naveen','Divya','Ganesh'
            ),
            ' ',
            ELT(rand_int(1,15),
                'Nair','Reddy','Patel','Rao','Sharma',
                'Iyer','Menon','Gupta','Verma','Singh',
                'Murthy','Joshi','Desai','Pillai','Jain'
            )
        );

        -- NULL values
        IF RAND() < 0.02 THEN
            SET v_name = NULL;
        END IF;

        -- Extra spaces
        IF RAND() < 0.02 THEN
            SET v_name = CONCAT('  ', v_name, '  ');
        END IF;

        -- Valid Department IDs only
        SET v_dept = rand_int(1,25);

        -- Manager Level
        IF RAND() < 0.02 THEN
            SET v_level = ELT(rand_int(1,3),
                'Leaderr',
                'Sr Managerr',
                'Managerr');
        ELSE
            SET v_level = ELT(rand_int(1,3),
                'Team Lead',
                'Manager',
                'Senior Manager');
        END IF;

        -- Experience Years
        IF RAND() < 0.01 THEN
            SET v_exp = 50;
        ELSE
            SET v_exp = rand_int(3,25);
        END IF;

        -- Team Size
        IF RAND() < 0.01 THEN
            SET v_team = rand_int(150,300);
        ELSE
            SET v_team = rand_int(5,40);
        END IF;

        -- Manager Rating
        IF RAND() < 0.01 THEN
            SET v_rating = ROUND(5 + RAND()*2,2);
        ELSE
            SET v_rating = ROUND(1 + RAND()*4,2);
        END IF;

        -- Retention Score
        IF RAND() < 0.01 THEN
            SET v_retention = ROUND(100 + RAND()*50,2);
        ELSE
            SET v_retention = ROUND(50 + RAND()*50,2);
        END IF;

        -- Location spelling inconsistencies
        IF RAND() < 0.02 THEN
            SET v_location = ELT(rand_int(1,3),
                'Hydrabad',
                'Bengaluruu',
                'Chenai');
        ELSE
            SET v_location = ELT(rand_int(1,6),
                'Hyderabad',
                'Bengaluru',
                'Chennai',
                'Mumbai',
                'Pune',
                'Delhi');
        END IF;

        -- Active Status mixed casing
        IF RAND() < 0.02 THEN
            SET v_status = ELT(rand_int(1,4),
                'active',
                'ACTIVE',
                'inactive',
                'INACTIVE');
        ELSE
            SET v_status = ELT(rand_int(1,2),
                'Active',
                'Inactive');
        END IF;

        INSERT INTO Managers
        (
            manager_id,
            manager_name,
            department_id,
            manager_level,
            experience_years,
            team_size,
            manager_rating,
            retention_score,
            location,
            active_status
        )
        VALUES
        (
            500 + i,
            v_name,
            v_dept,
            v_level,
            v_exp,
            v_team,
            v_rating,
            v_retention,
            v_location,
            v_status
        );

        IF i % 500 = 0 THEN
            COMMIT;
            START TRANSACTION;
        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END $$

DELIMITER ;

ALTER TABLE Managers
MODIFY manager_name VARCHAR(100) NULL;

CALL generate_managers();


select count(*) from managers;

select * from managers;

-- Insert the data in salaries table
DELIMITER $$

CREATE PROCEDURE generate_salaries()

BEGIN

    DECLARE i BIGINT DEFAULT 1;

    DECLARE v_emp INT;
    DECLARE v_date DATE;
    DECLARE v_salary DECIMAL(14,2);
    DECLARE v_bonus DECIMAL(12,2);
    DECLARE v_band VARCHAR(20);
    DECLARE v_increment DECIMAL(5,2);
    DECLARE v_pay VARCHAR(20);
    DECLARE v_gap DECIMAL(8,2);
    DECLARE v_currency VARCHAR(10);

    START TRANSACTION;

    WHILE i <= 50000 DO

        -- Valid Employee IDs only
        SET v_emp = 10000 + rand_int(1,25000);

        -- Salary Effective Date
        IF RAND() < 0.01 THEN
            SET v_date = DATE_ADD(
                CURDATE(),
                INTERVAL rand_int(1,365) DAY
            );
        ELSE
            SET v_date = rand_date('2020-01-01','2025-12-31');
        END IF;

        -- Base Salary
        IF RAND() < 0.01 THEN
            SET v_salary = -1 * rand_int(10000,50000);
        ELSE
            SET v_salary = rand_int(300000,2500000);
        END IF;

        -- Bonus Amount
        IF RAND() < 0.03 THEN
            SET v_bonus = NULL;
        ELSE
            SET v_bonus = rand_int(10000,500000);
        END IF;

        -- Salary Band
        IF RAND() < 0.02 THEN
            SET v_band = ELT(rand_int(1,3),
                'Band-X',
                'Unknown',
                'Seniorr');
        ELSE
            SET v_band = ELT(rand_int(1,5),
                'Band-A',
                'Band-B',
                'Band-C',
                'Band-D',
                'Band-E');
        END IF;

        -- Increment Percentage
        IF RAND() < 0.01 THEN
            SET v_increment = ROUND(50 + RAND()*50,2);
        ELSE
            SET v_increment = ROUND(RAND()*20,2);
        END IF;

        -- Pay Frequency
        IF RAND() < 0.02 THEN
            SET v_pay = ELT(rand_int(1,3),
                'monthly',
                'MONTHLY',
                'yearly');
        ELSE
            SET v_pay = ELT(rand_int(1,2),
                'Monthly',
                'Yearly');
        END IF;

        -- Market Salary Gap
        IF RAND() < 0.01 THEN
            SET v_gap = ROUND(100 + RAND()*100,2);
        ELSE
            SET v_gap = ROUND(RAND()*50,2);
        END IF;

        -- Currency
        IF RAND() < 0.02 THEN
            SET v_currency = ELT(rand_int(1,3),
                'inr',
                'US D',
                'EURO');
        ELSE
            SET v_currency = ELT(rand_int(1,3),
                'INR',
                'USD',
                'EUR');
        END IF;

        INSERT INTO Salaries
        (
            salary_id,
            employee_id,
            salary_effective_date,
            base_salary,
            bonus_amount,
            salary_band,
            increment_percentage,
            pay_frequency,
            market_salary_gap,
            currency
        )

        VALUES
        (
            9000000 + i,
            v_emp,
            v_date,
            v_salary,
            v_bonus,
            v_band,
            v_increment,
            v_pay,
            v_gap,
            v_currency
        );

        IF i % 5000 = 0 THEN
            COMMIT;
            START TRANSACTION;
        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END $$

DELIMITER ;

CALL generate_salaries();

select count(*) from salaries;

select * from salaries;

-- Insert the data in training_records
DELIMITER $$

CREATE PROCEDURE generate_training_records()

BEGIN

    DECLARE i BIGINT DEFAULT 1;

    DECLARE v_emp INT;
    DECLARE v_name VARCHAR(150);
    DECLARE v_category VARCHAR(80);
    DECLARE v_enroll DATE;
    DECLARE v_complete DATE;
    DECLARE v_status VARCHAR(30);
    DECLARE v_score DECIMAL(5,2);
    DECLARE v_cost DECIMAL(12,2);
    DECLARE v_flag VARCHAR(10);

    START TRANSACTION;

    WHILE i <= 80000 DO

        -- Valid Employee IDs only
        SET v_emp = 10000 + rand_int(1,25000);

        -- Training Name
        IF RAND() < 0.02 THEN
            SET v_name = ELT(rand_int(1,3),
                'Advnced SQL Analytics',
                'Leadership Traning',
                'Machin Learning Basics');
        ELSE
            SET v_name = ELT(rand_int(1,10),
                'Advanced SQL Analytics',
                'Leadership Development',
                'Machine Learning Basics',
                'Python for Data Analysis',
                'Cloud Computing Essentials',
                'Communication Skills',
                'Project Management',
                'Cybersecurity Fundamentals',
                'Business Intelligence',
                'Excel for Analytics');
        END IF;

        -- Training Category
        IF RAND() < 0.02 THEN
            SET v_category = ELT(rand_int(1,3),
                'Tech',
                'SoftSkill',
                'Leader');
        ELSE
            SET v_category = ELT(rand_int(1,3),
                'Technical',
                'Soft Skills',
                'Leadership');
        END IF;

        -- Enrollment Date
        IF RAND() < 0.01 THEN
            SET v_enroll = DATE_ADD(
                CURDATE(),
                INTERVAL rand_int(1,365) DAY
            );
        ELSE
            SET v_enroll = rand_date('2020-01-01','2025-12-31');
        END IF;

        -- Completion Date
        IF RAND() < 0.01 THEN
            SET v_complete = DATE_SUB(
                v_enroll,
                INTERVAL rand_int(1,30) DAY
            );
        ELSE
            SET v_complete = DATE_ADD(
                v_enroll,
                INTERVAL rand_int(5,60) DAY
            );
        END IF;

        -- Completion Status
        IF RAND() < 0.02 THEN
            SET v_status = ELT(rand_int(1,4),
                'completed',
                'COMPLETED',
                'in progress',
                'NOT STARTED');
        ELSE
            SET v_status = ELT(rand_int(1,3),
                'Completed',
                'In Progress',
                'Not Started');
        END IF;

        -- Certification Score
        IF RAND() < 0.01 THEN
            SET v_score = ELT(rand_int(1,2),
                110.00,
                -10.00);
        ELSE
            SET v_score = ROUND(50 + RAND()*50,2);
        END IF;

        -- Training Cost
        IF RAND() < 0.01 THEN
            SET v_cost = ELT(rand_int(1,2),
                -5000,
                999999);
        ELSE
            SET v_cost = ELT(rand_int(1,8),
                5000,
                8000,
                12000,
                15000,
                20000,
                25000,
                30000,
                40000);
        END IF;

        -- Mandatory Flag
        IF RAND() < 0.03 THEN
            SET v_flag = NULL;
        ELSE
            SET v_flag = ELT(rand_int(1,2),
                'Yes',
                'No');
        END IF;

        INSERT INTO Training_Records
        (
            training_id,
            employee_id,
            training_name,
            training_category,
            enrollment_date,
            completion_date,
            completion_status,
            certification_score,
            training_cost,
            mandatory_flag
        )

        VALUES
        (
            8000000 + i,
            v_emp,
            v_name,
            v_category,
            v_enroll,
            v_complete,
            v_status,
            v_score,
            v_cost,
            v_flag
        );

        IF i % 5000 = 0 THEN
            COMMIT;
            START TRANSACTION;
        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END $$


DELIMITER ;

CALL generate_training_records();

SELECT COUNT(*) FROM Training_Records;

select * from Training_Records;

-- insert the data in promotions

DELIMITER $$

CREATE PROCEDURE generate_promotions()

BEGIN

    DECLARE i BIGINT DEFAULT 1;

    DECLARE v_emp INT;
    DECLARE v_prev VARCHAR(80);
    DECLARE v_new VARCHAR(80);
    DECLARE v_date DATE;
    DECLARE v_type VARCHAR(50);
    DECLARE v_salary_change DECIMAL(5,2);
    DECLARE v_cycle VARCHAR(20);
    DECLARE v_mgr INT;
    DECLARE v_reason VARCHAR(200);

    START TRANSACTION;

    WHILE i <= 10000 DO

        -- Employee Reference
        SET v_emp = 10000 + rand_int(1,25000);

        -- Previous Designation
        IF RAND() < 0.03 THEN
            SET v_prev = NULL;
        ELSE
            SET v_prev = ELT(rand_int(1,10),
                'Junior Analyst',
                'Associate Analyst',
                'Software Engineer',
                'HR Executive',
                'Finance Executive',
                'QA Engineer',
                'Support Engineer',
                'Sales Executive',
                'Business Analyst',
                'Intern');
        END IF;

        -- New Designation
        IF RAND() < 0.02 THEN
            SET v_new = ELT(rand_int(1,3),
                'Data Analist',
                'Sr Enginer',
                'Team Leaderr');
        ELSE
            SET v_new = ELT(rand_int(1,10),
                'Data Analyst',
                'Senior Analyst',
                'Senior Software Engineer',
                'HR Manager',
                'Finance Manager',
                'QA Lead',
                'Team Lead',
                'Project Manager',
                'Senior Business Analyst',
                'Sales Manager');
        END IF;

        -- Promotion Date
        IF RAND() < 0.01 THEN
            SET v_date = DATE_ADD(
                CURDATE(),
                INTERVAL rand_int(1,365) DAY
            );
        ELSE
            SET v_date = rand_date('2020-01-01','2025-12-31');
        END IF;

        -- Promotion Type
        IF RAND() < 0.02 THEN
            SET v_type = ELT(rand_int(1,4),
                'role change',
                'ROLE CHANGE',
                'grade change',
                'GRADE CHANGE');
        ELSE
            SET v_type = ELT(rand_int(1,2),
                'Role Change',
                'Grade Change');
        END IF;

        -- Salary Change Percentage
        IF RAND() < 0.01 THEN
            SET v_salary_change = ELT(rand_int(1,2),
                75.00,
                120.00);
        ELSE
            SET v_salary_change = ROUND(8 + RAND()*20,2);
        END IF;

        -- Promotion Cycle
        IF RAND() < 0.02 THEN
            SET v_cycle = ELT(rand_int(1,3),
                'Annualy',
                'MidYear',
                'Special');
        ELSE
            SET v_cycle = ELT(rand_int(1,2),
                'Annual',
                'Mid-Year');
        END IF;

        -- Approved Manager ID
        IF RAND() < 0.03 THEN
            SET v_mgr = NULL;
        ELSE
            SET v_mgr = 500 + rand_int(1,2000);
        END IF;

        -- Promotion Reason
        IF RAND() < 0.03 THEN
            SET v_reason = NULL;
        ELSE
            SET v_reason = ELT(rand_int(1,6),
                'High performance and leadership',
                'Outstanding project contribution',
                'Excellent technical expertise',
                'Strong communication skills',
                'Consistent target achievement',
                'Exceptional client feedback');
        END IF;

        INSERT INTO Promotions
        (
            promotion_id,
            employee_id,
            previous_designation,
            new_designation,
            promotion_date,
            promotion_type,
            salary_change_percentage,
            promotion_cycle,
            approved_by_manager_id,
            promotion_reason
        )

        VALUES
        (
            5000000 + i,
            v_emp,
            v_prev,
            v_new,
            v_date,
            v_type,
            v_salary_change,
            v_cycle,
            v_mgr,
            v_reason
        );

        IF i % 5000 = 0 THEN
            COMMIT;
            START TRANSACTION;
        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END $$

DELIMITER ;

CALL generate_promotions();

SELECT COUNT(*) FROM Promotions;

select * from Promotions;

-- Insert the data in resignations

DELIMITER $$

CREATE PROCEDURE generate_resignations()

BEGIN

    DECLARE i BIGINT DEFAULT 1;

    DECLARE v_emp INT;
    DECLARE v_resign DATE;
    DECLARE v_last DATE;
    DECLARE v_reason VARCHAR(100);
    DECLARE v_notice INT;
    DECLARE v_score DECIMAL(3,2);
    DECLARE v_rehire VARCHAR(10);
    DECLARE v_attrition VARCHAR(30);
    DECLARE v_replace VARCHAR(10);

    START TRANSACTION;

    WHILE i <= 8000 DO

        -- Valid Employee IDs only
        SET v_emp = 10000 + rand_int(1,25000);

        -- Resignation Date
        IF RAND() < 0.01 THEN
            SET v_resign = DATE_ADD(
                CURDATE(),
                INTERVAL rand_int(1,365) DAY
            );
        ELSE
            SET v_resign = rand_date('2020-01-01','2025-12-31');
        END IF;

        -- Last Working Date
        IF RAND() < 0.01 THEN
            SET v_last = DATE_SUB(
                v_resign,
                INTERVAL rand_int(1,30) DAY
            );
        ELSE
            SET v_last = DATE_ADD(
                v_resign,
                INTERVAL rand_int(15,120) DAY
            );
        END IF;

        -- Resignation Reason
        IF RAND() < 0.03 THEN
            SET v_reason = NULL;
        ELSEIF RAND() < 0.02 THEN
            SET v_reason = ELT(rand_int(1,3),
                'Better Oppurtunity',
                'Salry Issue',
                'Carear Growth');
        ELSE
            SET v_reason = ELT(rand_int(1,6),
                'Better Opportunity',
                'Salary',
                'Career Growth',
                'Higher Studies',
                'Relocation',
                'Work-Life Balance');
        END IF;

        -- Notice Period
        IF RAND() < 0.01 THEN
            SET v_notice = ELT(rand_int(1,2),
                -30,
                365);
        ELSE
            SET v_notice = ELT(rand_int(1,5),
                30,
                45,
                60,
                90,
                120);
        END IF;

        -- Exit Interview Score
        IF RAND() < 0.01 THEN
            SET v_score = 7.50;
        ELSE
            SET v_score = ROUND(1 + RAND()*4,2);
        END IF;

        -- Rehire Eligible
        IF RAND() < 0.02 THEN
            SET v_rehire = ELT(rand_int(1,4),
                'yes',
                'YES',
                'no',
                'NO');
        ELSE
            SET v_rehire = ELT(rand_int(1,2),
                'Yes',
                'No');
        END IF;

        -- Attrition Type
        IF RAND() < 0.02 THEN
            SET v_attrition = ELT(rand_int(1,3),
                'Voluntaryy',
                'Forced',
                'Unknown');
        ELSE
            SET v_attrition = ELT(rand_int(1,2),
                'Voluntary',
                'Involuntary');
        END IF;

        -- Replacement Hired Flag
        IF RAND() < 0.03 THEN
            SET v_replace = NULL;
        ELSE
            SET v_replace = ELT(rand_int(1,2),
                'Yes',
                'No');
        END IF;

        INSERT INTO Resignations
        (
            resignation_id,
            employee_id,
            resignation_date,
            last_working_date,
            resignation_reason,
            notice_period_days,
            exit_interview_score,
            rehire_eligible,
            attrition_type,
            replacement_hired_flag
        )

        VALUES
        (
            4000000 + i,
            v_emp,
            v_resign,
            v_last,
            v_reason,
            v_notice,
            v_score,
            v_rehire,
            v_attrition,
            v_replace
        );

        IF i % 1000 = 0 THEN
            COMMIT;
            START TRANSACTION;
        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END $$

DELIMITER ;

CALL generate_resignations();

SELECT COUNT(*) FROM Resignations;



-- Insert the data in projects table
DELIMITER $$

CREATE PROCEDURE generate_projects()

BEGIN

    DECLARE i BIGINT DEFAULT 1;

    DECLARE v_project_id INT;
    DECLARE v_project_name VARCHAR(150);
    DECLARE v_emp INT;
    DECLARE v_role VARCHAR(80);
    DECLARE v_alloc DECIMAL(5,2);
    DECLARE v_start DATE;
    DECLARE v_end DATE;
    DECLARE v_status VARCHAR(30);
    DECLARE v_workload DECIMAL(5,2);

    START TRANSACTION;

    WHILE i <= 40000 DO

        -- Project ID
        IF RAND() < 0.02 THEN
            SET v_project_id = rand_int(9000,9999);
        ELSE
            SET v_project_id = rand_int(2001,2500);
        END IF;

        -- Project Name
        SET v_project_name = ELT(rand_int(1,10),
            'Banking Dashboard Migration',
            'Customer Analytics Platform',
            'HR Automation System',
            'Retail Sales Forecasting',
            'Cloud Infrastructure Upgrade',
            'Fraud Detection Engine',
            'Employee Performance Tracker',
            'Supply Chain Optimization',
            'Insurance Claim Portal',
            'Healthcare Data Warehouse'
        );

        -- Extra spaces
        IF RAND() < 0.02 THEN
            SET v_project_name = CONCAT('  ', v_project_name, '  ');
        END IF;

        -- Valid Employee IDs only
        SET v_emp = 10000 + rand_int(1,25000);

        -- Project Role
        IF RAND() < 0.02 THEN
            SET v_role = ELT(rand_int(1,4),
                'developer',
                'DEVELOPER',
                'data analyst',
                'LEAD');
        ELSE
            SET v_role = ELT(rand_int(1,5),
                'Data Analyst',
                'Developer',
                'Lead',
                'QA Engineer',
                'Project Manager');
        END IF;

        -- Allocation Percentage
        IF RAND() < 0.01 THEN
            SET v_alloc = ELT(rand_int(1,2),
                120.00,
                150.00);
        ELSE
            SET v_alloc = ROUND(20 + RAND()*80,2);
        END IF;

        -- Project Start Date
        IF RAND() < 0.01 THEN
            SET v_start = DATE_ADD(
                CURDATE(),
                INTERVAL rand_int(1,365) DAY
            );
        ELSE
            SET v_start = rand_date('2020-01-01','2025-12-31');
        END IF;

        -- Project End Date
        IF RAND() < 0.01 THEN
            SET v_end = DATE_SUB(
                v_start,
                INTERVAL rand_int(1,60) DAY
            );
        ELSE
            SET v_end = DATE_ADD(
                v_start,
                INTERVAL rand_int(30,365) DAY
            );
        END IF;

        -- Project Status
        IF RAND() < 0.02 THEN
            SET v_status = ELT(rand_int(1,3),
                'Actve',
                'Done',
                'In Delay');
        ELSE
            SET v_status = ELT(rand_int(1,3),
                'Active',
                'Completed',
                'Delayed');
        END IF;

        -- Workload Score
        IF RAND() < 0.01 THEN
            SET v_workload = ELT(rand_int(1,2),
                120.00,
                150.00);
        ELSE
            SET v_workload = ROUND(40 + RAND()*60,2);
        END IF;

        INSERT INTO Projects
        (
            project_assignment_id,
            project_id,
            project_name,
            employee_id,
            project_role,
            allocation_percentage,
            project_start_date,
            project_end_date,
            project_status,
            workload_score
        )

        VALUES
        (
            3000000 + i,
            v_project_id,
            v_project_name,
            v_emp,
            v_role,
            v_alloc,
            v_start,
            v_end,
            v_status,
            v_workload
        );

        IF i % 5000 = 0 THEN
            COMMIT;
            START TRANSACTION;
        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END $$

DELIMITER ;

CALL generate_projects();

select count(*) From attendance;
select count(*) From departments;
select count(*) From employees;
select count(*) From managers;
select count(*) From performance_reviews;
select count(*) From promotions;
select count(*) From resignations;
select count(*) From salaries;
SELECT COUNT(*) FROM Projects;

select * from employees where age< 20 or age > 60;

select * from employees;

select * from managers;

select * from managers where retention_score>100;

select distinct(location) from managers;

SELECT designation, COUNT(*) AS count
FROM employees
GROUP BY designation
ORDER BY count DESC;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE employees;
SET FOREIGN_KEY_CHECKS = 1;

select count(*) from employees;

desc employees;

ALTER TABLE employees
ADD COLUMN location VARCHAR(50),
ADD COLUMN work_mode VARCHAR(30);

desc employees;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE departments;
SET FOREIGN_KEY_CHECKS = 1;

select count(*) from departments;

desc departments;

ALTER TABLE departments
ADD COLUMN business_unit VARCHAR(100),
ADD COLUMN approved_headcount INT,
ADD COLUMN department_status VARCHAR(20);

DESCRIBE departments;

INSERT INTO departments 
(department_id, department_name, business_unit, location, head_of_department, budget, approved_headcount, department_status)
VALUES
(1, 'Data Analytics', 'Technology Services', 'Hyderabad', 'Anita Reddy', 25000000.00, 1200, 'Active'),
(2, 'data analytics', 'Technology Services', 'Hyderabad', ' Anita Reddy ', 26000000.00, 1100, 'active'),
(3, 'Software Engineering', 'Tech Services', 'Bengaluru', 'Ravi Kumar', 50000000.00, 2000, 'Active'),
(4, 'Cloud Operations', NULL, 'Chennai', 'Suresh Menon', 18000000.00, 800, 'Active'),
(5, 'Customer Support', 'Operations', 'Hyderabad', 'Priya Nair', 12000000.00, 1500, 'ACTIVE'),
(6, 'Finance', 'Corporate', 'Mumbai', 'Anil Sharma', 30000000.00, 600, 'Active'),
(7, 'HR', 'Corporate', 'mumbai', 'Neha Joshi', -5000000.00, 300, 'Active'),
(8, 'Sales', 'Business Unit', 'Delhi', 'Rohit Verma', 45000000.00, 900, 'Inactive'),
(9, 'Marketing ', 'Business Unit', 'Delhi NCR', 'Kavita Singh', 22000000.00, 700, 'Active'),
(10, 'Project Delivery', 'Technology Services', 'Hyderabad', 'Arjun Rao', 60000000.00, 1800, 'Active'),
(11, 'Data science', 'Technology services', 'Hyderabad', 'Sneha Iyer', 27000000.00, 1000, 'Active'),
(12, 'AI Research', 'Innovation', 'Bangalore', 'Dr. Meera Rao', 75000000.00, 400, 'ACTIVE'),
(13, 'Cyber Security', 'Technology Services', 'Hyderabad', 'Vikram Patel', 35000000.00, 5000, 'Active'),
(14, 'IT Support', 'Operations', 'Chennai', NULL, 15000000.00, 900, 'Active'),
(15, 'DevOps', 'Technology Services', 'Bengaluru', 'Karthik Reddy', 40000000.00, -200, 'Active'),
(16, 'Business Intelligence', 'Technology Services', 'Hyderabad', 'Lavanya Devi', 32000000.00, 850, 'active'),
(17, 'Quality Assurance', 'Tech Services', 'Pune', 'Manoj Singh', 28000000.00, 750, 'Active'),
(18, 'Research & Development', 'Innovation', 'Bangalore', 'Dr. Rajesh', 90000000.00, 300, 'Active'),
(19, 'Sales ', 'business unit', 'Delhi', 'Rohit Verma', 47000000.00, 950, 'Active'),
(20, 'Finance & Accounts', 'Corporate', 'Mumbai', 'Anil Sharma ', 31000000.00, 650, 'Active'),
(21, 'Human Resources', 'Corporate', 'Mumbai', 'Neha Joshi', 28000000.00, 400, 'ACTIVE'),
(22, 'Operations', 'Operations', 'Hyderabad', 'Sunil Kumar', 20000000.00, 1300, 'Active'),
(23, 'Product Management', 'Technology Services', 'Bengaluru', 'Arjun Rao', 55000000.00, 600, 'Active'),
(24, 'data Analytics', 'Technology Services', 'Hyderabad', 'Anita Reddy', 25500000.00, 1200, 'ACTIVE'),
(25, 'Administration', 'Corporate', 'Chennai', '   Lakshmi Devi   ', 10000000.00, 500, 'Inactive');

select count(*) from departments;


select count(*) from employees;

DELIMITER $$

CREATE PROCEDURE generate_employees_full()
BEGIN
    DECLARE i INT DEFAULT 1;

    DECLARE v_dept INT;
    DECLARE v_mgr INT;
    DECLARE v_age INT;
    DECLARE v_emp_type VARCHAR(30);
    DECLARE v_status VARCHAR(30);
    DECLARE v_gender VARCHAR(20);
    DECLARE v_join_dt DATE;
    DECLARE v_desig VARCHAR(80);
    DECLARE v_name VARCHAR(100);
    DECLARE v_location VARCHAR(50);
    DECLARE v_work_mode VARCHAR(30);

    WHILE i <= 25000 DO

        /* -------------------------
           Department (1–25)
        --------------------------*/
        SET v_dept = FLOOR(1 + RAND() * 25);

        /* -------------------------
           Manager (3% NULL)
        --------------------------*/
        IF RAND() < 0.03 THEN
            SET v_mgr = NULL;
        ELSE
            SET v_mgr = 500 + FLOOR(1 + RAND() * 2000);
        END IF;

        /* -------------------------
           Age (with outliers 1%)
        --------------------------*/
        IF RAND() < 0.01 THEN
            SET v_age = IF(RAND() < 0.5, 17, 85);
        ELSE
            SET v_age = FLOOR(22 + RAND() * 39); -- 22–60
        END IF;

        /* -------------------------
           Gender (inconsistent)
        --------------------------*/
        SET v_gender = ELT(FLOOR(1 + RAND() * 3), 'Male', 'Female', 'Other');
        IF RAND() < 0.02 THEN
            SET v_gender = LOWER(v_gender);
        END IF;

        /* -------------------------
           Employment Type
        --------------------------*/
        IF RAND() < 0.02 THEN
            SET v_emp_type = NULL;
        ELSE
            SET v_emp_type = ELT(FLOOR(1 + RAND() * 3),
                'Full-Time', 'Contract', 'Intern'
            );
        END IF;

        /* -------------------------
           Employee Status (dirty labels)
        --------------------------*/
        IF RAND() < 0.01 THEN
            SET v_status = ELT(FLOOR(1 + RAND() * 2), 'Inactive', 'Exited');
        ELSE
            SET v_status = ELT(FLOOR(1 + RAND() * 3), 'Active', 'Active', 'Resigned');
        END IF;

        /* -------------------------
           Joining Date (some future dates)
        --------------------------*/
        IF RAND() < 0.01 THEN
            SET v_join_dt = DATE_ADD(CURDATE(), INTERVAL FLOOR(1 + RAND() * 300) DAY);
        ELSE
            SET v_join_dt = DATE_ADD('2015-01-01',
                             INTERVAL FLOOR(RAND() * 3650) DAY);
        END IF;

        /* -------------------------
           Designation (with trailing space issue)
        --------------------------*/
        SET v_desig = ELT(FLOOR(1 + RAND() * 15),
            'Software Engineer','Data Analyst','HR Executive','Finance Analyst',
            'Sales Executive','QA Engineer','DevOps Engineer','Product Manager',
            'Business Analyst','Cloud Architect','Cybersecurity Analyst',
            'ML Engineer','UI Designer','Project Manager','Intern'
        );

        IF RAND() < 0.02 THEN
            SET v_desig = CONCAT(v_desig, ' ');
        END IF;

        /* -------------------------
           Location (inconsistent casing)
        --------------------------*/
        SET v_location = ELT(FLOOR(1 + RAND() * 6),
            'Hyderabad','Bengaluru','Chennai','Pune','Delhi','Mumbai'
        );

        IF RAND() < 0.02 THEN
            SET v_location = LOWER(v_location);
        END IF;

        /* -------------------------
           Work Mode (NULL + casing issues)
        --------------------------*/
        IF RAND() < 0.02 THEN
            SET v_work_mode = NULL;
        ELSE
            SET v_work_mode = ELT(FLOOR(1 + RAND() * 3),
                'Office','Hybrid','Remote'
            );
        END IF;

        /* -------------------------
           Employee Name (NULL + extra spaces)
        --------------------------*/
        SET v_name = CONCAT(
            ELT(FLOOR(1 + RAND() * 20),
                'Rahul','Priya','Arun','Kavitha','Suresh','Deepa','Rajesh',
                'Sneha','Vikram','Meera','Rohit','Anita','Kiran','Lakshmi',
                'Naveen','Pooja','Divya','Bala','Ganesh','Sujatha'
            ),
            ' ',
            ELT(FLOOR(1 + RAND() * 20),
                'Kumar','Sharma','Patel','Reddy','Nair','Rao','Iyer','Joshi',
                'Menon','Desai','Verma','Gupta','Pillai','Krishnan','Jain',
                'Murthy','Venkat','Sundar','Mehta','Singh'
            )
        );

        IF RAND() < 0.01 THEN SET v_name = NULL; END IF;
        IF RAND() < 0.01 THEN SET v_name = CONCAT('  ', v_name, '  '); END IF;

        /* -------------------------
           INSERT INTO TABLE
        --------------------------*/
        INSERT INTO Employees (
            employee_id,
            employee_name,
            gender,
            age,
            department_id,
            designation,
            location,
            joining_date,
            employment_type,
            employee_status,
            manager_id,
            work_mode
        )
        VALUES (
            10000 + i,
            v_name,
            v_gender,
            v_age,
            v_dept,
            v_desig,
            v_location,
            v_join_dt,
            v_emp_type,
            v_status,
            v_mgr,
            v_work_mode
        );

        SET i = i + 1;
    END WHILE;

END$$

DELIMITER ;

CALL generate_employees_full();

select count(*) from employees;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE attendance;
SET FOREIGN_KEY_CHECKS = 1;

select count(*) from attendance;

desc attendance;

ALTER TABLE attendance
ADD COLUMN working_hours DECIMAL(5,2),
ADD COLUMN leave_type VARCHAR(30),
ADD COLUMN shift VARCHAR(20);

desc attendance;

DELIMITER $$

CREATE PROCEDURE generate_attendance_500k()
BEGIN
    DECLARE i INT DEFAULT 1;

    DECLARE v_emp_id INT;
    DECLARE v_date DATE;
    DECLARE v_status VARCHAR(20);
    DECLARE v_login TIME;
    DECLARE v_logout TIME;
    DECLARE v_work DECIMAL(5,2);
    DECLARE v_ot DECIMAL(5,2);
    DECLARE v_leave VARCHAR(30);
    DECLARE v_shift VARCHAR(20);

    WHILE i <= 500000 DO

        /* -----------------------
           Employee ID (assume 25k employees)
        ------------------------*/
        SET v_emp_id = 10000 + FLOOR(1 + RAND() * 25000);

        /* -----------------------
           Attendance Date (2019–2026 + some future dates)
        ------------------------*/
        IF RAND() < 0.01 THEN
            SET v_date = DATE_ADD(CURDATE(), INTERVAL FLOOR(RAND() * 200) DAY);
        ELSE
            SET v_date = DATE_ADD('2019-01-01', INTERVAL FLOOR(RAND() * 2500) DAY);
        END IF;

        /* -----------------------
           Attendance Status (dirty data)
        ------------------------*/
        SET v_status = ELT(FLOOR(1 + RAND() * 4),
            'Present', 'Absent', 'WFH', 'Leave'
        );

        IF RAND() < 0.02 THEN
            SET v_status = LOWER(v_status);
        END IF;

        /* -----------------------
           Login Time (NULL + realistic range)
        ------------------------*/
        IF RAND() < 0.05 THEN
            SET v_login = NULL;
        ELSE
            SET v_login = ADDTIME('08:00:00',
                SEC_TO_TIME(FLOOR(RAND() * 3600)) -- 8:00–9:00
            );
        END IF;

        /* -----------------------
           Logout Time (some invalid cases)
        ------------------------*/
        IF RAND() < 0.03 THEN
            SET v_logout = NULL;
        ELSE
            SET v_logout = ADDTIME('17:00:00',
                SEC_TO_TIME(FLOOR(RAND() * 7200)) -- 5–7 PM+
            );
        END IF;

        /* -----------------------
           Working Hours (with outliers + negatives)
        ------------------------*/
        IF RAND() < 0.01 THEN
            SET v_work = -FLOOR(RAND() * 5); -- negative issue
        ELSEIF RAND() < 0.01 THEN
            SET v_work = 20 + RAND() * 10;   -- extreme outlier
        ELSE
            SET v_work = ROUND(6 + RAND() * 4, 2); -- normal 6–10 hrs
        END IF;

        /* -----------------------
           Overtime Hours (outliers up to 18)
        ------------------------*/
        IF RAND() < 0.02 THEN
            SET v_ot = 10 + RAND() * 8;
        ELSE
            SET v_ot = ROUND(RAND() * 4, 2);
        END IF;

        /* -----------------------
           Leave Type (missing values included)
        ------------------------*/
        IF v_status = 'Leave' THEN
            SET v_leave = ELT(FLOOR(1 + RAND() * 3),
                'Sick', 'Casual', 'Earned'
            );
        ELSE
            SET v_leave = NULL;
        END IF;

        IF RAND() < 0.02 THEN
            SET v_leave = NULL;
        END IF;

        /* -----------------------
           Shift (mixed casing)
        ------------------------*/
        SET v_shift = ELT(FLOOR(1 + RAND() * 3),
            'Morning', 'Evening', 'Night'
        );

        IF RAND() < 0.02 THEN
            SET v_shift = LOWER(v_shift);
        END IF;

        /* -----------------------
           INSERT
        ------------------------*/
        INSERT INTO Attendance (
            attendance_id,
            employee_id,
            attendance_date,
            attendance_status,
            login_time,
            logout_time,
            working_hours,
            overtime_hours,
            leave_type,
            shift
        )
        VALUES (
            9000000 + i,
            v_emp_id,
            v_date,
            v_status,
            v_login,
            v_logout,
            v_work,
            v_ot,
            v_leave,
            v_shift
        );

        SET i = i + 1;

    END WHILE;

END$$

DELIMITER ;


CALL generate_attendance_500k();

select count(*) from attendance;

select * from attendance;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE performance_reviews;
SET FOREIGN_KEY_CHECKS = 1;

select count(*) from performance_reviews;

desc performance_reviews;

ALTER TABLE performance_reviews
ADD COLUMN technical_score DECIMAL(3,2),
ADD COLUMN communication_score DECIMAL(3,2),
ADD COLUMN review_date DATE,
ADD COLUMN reviewer_manager_id INT;

desc performance_reviews;

DELIMITER $$

CREATE PROCEDURE generate_performance_reviews()
BEGIN
    DECLARE i INT DEFAULT 1;

    -- Starting IDs (adjust if needed)
    DECLARE review_id_base BIGINT DEFAULT 7000001;

    WHILE i <= 75000 DO

        INSERT INTO PERFORMANCE_REVIEWS (
            review_id,
            employee_id,
            review_period,
            performance_score,
            technical_score,
            communication_score,
            manager_feedback,
            promotion_recommended,
            review_date,
            reviewer_manager_id
        )
        VALUES (
            review_id_base + i,

            -- Employee IDs (25k employees range)
            FLOOR(10001 + RAND() * 25000),

            -- Review period (Q1-2022 to Q4-2025)
            CONCAT(
                'Q',
                FLOOR(1 + RAND() * 4),
                '-',
                FLOOR(2022 + RAND() * 4)
            ),

            -- Performance score (1–5 with outliers)
            CASE 
                WHEN RAND() < 0.02 THEN ROUND(5 + RAND() * 2, 2)   -- invalid high outliers
                ELSE ROUND(1 + RAND() * 4, 2)
            END,

            -- Technical score
            CASE 
                WHEN RAND() < 0.03 THEN NULL
                ELSE ROUND(1 + RAND() * 4, 2)
            END,

            -- Communication score (with outliers)
            CASE 
                WHEN RAND() < 0.02 THEN ROUND(RAND() * 6, 2)
                ELSE ROUND(1 + RAND() * 4, 2)
            END,

            -- Manager feedback (with NULL injection)
            CASE 
                WHEN RAND() < 0.03 THEN NULL
                WHEN RAND() < 0.33 THEN 'Strong technical performance'
                WHEN RAND() < 0.66 THEN 'Good collaboration and communication'
                ELSE 'Needs improvement in consistency'
            END,

            -- Promotion recommendation (inconsistent casing)
            CASE 
                WHEN RAND() < 0.5 THEN 'Yes'
                WHEN RAND() < 0.9 THEN 'No'
                ELSE 'yes'
            END,

            -- Review date (some future dates intentionally)
            CASE 
                WHEN RAND() < 0.02 
                    THEN DATE_ADD('2026-01-01', INTERVAL FLOOR(RAND()*200) DAY)
                ELSE DATE_ADD('2022-01-01', INTERVAL FLOOR(RAND()*1500) DAY)
            END,

            -- Manager IDs (2000 managers)
            FLOOR(1 + RAND() * 2000)
        );

        SET i = i + 1;
    END WHILE;

END$$

DELIMITER ;

CALL generate_performance_reviews();

select count(*) from performance_reviews;

select * from performance_reviews;

select * from training_records;

select distinct(completion_status) from training_records;

SELECT *
FROM training_records
WHERE completion_date < enrollment_date;

select * from training_records where certification_score< 0 or certification_score> 0;

select count(distinct(department_name)) from departments;

SELECT *
FROM TRAINING_RECORDS
WHERE training_cost < 0;

SELECT *
FROM TRAINING_RECORDS
WHERE training_cost > 50000;

select * from salaries;

SELECT *
FROM salaries
WHERE base_salary<0;

select * from salaries where bonus_amount is null;

select * from salaries where bonus_amount>400000;

select salary_band from salaries;


select * from employees where age<20 or age>60;

select * from employees;

select distinct(work_mode) from employees;

select * from employees where manager_id is null;

select * from departments;

select distinct(shift) from attendance;

SELECT *
FROM ATTENDANCE
WHERE logout_time < login_time;

select distinct(attendance_status) from attendance;

select * from performance_reviews where performance_score>5 or performance_score<1;

SELECT DISTINCT promotion_recommended
FROM PERFORMANCE_REVIEWS;

SELECT *
FROM PERFORMANCE_REVIEWS
WHERE review_date > CURDATE();

SELECT *
FROM PERFORMANCE_REVIEWS pr
WHERE reviewer_manager_id NOT IN (
    SELECT manager_id
    FROM MANAGERS
);

SELECT *
FROM ATTENDANCE
WHERE attendance_date > CURDATE();

select * from departments;

select * from employees;

select * from attendance;

select * from managers;

select * from performance_reviews;

select * from projects;

select * from promotions;

select * from resignations;

select * from salaries;

select * from training_records;

select * from managers where manager_name is null;

select * from managers where experience_years<0 ;

use nexacore_hr;

select * from promotions where promotion_reason is null;