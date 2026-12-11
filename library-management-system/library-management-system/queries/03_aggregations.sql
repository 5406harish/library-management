-- ============================================================
-- Library Management System
-- File: 03_aggregations.sql
-- Description: GROUP BY, HAVING, COUNT, SUM, AVG, MIN, MAX to build
--              summary reports from the data.
-- ============================================================

USE library_management;

-- Q19. Total books, total copies and total available copies in the library.
SELECT COUNT(*)                   AS distinct_titles,
       SUM(total_copies)          AS total_copies,
       SUM(available_copies)      AS available_copies
FROM books;

-- Q20. Number of books and total copies per category.
SELECT c.name              AS category,
       COUNT(b.book_id)    AS titles,
       SUM(b.total_copies) AS copies
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.name
ORDER BY copies DESC;

-- Q21. Most loaned books of all time (top 5).
SELECT b.title,
       COUNT(l.loan_id) AS times_loaned
FROM books b
JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_loaned DESC
LIMIT 5;

-- Q22. Average, min and max pages per category.
SELECT c.name,
       ROUND(AVG(b.pages), 1) AS avg_pages,
       MIN(b.pages)           AS min_pages,
       MAX(b.pages)           AS max_pages,
       COUNT(b.book_id)       AS titles
FROM books b
JOIN categories c ON b.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY avg_pages DESC;

-- Q23. Members ranked by how many books they have borrowed.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       COUNT(l.loan_id) AS loans_count
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, member_name
ORDER BY loans_count DESC, member_name;

-- Q24. Total fines and amount paid / unpaid per member.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       COUNT(f.fine_id)                AS fines_count,
       SUM(f.amount)                   AS total_fined,
       SUM(CASE WHEN f.payment_status = 'Paid'    THEN f.amount ELSE 0 END) AS paid,
       SUM(CASE WHEN f.payment_status = 'Unpaid'  THEN f.amount ELSE 0 END) AS unpaid
FROM members m
LEFT JOIN fines f ON m.member_id = f.member_id
GROUP BY m.member_id, member_name
HAVING total_fined > 0
ORDER BY unpaid DESC;

-- Q25. Loans grouped by status.
SELECT return_status,
       COUNT(*) AS loan_count
FROM loans
GROUP BY return_status
ORDER BY loan_count DESC;

-- Q26. Books per branch with availability ratio.
SELECT br.name AS branch,
       COUNT(b.book_id) AS titles,
       SUM(b.total_copies)     AS total_copies,
       SUM(b.available_copies) AS available_copies,
       ROUND(SUM(b.available_copies) / NULLIF(SUM(b.total_copies),0) * 100, 1) AS availability_pct
FROM branches br
LEFT JOIN books b ON br.branch_id = b.branch_id
GROUP BY br.branch_id, br.name
ORDER BY availability_pct;

-- Q27. Categories with more than 2 titles (HAVING clause).
SELECT c.name AS category,
       COUNT(b.book_id) AS titles
FROM categories c
JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.name
HAVING titles > 2
ORDER BY titles DESC;
