-- ============================================================
-- Library Management System
-- File: 03_triggers.sql
-- Description: Triggers that keep available_copies, membership
--              status and reservation status consistent automatically.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

DROP TRIGGER IF EXISTS trg_loan_after_insert;
DROP TRIGGER IF EXISTS trg_loan_after_update;
DROP TRIGGER IF EXISTS trg_member_before_update;
DROP TRIGGER IF EXISTS trg_reservation_before_insert;

DELIMITER $$

-- ------------------------------------------------------------
-- trg_loan_after_insert : when a new loan is created, decrement the
--                         available copies of that book (unless it is
--                         immediately returned, e.g. a back-dated fix).
-- ------------------------------------------------------------
CREATE TRIGGER trg_loan_after_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    IF NEW.return_status IN ('Borrowed', 'Overdue', 'Lost') THEN
        UPDATE books
           SET available_copies = available_copies - 1
         WHERE book_id = NEW.book_id;
    END IF;

    IF NEW.return_status = 'Lost' THEN
        UPDATE books
           SET total_copies = total_copies - 1
         WHERE book_id = NEW.book_id;
    END IF;
END$$

-- ------------------------------------------------------------
-- trg_loan_after_update : keep books.available_copies in sync when a
--                         loan's return_status changes.
-- ------------------------------------------------------------
CREATE TRIGGER trg_loan_after_update
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    -- Going from active -> returned: restore one copy.
    IF OLD.return_status IN ('Borrowed','Overdue')
       AND NEW.return_status = 'Returned' THEN
        UPDATE books
           SET available_copies = available_copies + 1
         WHERE book_id = NEW.book_id;
    END IF;

    -- Going from active -> lost: reduce total copies (not restored).
    IF OLD.return_status IN ('Borrowed','Overdue')
       AND NEW.return_status = 'Lost' THEN
        UPDATE books
           SET total_copies = total_copies - 1
         WHERE book_id = NEW.book_id;
    END IF;

    -- Going from returned/lost back to borrowed: take one copy again.
    IF OLD.return_status IN ('Returned','Lost')
       AND NEW.return_status = 'Borrowed' THEN
        UPDATE books
           SET available_copies = available_copies - 1
         WHERE book_id = NEW.book_id;
    END IF;
END$$

-- ------------------------------------------------------------
-- trg_member_before_update : automatically expire memberships whose
--                            expiry date has passed.
-- ------------------------------------------------------------
CREATE TRIGGER trg_member_before_update
BEFORE UPDATE ON members
FOR EACH ROW
BEGIN
    IF NEW.membership_expiry < CURDATE()
       AND NEW.membership_status = 'Active' THEN
        SET NEW.membership_status = 'Expired';
    END IF;
END$$

-- ------------------------------------------------------------
-- trg_reservation_before_insert : default the expiry to 14 days ahead
--                                 when not provided.
-- ------------------------------------------------------------
CREATE TRIGGER trg_reservation_before_insert
BEFORE INSERT ON reservations
FOR EACH ROW
BEGIN
    IF NEW.expiry_date IS NULL THEN
        SET NEW.expiry_date = DATE_ADD(CURDATE(), INTERVAL 14 DAY);
    END IF;
END$$

DELIMITER ;
