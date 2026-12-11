-- ============================================================
-- Library Management System
-- File: 01_views.sql
-- Description: Reusable views that pre-join commonly-needed data so
--              applications and analysts can query a flat result.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

DROP VIEW IF EXISTS v_book_catalog;
DROP VIEW IF EXISTS v_current_loans;
DROP VIEW IF EXISTS v_overdue_loans;
DROP VIEW IF EXISTS v_member_summary;
DROP VIEW IF EXISTS v_book_popularity;
DROP VIEW IF EXISTS v_branch_inventory;
DROP VIEW IF EXISTS v_unpaid_fines;

-- ------------------------------------------------------------
-- v_book_catalog : book + publisher + category + authors + branch
-- ------------------------------------------------------------
CREATE VIEW v_book_catalog AS
SELECT b.book_id,
       b.title,
       b.isbn,
       b.publication_year,
       b.language,
       b.pages,
       b.shelf_location,
       b.total_copies,
       b.available_copies,
       p.name AS publisher,
       c.name AS category,
       br.name AS branch,
       br.city AS branch_city,
       GROUP_CONCAT(DISTINCT CONCAT(a.first_name, ' ', a.last_name)
                    ORDER BY a.last_name SEPARATOR ', ') AS authors
FROM books b
JOIN publishers p ON b.publisher_id = p.publisher_id
JOIN categories  c ON b.category_id  = c.category_id
JOIN branches    br ON b.branch_id   = br.branch_id
JOIN book_authors ba ON b.book_id    = ba.book_id
JOIN authors      a  ON ba.author_id = a.author_id
GROUP BY b.book_id, b.title, b.isbn, b.publication_year, b.language,
         b.pages, b.shelf_location, b.total_copies, b.available_copies,
         p.name, c.name, br.name, br.city;

-- ------------------------------------------------------------
-- v_current_loans : loans that are still out (Borrowed / Overdue / Lost)
-- ------------------------------------------------------------
CREATE VIEW v_current_loans AS
SELECT l.loan_id,
       b.title,
       b.isbn,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email AS member_email,
       CONCAT(s.first_name, ' ', s.last_name) AS issued_by,
       l.loan_date,
       l.due_date,
       l.return_status,
       DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books   b ON l.book_id    = b.book_id
JOIN members m ON l.member_id  = m.member_id
JOIN staff   s ON l.issued_by  = s.staff_id
WHERE l.return_status IN ('Borrowed', 'Overdue', 'Lost');

-- ------------------------------------------------------------
-- v_overdue_loans : only the overdue ones, with days overdue
-- ------------------------------------------------------------
CREATE VIEW v_overdue_loans AS
SELECT loan_id, title, member_name, member_email, loan_date, due_date,
       days_overdue
FROM v_current_loans
WHERE return_status = 'Overdue'
ORDER BY days_overdue DESC;

-- ------------------------------------------------------------
-- v_member_summary : each member's loan stats and outstanding fines
-- ------------------------------------------------------------
CREATE VIEW v_member_summary AS
SELECT m.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email,
       m.membership_status,
       m.membership_expiry,
       COUNT(l.loan_id) AS total_loans,
       SUM(CASE WHEN l.return_status IN ('Borrowed','Overdue','Lost')
                THEN 1 ELSE 0 END) AS active_loans,
       COALESCE(SUM(CASE WHEN f.payment_status = 'Unpaid'
                         THEN f.amount ELSE 0 END), 0) AS outstanding_fines
FROM members m
LEFT JOIN loans  l ON m.member_id = l.member_id
LEFT JOIN fines  f ON m.member_id = f.member_id
GROUP BY m.member_id, m.first_name, m.last_name, m.email,
         m.membership_status, m.membership_expiry;

-- ------------------------------------------------------------
-- v_book_popularity : how many times each book has been loaned
-- ------------------------------------------------------------
CREATE VIEW v_book_popularity AS
SELECT b.book_id,
       b.title,
       c.name AS category,
       b.total_copies,
       b.available_copies,
       COUNT(l.loan_id) AS times_loaned,
       MAX(l.loan_date) AS last_loaned_on
FROM books b
LEFT JOIN loans      l ON b.book_id    = l.book_id
LEFT JOIN categories c ON b.category_id = c.category_id
GROUP BY b.book_id, b.title, c.name, b.total_copies, b.available_copies;

-- ------------------------------------------------------------
-- v_branch_inventory : per-branch stock and availability
-- ------------------------------------------------------------
CREATE VIEW v_branch_inventory AS
SELECT br.branch_id,
       br.name AS branch,
       br.city,
       COUNT(b.book_id) AS distinct_titles,
       COALESCE(SUM(b.total_copies),     0) AS total_copies,
       COALESCE(SUM(b.available_copies), 0) AS available_copies,
       COALESCE(ROUND(SUM(b.available_copies) /
                      NULLIF(SUM(b.total_copies), 0) * 100, 1), 0) AS availability_pct
FROM branches br
LEFT JOIN books b ON br.branch_id = b.branch_id
GROUP BY br.branch_id, br.name, br.city;

-- ------------------------------------------------------------
-- v_unpaid_fines : fines still owed, with member + book context
-- ------------------------------------------------------------
CREATE VIEW v_unpaid_fines AS
SELECT f.fine_id,
       f.amount,
       f.reason,
       f.fine_date,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email AS member_email,
       b.title AS book_title,
       l.return_status
FROM fines f
JOIN loans   l ON f.loan_id   = l.loan_id
JOIN members m ON f.member_id = m.member_id
JOIN books   b ON l.book_id   = b.book_id
WHERE f.payment_status = 'Unpaid'
ORDER BY f.amount DESC;

-- ------------------------------------------------------------
-- Usage examples
-- ------------------------------------------------------------
-- SELECT * FROM v_book_catalog WHERE category = 'Science Fiction';
-- SELECT * FROM v_overdue_loans;
-- SELECT member_name, outstanding_fines FROM v_member_summary
--   WHERE outstanding_fines > 0 ORDER BY outstanding_fines DESC;
-- SELECT * FROM v_book_popularity ORDER BY times_loaned DESC LIMIT 5;
-- SELECT * FROM v_branch_inventory;
