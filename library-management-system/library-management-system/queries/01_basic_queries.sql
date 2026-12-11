-- ============================================================
-- Library Management System
-- File: 01_basic_queries.sql
-- Description: Foundational SELECT statements: filtering, sorting,
--              limiting, pattern matching and date filtering.
-- ============================================================

USE library_management;

-- Q1. List every book with its core attributes.
SELECT book_id, title, isbn, publication_year, language, pages
FROM books
ORDER BY title;

-- Q2. Books published after the year 2000, newest first.
SELECT title, publication_year, language
FROM books
WHERE publication_year > 2000
ORDER BY publication_year DESC;

-- Q3. Books whose title starts with "Harry".
SELECT title, publication_year
FROM books
WHERE title LIKE 'Harry%'
ORDER BY title;

-- Q4. Books in Science Fiction OR Mystery categories.
SELECT b.title, c.name AS category
FROM books b
JOIN categories c ON b.category_id = c.category_id
WHERE c.name IN ('Science Fiction', 'Mystery')
ORDER BY c.name, b.title;

-- Q5. Members whose membership has expired.
SELECT first_name, last_name, email, membership_expiry
FROM members
WHERE membership_status = 'Expired'
ORDER BY membership_expiry DESC;

-- Q6. Active members ordered by join date (most recent first), top 5.
SELECT first_name, last_name, membership_date
FROM members
WHERE membership_status = 'Active'
ORDER BY membership_date DESC
LIMIT 5;

-- Q7. Books with fewer than 3 available copies (low stock alert).
SELECT title, available_copies, total_copies, shelf_location
FROM books
WHERE available_copies < 3
ORDER BY available_copies ASC;

-- Q8. Loans that are currently overdue.
SELECT loan_id, book_id, member_id, loan_date, due_date
FROM loans
WHERE return_status = 'Overdue'
ORDER BY due_date;

-- Q9. Unpaid fines, biggest amount first.
SELECT fine_id, loan_id, member_id, amount, reason, fine_date
FROM fines
WHERE payment_status = 'Unpaid'
ORDER BY amount DESC;

-- Q10. Members born in the 1990s.
SELECT first_name, last_name, date_of_birth
FROM members
WHERE date_of_birth BETWEEN '1990-01-01' AND '1999-12-31'
ORDER BY date_of_birth;
