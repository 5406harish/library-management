-- ============================================================
-- Library Management System
-- File: 02_tables.sql
-- Description: Creates all tables with primary keys, foreign keys,
--              constraints, and sensible defaults.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

-- ------------------------------------------------------------
-- Drop tables in reverse dependency order (safe re-runs)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS fines;
DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS book_authors;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS authors;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS publishers;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS branches;

-- ------------------------------------------------------------
-- branches : physical library locations
-- ------------------------------------------------------------
CREATE TABLE branches (
    branch_id      INT             NOT NULL AUTO_INCREMENT,
    name           VARCHAR(120)    NOT NULL,
    address        VARCHAR(255)    NOT NULL,
    phone          VARCHAR(20),
    email          VARCHAR(120),
    city           VARCHAR(80)     NOT NULL,
    established_on DATE,
    PRIMARY KEY (branch_id),
    UNIQUE KEY uq_branch_email (email)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- staff : employees working at branches
-- ------------------------------------------------------------
CREATE TABLE staff (
    staff_id     INT             NOT NULL AUTO_INCREMENT,
    first_name   VARCHAR(60)     NOT NULL,
    last_name    VARCHAR(60)     NOT NULL,
    email        VARCHAR(120)    NOT NULL,
    phone        VARCHAR(20),
    position     VARCHAR(60)     NOT NULL,
    branch_id    INT             NOT NULL,
    hire_date    DATE            NOT NULL,
    salary       DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    is_active    TINYINT(1)      NOT NULL DEFAULT 1,
    PRIMARY KEY (staff_id),
    UNIQUE KEY uq_staff_email (email),
    KEY idx_staff_branch (branch_id),
    CONSTRAINT fk_staff_branch
        FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- publishers : book publishing companies
-- ------------------------------------------------------------
CREATE TABLE publishers (
    publisher_id INT             NOT NULL AUTO_INCREMENT,
    name         VARCHAR(150)    NOT NULL,
    address      VARCHAR(255),
    phone        VARCHAR(20),
    email        VARCHAR(120),
    website      VARCHAR(180),
    founded_year YEAR,
    PRIMARY KEY (publisher_id),
    UNIQUE KEY uq_publisher_name (name)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- categories : book genres / subjects
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id INT             NOT NULL AUTO_INCREMENT,
    name        VARCHAR(80)     NOT NULL,
    description VARCHAR(255),
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_category_name (name)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- authors : writers of the books
-- ------------------------------------------------------------
CREATE TABLE authors (
    author_id    INT             NOT NULL AUTO_INCREMENT,
    first_name   VARCHAR(60)     NOT NULL,
    last_name    VARCHAR(60)     NOT NULL,
    birth_date   DATE,
    death_date   DATE,
    nationality  VARCHAR(60),
    biography    TEXT,
    PRIMARY KEY (author_id),
    KEY idx_author_name (last_name, first_name)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- books : the catalog
-- ------------------------------------------------------------
CREATE TABLE books (
    book_id           INT             NOT NULL AUTO_INCREMENT,
    title             VARCHAR(255)    NOT NULL,
    isbn              VARCHAR(20)     NOT NULL,
    publisher_id      INT             NOT NULL,
    category_id       INT             NOT NULL,
    publication_year  YEAR,
    language          VARCHAR(40)     NOT NULL DEFAULT 'English',
    pages             INT,
    description       TEXT,
    total_copies      INT             NOT NULL DEFAULT 1,
    available_copies  INT             NOT NULL DEFAULT 1,
    shelf_location    VARCHAR(30),
    branch_id         INT             NOT NULL,
    added_on          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (book_id),
    UNIQUE KEY uq_book_isbn (isbn),
    KEY idx_book_title (title),
    KEY idx_book_category (category_id),
    KEY idx_book_publisher (publisher_id),
    KEY idx_book_branch (branch_id),
    CONSTRAINT fk_book_publisher
        FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_book_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_book_branch
        FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_book_copies
        CHECK (total_copies >= 0 AND available_copies >= 0
               AND available_copies <= total_copies)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- book_authors : many-to-many between books and authors
-- ------------------------------------------------------------
CREATE TABLE book_authors (
    book_id    INT NOT NULL,
    author_id  INT NOT NULL,
    role       VARCHAR(40) NOT NULL DEFAULT 'Author',
    PRIMARY KEY (book_id, author_id),
    KEY idx_ba_author (author_id),
    CONSTRAINT fk_ba_book
        FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ba_author
        FOREIGN KEY (author_id) REFERENCES authors(author_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- members : registered library users
-- ------------------------------------------------------------
CREATE TABLE members (
    member_id           INT             NOT NULL AUTO_INCREMENT,
    first_name          VARCHAR(60)     NOT NULL,
    last_name           VARCHAR(60)     NOT NULL,
    email               VARCHAR(120)    NOT NULL,
    phone               VARCHAR(20),
    address             VARCHAR(255),
    date_of_birth       DATE,
    gender              ENUM('Male','Female','Other'),
    membership_date     DATE            NOT NULL,
    membership_expiry   DATE            NOT NULL,
    membership_status   ENUM('Active','Suspended','Expired') NOT NULL DEFAULT 'Active',
    branch_id           INT             NOT NULL,
    PRIMARY KEY (member_id),
    UNIQUE KEY uq_member_email (email),
    KEY idx_member_status (membership_status),
    KEY idx_member_branch (branch_id),
    CONSTRAINT fk_member_branch
        FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_member_dates
        CHECK (membership_expiry > membership_date)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- loans : records of books lent to members
-- ------------------------------------------------------------
CREATE TABLE loans (
    loan_id        INT             NOT NULL AUTO_INCREMENT,
    book_id        INT             NOT NULL,
    member_id      INT             NOT NULL,
    issued_by      INT             NOT NULL,
    loan_date      DATE            NOT NULL,
    due_date       DATE            NOT NULL,
    return_date    DATE,
    return_status  ENUM('Borrowed','Returned','Overdue','Lost') NOT NULL DEFAULT 'Borrowed',
    PRIMARY KEY (loan_id),
    KEY idx_loan_book (book_id),
    KEY idx_loan_member (member_id),
    KEY idx_loan_status (return_status),
    KEY idx_loan_due (due_date),
    CONSTRAINT fk_loan_book
        FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loan_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loan_staff
        FOREIGN KEY (issued_by) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_loan_dates
        CHECK (due_date > loan_date AND
               (return_date IS NULL OR return_date >= loan_date))
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- reservations : holds placed on books currently unavailable
-- ------------------------------------------------------------
CREATE TABLE reservations (
    reservation_id   INT             NOT NULL AUTO_INCREMENT,
    book_id          INT             NOT NULL,
    member_id        INT             NOT NULL,
    reservation_date TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expiry_date      DATE            NOT NULL,
    status           ENUM('Pending','Fulfilled','Cancelled','Expired') NOT NULL DEFAULT 'Pending',
    PRIMARY KEY (reservation_id),
    KEY idx_res_book (book_id),
    KEY idx_res_member (member_id),
    KEY idx_res_status (status),
    CONSTRAINT fk_res_book
        FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_res_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- fines : penalties for late returns or lost books
-- ------------------------------------------------------------
CREATE TABLE fines (
    fine_id        INT             NOT NULL AUTO_INCREMENT,
    loan_id        INT             NOT NULL,
    member_id      INT             NOT NULL,
    amount         DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    reason         VARCHAR(120)    NOT NULL DEFAULT 'Late return',
    fine_date      DATE            NOT NULL DEFAULT (CURDATE()),
    paid_date      DATE,
    payment_status ENUM('Unpaid','Paid','Waived') NOT NULL DEFAULT 'Unpaid',
    PRIMARY KEY (fine_id),
    KEY idx_fine_member (member_id),
    KEY idx_fine_status (payment_status),
    CONSTRAINT fk_fine_loan
        FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_fine_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_fine_amount
        CHECK (amount >= 0)
) ENGINE=InnoDB;
