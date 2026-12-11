-- ============================================================
-- Library Management System
-- File: 05_window_functions.sql
-- Description: ROW_NUMBER, RANK, DENSE_RANK, LAG/LEAD, running totals
--              and per-group rankings using OVER() (MySQL 8.0+).
-- ============================================================

USE library_management;

-- Q37. Number every loan chronologically per member.
SELECT CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       b.title,
       l.loan_date,
       ROW_NUMBER() OVER (PARTITION BY l.member_id ORDER BY l.loan_date) AS loan_seq
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books   b ON l.book_id   = b.book_id
ORDER BY m.last_name, loan_seq;

-- Q38. Rank books by number of loans within each category.
SELECT c.name AS category,
       b.title,
       COUNT(l.loan_id) AS loans,
       RANK() OVER (PARTITION BY c.category_id ORDER BY COUNT(l.loan_id) DESC) AS rank_in_category
FROM books b
JOIN categories c ON b.category_id = c.category_id
LEFT JOIN loans   l ON b.book_id   = l.book_id
GROUP BY b.book_id, b.title, c.category_id, c.name
ORDER BY c.name, rank_in_category;

-- Q39. Running total of fines paid over time.
SELECT f.fine_date,
       f.amount,
       SUM(f.amount) OVER (ORDER BY f.fine_date) AS running_total_fines
FROM fines f
WHERE f.payment_status = 'Paid'
ORDER BY f.fine_date;

-- Q40. For each loan, show how many days it took to return vs the previous
--      loan of the same member (LAG).
SELECT l.loan_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       l.loan_date,
       l.return_date,
       DATEDIFF(l.return_date, l.loan_date) AS days_kept,
       LAG(DATEDIFF(l.return_date, l.loan_date))
           OVER (PARTITION BY l.member_id ORDER BY l.loan_date)   AS prev_days_kept
FROM loans l
JOIN members m ON l.member_id = m.member_id
WHERE l.return_date IS NOT NULL
ORDER BY m.last_name, l.loan_date;

-- Q41. The most recently loaned book per branch using QUALIFY-style filter
--      (emulated with a CTE + ROW_NUMBER).
WITH ranked_loans AS (
    SELECT b.branch_id,
           b.title,
           l.loan_date,
           ROW_NUMBER() OVER (PARTITION BY b.branch_id ORDER BY l.loan_date DESC) AS rn
    FROM loans l
    JOIN books b ON l.book_id = b.book_id
)
SELECT br.name AS branch, rl.title, rl.loan_date
FROM ranked_loans rl
JOIN branches br ON rl.branch_id = br.branch_id
WHERE rl.rn = 1
ORDER BY br.name;

-- Q42. Percentage of total loans contributed by each member (window + sum).
SELECT CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       COUNT(l.loan_id) AS loans,
       ROUND(COUNT(l.loan_id) * 100.0 / SUM(COUNT(l.loan_id)) OVER (), 2) AS pct_of_all_loans
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, member_name
ORDER BY loans DESC;

-- Q43. DENSE_RANK staff by salary within each branch.
SELECT br.name AS branch,
       CONCAT(s.first_name, ' ', s.last_name) AS staff_name,
       s.position,
       s.salary,
       DENSE_RANK() OVER (PARTITION BY s.branch_id ORDER BY s.salary DESC) AS salary_rank
FROM staff s
JOIN branches br ON s.branch_id = br.branch_id
ORDER BY br.name, salary_rank;

-- Q44. NTILE: bucket books into 4 quartiles by popularity (loan count).
SELECT b.title,
       COUNT(l.loan_id) AS loans,
       NTILE(4) OVER (ORDER BY COUNT(l.loan_id) DESC) AS popularity_quartile
FROM books b
LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY popularity_quartile, loans DESC;
