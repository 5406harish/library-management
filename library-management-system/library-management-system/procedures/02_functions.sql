-- ============================================================
-- Library Management System
-- File: 02_functions.sql
-- Description: Scalar stored functions used by queries and reports.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

DROP FUNCTION IF EXISTS fn_calculate_fine;
DROP FUNCTION IF EXISTS fn_book_availability_status;
DROP FUNCTION IF EXISTS fn_member_full_name;
DROP FUNCTION IF EXISTS fn_is_overdue;

DELIMITER $$

-- ------------------------------------------------------------
-- fn_calculate_fine : late-return fine for a given loan ($1/day, capped).
-- ------------------------------------------------------------
CREATE FUNCTION fn_calculate_fine(p_loan_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_due_date    DATE;
    DECLARE v_return_date DATE;
    DECLARE v_status      VARCHAR(20);
    DECLARE v_days        INT;

    SELECT due_date, return_date, return_status
      INTO v_due_date, v_return_date, v_status
      FROM loans
     WHERE loan_id = p_loan_id;

    IF v_status = 'Lost' THEN
        RETURN 45.00;
    END IF;

    IF v_return_date IS NULL THEN
        SET v_days = DATEDIFF(CURDATE(), v_due_date);
    ELSE
        SET v_days = DATEDIFF(v_return_date, v_due_date);
    END IF;

    IF v_days <= 0 THEN
        RETURN 0.00;
    END IF;

    -- $1 per day, capped at $30.
    RETURN LEAST(v_days * 1.00, 30.00);
END$$

-- ------------------------------------------------------------
-- fn_book_availability_status : human-readable stock label.
-- ------------------------------------------------------------
CREATE FUNCTION fn_book_availability_status(p_book_id INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avail INT;
    DECLARE v_total INT;

    SELECT available_copies, total_copies
      INTO v_avail, v_total
      FROM books
     WHERE book_id = p_book_id;

    IF v_avail IS NULL THEN
        RETURN 'Unknown';
    ELSEIF v_avail = 0 THEN
        RETURN 'Out of stock';
    ELSEIF v_avail <= 2 THEN
        RETURN 'Low stock';
    ELSEIF v_avail < v_total THEN
        RETURN 'Partially available';
    ELSE
        RETURN 'Available';
    END IF;
END$$

-- ------------------------------------------------------------
-- fn_member_full_name : convenience formatter.
-- ------------------------------------------------------------
CREATE FUNCTION fn_member_full_name(p_member_id INT)
RETURNS VARCHAR(130)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_name VARCHAR(130);
    SELECT CONCAT(first_name, ' ', last_name) INTO v_name
      FROM members WHERE member_id = p_member_id;
    RETURN v_name;
END$$

-- ------------------------------------------------------------
-- fn_is_overdue : 1 if the loan is past its due date and not returned.
-- ------------------------------------------------------------
CREATE FUNCTION fn_is_overdue(p_loan_id INT)
RETURNS TINYINT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_due   DATE;
    DECLARE v_ret   DATE;
    DECLARE v_stat  VARCHAR(20);

    SELECT due_date, return_date, return_status
      INTO v_due, v_ret, v_stat
      FROM loans
     WHERE loan_id = p_loan_id;

    IF v_stat IN ('Returned','Lost') THEN
        RETURN 0;
    END IF;

    RETURN IF(CURDATE() > v_due, 1, 0);
END$$

DELIMITER ;

-- ------------------------------------------------------------
-- Usage examples
-- ------------------------------------------------------------
-- SELECT loan_id, fn_calculate_fine(loan_id) AS estimated_fine
--   FROM loans WHERE return_status = 'Overdue';
--
-- SELECT book_id, title, fn_book_availability_status(book_id) AS status
--   FROM books ORDER BY title;
