-- ============================================================
-- Library Management System
-- File: 01_stored_procedures.sql
-- Description: Parameterised routines for the everyday library
--              operations: issue, return, reserve, search, report.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

DROP PROCEDURE IF EXISTS sp_issue_book;
DROP PROCEDURE IF EXISTS sp_return_book;
DROP PROCEDURE IF EXISTS sp_reserve_book;
DROP PROCEDURE IF EXISTS sp_search_books;
DROP PROCEDURE IF EXISTS sp_member_loan_history;
DROP PROCEDURE IF EXISTS sp_branch_daily_report;
DROP PROCEDURE IF EXISTS sp_renew_membership;

DELIMITER $$

-- ------------------------------------------------------------
-- sp_issue_book : issue a book to a member for N days (default 21).
--   * checks that a copy is available
--   * checks that the member is active and has no unpaid fines over threshold
--   * inserts a loan row and decrements available_copies
-- ------------------------------------------------------------
CREATE PROCEDURE sp_issue_book(
    IN p_book_id    INT,
    IN p_member_id  INT,
    IN p_staff_id   INT,
    IN p_loan_days  INT
)
BEGIN
    DECLARE v_available INT;
    DECLARE v_status    VARCHAR(20);
    DECLARE v_unpaid    DECIMAL(10,2);

    IF p_loan_days IS NULL OR p_loan_days <= 0 THEN
        SET p_loan_days = 21;
    END IF;

    SELECT available_copies INTO v_available
      FROM books WHERE book_id = p_book_id;

    SELECT membership_status INTO v_status
      FROM members WHERE member_id = p_member_id;

    SELECT COALESCE(SUM(amount), 0) INTO v_unpaid
      FROM fines
     WHERE member_id = p_member_id AND payment_status = 'Unpaid';

    IF v_available IS NULL THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Book not found.';
    ELSEIF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Member not found.';
    ELSEIF v_available <= 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'No copies available for this book.';
    ELSEIF v_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Member is not active.';
    ELSEIF v_unpaid > 25.00 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Member has unpaid fines above the threshold.';
    ELSE
        INSERT INTO loans (book_id, member_id, issued_by,
                           loan_date, due_date, return_status)
        VALUES (p_book_id, p_member_id, p_staff_id,
                CURDATE(), DATE_ADD(CURDATE(), INTERVAL p_loan_days DAY),
                'Borrowed');

        UPDATE books
           SET available_copies = available_copies - 1
         WHERE book_id = p_book_id;
    END IF;
END$$

-- ------------------------------------------------------------
-- sp_return_book : mark a loan returned, charge a fine if overdue,
--                  restore the available copy.
-- ------------------------------------------------------------
CREATE PROCEDURE sp_return_book(
    IN p_loan_id    INT,
    IN p_is_lost    TINYINT
)
BEGIN
    DECLARE v_book_id    INT;
    DECLARE v_member_id  INT;
    DECLARE v_due_date   DATE;
    DECLARE v_overdue    INT;
    DECLARE v_fine_amt   DECIMAL(10,2);

    IF p_is_lost IS NULL THEN
        SET p_is_lost = 0;
    END IF;

    SELECT book_id, member_id, due_date
      INTO v_book_id, v_member_id, v_due_date
      FROM loans WHERE loan_id = p_loan_id;

    IF v_book_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found.';
    ELSE
        IF p_is_lost = 1 THEN
            UPDATE loans
               SET return_date = CURDATE(),
                   return_status = 'Lost'
             WHERE loan_id = p_loan_id;

            -- Lost books are not returned to the shelf, so total_copies drops.
            UPDATE books
               SET total_copies = total_copies - 1
             WHERE book_id = v_book_id;

            INSERT INTO fines (loan_id, member_id, amount, reason,
                               fine_date, payment_status)
            VALUES (p_loan_id, v_member_id, 45.00, 'Lost book replacement',
                    CURDATE(), 'Unpaid');
        ELSE
            UPDATE loans
               SET return_date = CURDATE(),
                   return_status = 'Returned'
             WHERE loan_id = p_loan_id;

            UPDATE books
               SET available_copies = available_copies + 1
             WHERE book_id = v_book_id;

            -- Fine for late return if overdue.
            IF CURDATE() > v_due_date THEN
                SET v_overdue = DATEDIFF(CURDATE(), v_due_date);
                SET v_fine_amt = v_overdue * 1.00;  -- $1 per overdue day

                INSERT INTO fines (loan_id, member_id, amount, reason,
                                   fine_date, payment_status)
                VALUES (p_loan_id, v_member_id, v_fine_amt,
                        CONCAT('Late return (', v_overdue, ' days)'),
                        CURDATE(), 'Unpaid');
            END IF;
        END IF;
    END IF;
END$$

-- ------------------------------------------------------------
-- sp_reserve_book : create a pending reservation that expires in 14 days.
-- ------------------------------------------------------------
CREATE PROCEDURE sp_reserve_book(
    IN p_book_id    INT,
    IN p_member_id  INT
)
BEGIN
    INSERT INTO reservations (book_id, member_id,
                              reservation_date, expiry_date, status)
    VALUES (p_book_id, p_member_id,
            NOW(), DATE_ADD(CURDATE(), INTERVAL 14 DAY), 'Pending');
END$$

-- ------------------------------------------------------------
-- sp_search_books : full-text search across title + description,
--                   returns a ranked result set.
-- ------------------------------------------------------------
CREATE PROCEDURE sp_search_books(IN p_keyword VARCHAR(120))
BEGIN
    SELECT b.book_id,
           b.title,
           c.name AS category,
           b.available_copies,
           MATCH(b.title, b.description)
               AGAINST(p_keyword IN NATURAL LANGUAGE MODE) AS relevance
    FROM books b
    JOIN categories c ON b.category_id = c.category_id
    WHERE MATCH(b.title, b.description) AGAINST(p_keyword IN NATURAL LANGUAGE MODE)
    ORDER BY relevance DESC, b.title;
END$$

-- ------------------------------------------------------------
-- sp_member_loan_history : full loan history for a member.
-- ------------------------------------------------------------
CREATE PROCEDURE sp_member_loan_history(IN p_member_id INT)
BEGIN
    SELECT l.loan_id,
           b.title,
           l.loan_date,
           l.due_date,
           l.return_date,
           l.return_status,
           DATEDIFF(COALESCE(l.return_date, CURDATE()), l.due_date) AS days_overdue
    FROM loans l
    JOIN books b ON l.book_id = b.book_id
    WHERE l.member_id = p_member_id
    ORDER BY l.loan_date DESC;
END$$

-- ------------------------------------------------------------
-- sp_branch_daily_report : snapshot of a branch's stock, loans and fines.
-- ------------------------------------------------------------
CREATE PROCEDURE sp_branch_daily_report(IN p_branch_id INT)
BEGIN
    SELECT br.name AS branch,
           COUNT(DISTINCT b.book_id) AS titles,
           SUM(b.total_copies)      AS total_copies,
           SUM(b.available_copies)  AS available_copies,
           (SELECT COUNT(*) FROM loans l
              JOIN books bb ON l.book_id = bb.book_id
             WHERE bb.branch_id = p_branch_id
               AND l.return_status IN ('Borrowed','Overdue')) AS active_loans,
           (SELECT COALESCE(SUM(amount),0) FROM fines f
              JOIN members mm ON f.member_id = mm.member_id
             WHERE mm.branch_id = p_branch_id
               AND f.payment_status = 'Unpaid') AS outstanding_fines
    FROM branches br
    LEFT JOIN books b ON br.branch_id = b.branch_id
    WHERE br.branch_id = p_branch_id
    GROUP BY br.branch_id, br.name;
END$$

-- ------------------------------------------------------------
-- sp_renew_membership : extend a member's membership by N months.
-- ------------------------------------------------------------
CREATE PROCEDURE sp_renew_membership(
    IN p_member_id INT,
    IN p_months    INT
)
BEGIN
    IF p_months IS NULL OR p_months <= 0 THEN
        SET p_months = 12;
    END IF;

    UPDATE members
       SET membership_expiry = DATE_ADD(GREATEST(membership_expiry, CURDATE()),
                                        INTERVAL p_months MONTH),
           membership_status = 'Active'
     WHERE member_id = p_member_id;
END$$

DELIMITER ;
