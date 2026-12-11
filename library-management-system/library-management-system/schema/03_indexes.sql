-- ============================================================
-- Library Management System
-- File: 03_indexes.sql
-- Description: Performance indexes on columns frequently used in
--              WHERE, JOIN, ORDER BY and GROUP BY clauses.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

-- Composite index for common "member + status" loan lookups
CREATE INDEX idx_loan_member_status
    ON loans (member_id, return_status);

-- Index for "due soon" reports
CREATE INDEX idx_loan_due_status
    ON loans (return_status, due_date);

-- Index for finding overdue fines
CREATE INDEX idx_fine_status_date
    ON fines (payment_status, fine_date);

-- Index for searching members by expiry (renewal reminders)
CREATE INDEX idx_member_expiry_status
    ON members (membership_status, membership_expiry);

-- Full-text index for searching books by title / description
CREATE FULLTEXT INDEX ft_book_search
    ON books (title, description);

-- Full-text index for author biography search
CREATE FULLTEXT INDEX ft_author_bio
    ON authors (biography);
