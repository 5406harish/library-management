-- ============================================================
-- Library Management System
-- File: 02_joins.sql
-- Description: INNER, LEFT, RIGHT and multi-table joins to combine
--              books, authors, members, loans and branches.
-- ============================================================

USE library_management;

-- Q11. Each book with its publisher and category (INNER JOIN x2).
SELECT b.title,
       p.name  AS publisher,
       c.name  AS category,
       b.publication_year
FROM books b
JOIN publishers p ON b.publisher_id = p.publisher_id
JOIN categories c ON b.category_id  = c.category_id
ORDER BY b.title;

-- Q12. Each book and ALL its authors (many-to-many via book_authors).
SELECT b.title,
       CONCAT(a.first_name, ' ', a.last_name) AS author_name,
       ba.role
FROM books b
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors      a  ON ba.author_id = a.author_id
ORDER BY b.title, a.last_name;

-- Q13. LEFT JOIN: every book, even those with no loans yet.
SELECT b.title,
       COUNT(l.loan_id) AS total_loans
FROM books b
LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY total_loans DESC, b.title;

-- Q14. Loans with the book title, member name and issuing staff name.
SELECT l.loan_id,
       b.title,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       CONCAT(s.first_name, ' ', s.last_name) AS issued_by_name,
       l.loan_date,
       l.due_date,
       l.return_status
FROM loans l
JOIN books  b ON l.book_id    = b.book_id
JOIN members m ON l.member_id = m.member_id
JOIN staff   s ON l.issued_by = s.staff_id
ORDER BY l.loan_date DESC;

-- Q15. Branch info plus the count of books it holds.
SELECT br.branch_id, br.name, br.city, COUNT(b.book_id) AS books_in_branch
FROM branches br
LEFT JOIN books b ON br.branch_id = b.branch_id
GROUP BY br.branch_id, br.name, br.city
ORDER BY books_in_branch DESC;

-- Q16. Members and the branch they registered at.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.membership_status,
       br.name AS branch_name,
       br.city
FROM members m
JOIN branches br ON m.branch_id = br.branch_id
ORDER BY br.city, member_name;

-- Q17. Self-ish join: fines joined back to the loan, member and book.
SELECT f.fine_id,
       f.amount,
       f.payment_status,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       b.title,
       l.loan_date,
       l.return_status
FROM fines f
JOIN loans   l ON f.loan_id   = l.loan_id
JOIN members m ON f.member_id = m.member_id
JOIN books   b ON l.book_id   = b.book_id
ORDER BY f.amount DESC;

-- Q18. RIGHT JOIN demonstration: every author even if they have no book
--      in our catalogue (left side may be NULL).
SELECT b.title,
       CONCAT(a.first_name, ' ', a.last_name) AS author_name
FROM books b
RIGHT JOIN book_authors ba ON b.book_id   = ba.book_id
RIGHT JOIN authors      a  ON ba.author_id = a.author_id
ORDER BY a.last_name, b.title;
