-- ============================================================
-- Library Management System
-- File: 04_subqueries.sql
-- Description: Scalar, correlated, IN/NOT IN, EXISTS and derived-table
--              subqueries for more advanced lookups.
-- ============================================================

USE library_management;

-- Q28. Books whose page count is above the overall average.
SELECT title, pages
FROM books
WHERE pages > (SELECT AVG(pages) FROM books)
ORDER BY pages DESC;

-- Q29. The most loaned book (subquery to find max loan count).
SELECT b.title, COUNT(l.loan_id) AS times_loaned
FROM books b
JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) = (
    SELECT MAX(loan_count)
    FROM (
        SELECT COUNT(*) AS loan_count
        FROM loans
        GROUP BY book_id
    ) AS counts
);

-- Q30. Members who have never borrowed any book (NOT IN).
SELECT CONCAT(first_name, ' ', last_name) AS member_name, email
FROM members
WHERE member_id NOT IN (SELECT member_id FROM loans)
ORDER BY member_name;

-- Q31. Members who currently have an unpaid fine (IN subquery).
SELECT CONCAT(first_name, ' ', last_name) AS member_name,
       email, membership_status
FROM members
WHERE member_id IN (
    SELECT member_id FROM fines WHERE payment_status = 'Unpaid'
)
ORDER BY member_name;

-- Q32. Books in the same category as "1984" (correlated subquery-free).
SELECT title, publication_year
FROM books
WHERE category_id = (
    SELECT category_id FROM books WHERE title = '1984'
)
ORDER BY title;

-- Q33. Categories whose average page count exceeds the library average.
SELECT c.name AS category,
       ROUND(AVG(b.pages), 1) AS avg_pages
FROM books b
JOIN categories c ON b.category_id = c.category_id
GROUP BY c.category_id, c.name
HAVING AVG(b.pages) > (SELECT AVG(pages) FROM books)
ORDER BY avg_pages DESC;

-- Q34. Books that have at least one pending reservation (EXISTS).
SELECT b.title, b.available_copies
FROM books b
WHERE EXISTS (
    SELECT 1 FROM reservations r
    WHERE r.book_id = b.book_id AND r.status = 'Pending'
)
ORDER BY b.title;

-- Q35. Top borrower per branch using a derived table.
SELECT br.name AS branch,
       CONCAT(m.first_name, ' ', m.last_name) AS top_borrower,
       t.loans_count
FROM (
    SELECT m.branch_id,
           m.member_id,
           CONCAT(m.first_name, ' ', m.last_name) AS member_name,
           COUNT(l.loan_id) AS loans_count
    FROM members m
    JOIN loans l ON m.member_id = l.member_id
    GROUP BY m.branch_id, m.member_id, m.first_name, m.last_name
) t
JOIN members   m  ON t.member_id = m.member_id
JOIN branches  br ON m.branch_id = br.branch_id
ORDER BY br.name;

-- Q36. Members whose total fines exceed the average total fines per member.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       SUM(f.amount) AS total_fines
FROM members m
JOIN fines f ON m.member_id = f.member_id
GROUP BY m.member_id, member_name
HAVING SUM(f.amount) > (
    SELECT AVG(member_total) FROM (
        SELECT SUM(amount) AS member_total
        FROM fines
        GROUP BY member_id
    ) AS x
)
ORDER BY total_fines DESC;
