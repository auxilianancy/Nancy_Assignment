-- ============================================================
--  LEAVE MANAGEMENT SYSTEM — MySQL Queries
--  Covers: DDL, DML, Validation, Business Rules, Reports
-- ============================================================


-- ============================================================
-- SECTION 1: DDL — CREATE TABLES
-- ============================================================

CREATE DATABASE IF NOT EXISTS leave_management;
USE leave_management;

-- 1.1 Employees table
CREATE TABLE employees (
    employee_id   VARCHAR(20)  PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    leave_balance INT          NOT NULL DEFAULT 30,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_leave_balance CHECK (leave_balance >= 0)
);

-- 1.2 Leave requests table
CREATE TABLE leave_requests (
    leave_id       INT          PRIMARY KEY AUTO_INCREMENT,
    employee_id    VARCHAR(20)  NOT NULL,
    leave_type     ENUM('CASUAL', 'SICK', 'EARNED') NOT NULL,
    number_of_days INT          NOT NULL,
    reason         TEXT         NOT NULL,
    request_date   DATE         NOT NULL,
    start_date     DATE         NOT NULL,
    end_date       DATE         NOT NULL,
    status         ENUM('PENDING', 'APPROVED', 'REJECTED') DEFAULT 'PENDING',
    created_at     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT chk_days_pos   CHECK (number_of_days > 0),
    CONSTRAINT chk_date_range CHECK (end_date >= start_date)
);

-- 1.3 Annual leave usage tracker (enforces 20-day/year cap)
CREATE TABLE annual_leave_usage (
    usage_id       INT         PRIMARY KEY AUTO_INCREMENT,
    employee_id    VARCHAR(20) NOT NULL,
    year           YEAR        NOT NULL,
    total_days_used INT        NOT NULL DEFAULT 0,
    UNIQUE KEY uq_emp_year (employee_id, year),
    CONSTRAINT fk_usage_emp  FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT chk_days_used CHECK (total_days_used >= 0)
);


-- ============================================================
-- SECTION 2: DML — SAMPLE DATA
-- ============================================================

INSERT INTO employees (employee_id, name, leave_balance) VALUES
('EMP001', 'Arjun Sharma',   30),
('EMP002', 'Priya Nair',     25),
('EMP003', 'Karthik Rajan',  30),
('EMP004', 'Divya Menon',    20),
('EMP005', 'Suresh Kumar',   30);

INSERT INTO annual_leave_usage (employee_id, year, total_days_used) VALUES
('EMP001', YEAR(CURDATE()), 0),
('EMP002', YEAR(CURDATE()), 12),
('EMP003', YEAR(CURDATE()), 0),
('EMP004', YEAR(CURDATE()), 18),
('EMP005', YEAR(CURDATE()), 0);


-- ============================================================
-- SECTION 3: VALIDATION QUERIES
-- (Run these BEFORE inserting a leave request)
-- ============================================================

-- 3.1 Check if employee exists
SELECT employee_id, name, leave_balance
FROM employees
WHERE employee_id = 'EMP001';
-- If 0 rows → throw EmployeeNotFoundException

-- 3.2 Check sufficient leave balance
SELECT leave_balance
FROM employees
WHERE employee_id = 'EMP001'
  AND leave_balance >= 5;          -- replace 5 with requested days
-- If 0 rows → throw InsufficientLeaveBalanceException

-- 3.3 Check annual 20-day cap (advanced requirement)
SELECT (20 - COALESCE(total_days_used, 0)) AS remaining_annual_quota
FROM annual_leave_usage
WHERE employee_id = 'EMP001'
  AND year = YEAR(CURDATE());
-- If remaining_annual_quota < requested days → throw InvalidLeaveRequestException

-- 3.4 Check consecutive SICK leave rule (max 5 days)
--     Counts approved sick days overlapping or adjacent to the requested period
SELECT COALESCE(SUM(number_of_days), 0) AS consecutive_sick_days
FROM leave_requests
WHERE employee_id  = 'EMP001'
  AND leave_type   = 'SICK'
  AND status       = 'APPROVED'
  AND end_date    >= DATE_SUB('2025-07-01', INTERVAL 5 DAY)  -- requested start_date
  AND start_date  <= '2025-07-05';                            -- requested end_date
-- If consecutive_sick_days + requested_days > 5 → throw InvalidLeaveRequestException

-- 3.5 Detect duplicate/overlapping request for same employee
SELECT leave_id
FROM leave_requests
WHERE employee_id = 'EMP001'
  AND status IN ('PENDING', 'APPROVED')
  AND start_date <= '2025-07-05'   -- requested end_date
  AND end_date   >= '2025-07-01';  -- requested start_date
-- If rows exist → throw InvalidLeaveRequestException (overlapping leave)


-- ============================================================
-- SECTION 4: LEAVE APPLICATION — INSERT + BALANCE UPDATE
-- (Wrap in a transaction; deduct only after all validations pass)
-- ============================================================

START TRANSACTION;

-- Step 1: Insert the approved leave request
INSERT INTO leave_requests
    (employee_id, leave_type, number_of_days, reason, request_date, start_date, end_date, status)
VALUES
    ('EMP001', 'SICK', 3, 'High fever and doctor-advised rest',
     CURDATE(), '2025-07-01', '2025-07-03', 'APPROVED');

-- Step 2: Deduct from leave balance
UPDATE employees
SET leave_balance = leave_balance - 3
WHERE employee_id = 'EMP001'
  AND leave_balance >= 3;          -- guard against race condition

-- Step 3: Update or insert annual usage record
INSERT INTO annual_leave_usage (employee_id, year, total_days_used)
VALUES ('EMP001', YEAR(CURDATE()), 3)
ON DUPLICATE KEY UPDATE total_days_used = total_days_used + 3;

COMMIT;
-- On any error: ROLLBACK;


-- ============================================================
-- SECTION 5: STATUS MANAGEMENT
-- ============================================================

-- 5.1 Approve a pending request (and deduct balance)
UPDATE leave_requests
SET status = 'APPROVED'
WHERE leave_id    = 10
  AND status      = 'PENDING';

-- 5.2 Reject a request (no balance change needed)
UPDATE leave_requests
SET status = 'REJECTED'
WHERE leave_id = 10
  AND status   = 'PENDING';

-- 5.3 Cancel an approved request (restore balance)
START TRANSACTION;

UPDATE employees e
JOIN leave_requests lr ON e.employee_id = lr.employee_id
SET e.leave_balance = e.leave_balance + lr.number_of_days
WHERE lr.leave_id = 10
  AND lr.status   = 'APPROVED';

UPDATE annual_leave_usage alu
JOIN leave_requests lr ON alu.employee_id = lr.employee_id
SET alu.total_days_used = alu.total_days_used - lr.number_of_days
WHERE lr.leave_id = 10
  AND alu.year    = YEAR(lr.start_date);

UPDATE leave_requests
SET status = 'REJECTED'
WHERE leave_id = 10;

COMMIT;


-- ============================================================
-- SECTION 6: RETRIEVAL QUERIES
-- ============================================================

-- 6.1 All leave requests for one employee
SELECT
    lr.leave_id,
    lr.leave_type,
    lr.number_of_days,
    lr.start_date,
    lr.end_date,
    lr.status,
    lr.reason
FROM leave_requests lr
WHERE lr.employee_id = 'EMP001'
ORDER BY lr.request_date DESC;

-- 6.2 All pending requests (for admin dashboard)
SELECT
    lr.leave_id,
    e.name          AS employee_name,
    lr.employee_id,
    lr.leave_type,
    lr.number_of_days,
    lr.start_date,
    lr.end_date,
    lr.reason
FROM leave_requests lr
JOIN employees e ON lr.employee_id = e.employee_id
WHERE lr.status = 'PENDING'
ORDER BY lr.request_date ASC;

-- 6.3 Leave balance summary for all employees
SELECT
    e.employee_id,
    e.name,
    e.leave_balance                                        AS current_balance,
    COALESCE(alu.total_days_used, 0)                      AS days_used_this_year,
    (20 - COALESCE(alu.total_days_used, 0))               AS annual_quota_remaining
FROM employees e
LEFT JOIN annual_leave_usage alu
       ON e.employee_id = alu.employee_id
      AND alu.year      = YEAR(CURDATE())
ORDER BY e.name;

-- 6.4 Leaves by type for a given employee in current year
SELECT
    leave_type,
    COUNT(*)          AS request_count,
    SUM(number_of_days) AS total_days
FROM leave_requests
WHERE employee_id = 'EMP001'
  AND YEAR(start_date) = YEAR(CURDATE())
  AND status = 'APPROVED'
GROUP BY leave_type;

-- 6.5 Employees on leave today
SELECT
    e.employee_id,
    e.name,
    lr.leave_type,
    lr.start_date,
    lr.end_date
FROM leave_requests lr
JOIN employees e ON lr.employee_id = e.employee_id
WHERE lr.status    = 'APPROVED'
  AND lr.start_date <= CURDATE()
  AND lr.end_date   >= CURDATE();


-- ============================================================
-- SECTION 7: REPORT QUERIES
-- ============================================================

-- 7.1 Monthly leave report — requests count per month (current year)
SELECT
    MONTHNAME(start_date) AS month,
    COUNT(*)              AS total_requests,
    SUM(number_of_days)   AS total_days
FROM leave_requests
WHERE YEAR(start_date) = YEAR(CURDATE())
  AND status           = 'APPROVED'
GROUP BY MONTH(start_date), MONTHNAME(start_date)
ORDER BY MONTH(start_date);

-- 7.2 Employees who have exhausted annual quota (>= 20 days)
SELECT
    e.employee_id,
    e.name,
    alu.total_days_used
FROM annual_leave_usage alu
JOIN employees e ON alu.employee_id = e.employee_id
WHERE alu.year           = YEAR(CURDATE())
  AND alu.total_days_used >= 20;

-- 7.3 Employees with low leave balance (< 5 days)
SELECT employee_id, name, leave_balance
FROM employees
WHERE leave_balance < 5
ORDER BY leave_balance ASC;

-- 7.4 Leave frequency by type across all employees
SELECT
    leave_type,
    COUNT(*)              AS total_requests,
    SUM(number_of_days)   AS total_days_taken,
    COUNT(DISTINCT employee_id) AS unique_employees
FROM leave_requests
WHERE status = 'APPROVED'
GROUP BY leave_type;

-- 7.5 Top 5 employees by leave days taken this year
SELECT
    e.name,
    e.employee_id,
    COALESCE(alu.total_days_used, 0) AS days_taken
FROM employees e
LEFT JOIN annual_leave_usage alu
       ON e.employee_id = alu.employee_id
      AND alu.year      = YEAR(CURDATE())
ORDER BY days_taken DESC
LIMIT 5;


-- ============================================================
-- SECTION 8: STORED PROCEDURE — APPLY FOR LEAVE
-- (Encapsulates all validations + insert in one call)
-- ============================================================

DELIMITER $$

CREATE PROCEDURE apply_for_leave (
    IN  p_employee_id    VARCHAR(20),
    IN  p_leave_type     VARCHAR(10),
    IN  p_days           INT,
    IN  p_reason         TEXT,
    IN  p_start_date     DATE,
    IN  p_end_date       DATE,
    OUT p_result_message VARCHAR(255)
)
BEGIN
    DECLARE v_balance       INT DEFAULT 0;
    DECLARE v_annual_used   INT DEFAULT 0;
    DECLARE v_sick_consec   INT DEFAULT 0;
    DECLARE v_overlap_count INT DEFAULT 0;
    DECLARE v_emp_count     INT DEFAULT 0;

    -- Validate employee exists
    SELECT COUNT(*) INTO v_emp_count
    FROM employees WHERE employee_id = p_employee_id;

    IF v_emp_count = 0 THEN
        SET p_result_message = 'ERROR: EmployeeNotFoundException — employee not found.';
        LEAVE apply_for_leave;  -- label trick to exit procedure early without SIGNAL for simplicity
    END IF;

    -- Validate reason not blank
    IF p_reason IS NULL OR TRIM(p_reason) = '' THEN
        SET p_result_message = 'ERROR: InvalidLeaveRequestException — reason cannot be blank.';
        LEAVE apply_for_leave;
    END IF;

    -- Validate days > 0
    IF p_days <= 0 THEN
        SET p_result_message = 'ERROR: InvalidLeaveRequestException — days must be greater than 0.';
        LEAVE apply_for_leave;
    END IF;

    -- Check leave balance
    SELECT leave_balance INTO v_balance
    FROM employees WHERE employee_id = p_employee_id;

    IF v_balance < p_days THEN
        SET p_result_message = 'ERROR: InsufficientLeaveBalanceException — not enough leave balance.';
        LEAVE apply_for_leave;
    END IF;

    -- Check annual 20-day cap
    SELECT COALESCE(total_days_used, 0) INTO v_annual_used
    FROM annual_leave_usage
    WHERE employee_id = p_employee_id AND year = YEAR(p_start_date);

    IF (v_annual_used + p_days) > 20 THEN
        SET p_result_message = 'ERROR: InvalidLeaveRequestException — annual 20-day limit would be exceeded.';
        LEAVE apply_for_leave;
    END IF;

    -- Check consecutive SICK leave rule
    IF p_leave_type = 'SICK' THEN
        SELECT COALESCE(SUM(number_of_days), 0) INTO v_sick_consec
        FROM leave_requests
        WHERE employee_id = p_employee_id
          AND leave_type  = 'SICK'
          AND status      = 'APPROVED'
          AND end_date   >= DATE_SUB(p_start_date, INTERVAL 5 DAY)
          AND start_date <= p_end_date;

        IF (v_sick_consec + p_days) > 5 THEN
            SET p_result_message = 'ERROR: InvalidLeaveRequestException — maximum 5 consecutive sick leaves exceeded.';
            LEAVE apply_for_leave;
        END IF;
    END IF;

    -- Check overlapping approved/pending requests
    SELECT COUNT(*) INTO v_overlap_count
    FROM leave_requests
    WHERE employee_id = p_employee_id
      AND status IN ('PENDING', 'APPROVED')
      AND start_date <= p_end_date
      AND end_date   >= p_start_date;

    IF v_overlap_count > 0 THEN
        SET p_result_message = 'ERROR: InvalidLeaveRequestException — overlapping leave request exists.';
        LEAVE apply_for_leave;
    END IF;

    -- All validations passed — apply the leave
    START TRANSACTION;

    INSERT INTO leave_requests
        (employee_id, leave_type, number_of_days, reason, request_date, start_date, end_date, status)
    VALUES
        (p_employee_id, p_leave_type, p_days, p_reason, CURDATE(), p_start_date, p_end_date, 'APPROVED');

    UPDATE employees
    SET leave_balance = leave_balance - p_days
    WHERE employee_id = p_employee_id;

    INSERT INTO annual_leave_usage (employee_id, year, total_days_used)
    VALUES (p_employee_id, YEAR(p_start_date), p_days)
    ON DUPLICATE KEY UPDATE total_days_used = total_days_used + p_days;

    COMMIT;

    SET p_result_message = 'SUCCESS: Leave applied successfully.';

END$$
DELIMITER ;

-- How to call the stored procedure:
CALL apply_for_leave(
    'EMP001',
    'SICK',
    3,
    'High fever and doctor-advised rest',
    '2025-07-01',
    '2025-07-03',
    @result
);
SELECT @result;


-- ============================================================
-- SECTION 9: USEFUL INDEXES
-- ============================================================

CREATE INDEX idx_lr_employee   ON leave_requests (employee_id);
CREATE INDEX idx_lr_status     ON leave_requests (status);
CREATE INDEX idx_lr_dates      ON leave_requests (start_date, end_date);
CREATE INDEX idx_alu_emp_year  ON annual_leave_usage (employee_id, year);
