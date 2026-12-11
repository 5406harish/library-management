# Library Management System (SQL)

A complete, production-style **relational database project** for a public library, built for **MySQL 8.0+**.
It ships with a normalized schema, realistic seed data, 40+ practice queries, reusable views,
stored procedures, functions, triggers, and a hand-drawn ER diagram.

It is designed to be a portfolio-ready repository that demonstrates real SQL fluency
on GitHub - schema design, advanced queries, and database programming.

---

## Table of Contents

- [Highlights](#highlights)
- [ER Diagram](#er-diagram)
- [Project Structure](#project-structure)
- [Schema Overview](#schema-overview)
- [Quick Start](#quick-start)
- [Sample Queries](#sample-queries)
- [Views](#views)
- [Stored Procedures](#stored-procedures)
- [Functions](#functions)
- [Triggers](#triggers)
- [Data Integrity Notes](#data-integrity-notes)
- [Ideas to Extend](#ideas-to-extend)
- [License](#license)

---

## Highlights

- **11 normalized tables** with primary keys, foreign keys, `CHECK` constraints, `ENUM` types and sensible defaults.
- **40+ practice queries** organized by skill: basic, joins, aggregations, subqueries, and **window functions**.
- **7 reusable views** that pre-flatten common joins for applications and analysts.
- **7 stored procedures** for the everyday library operations (issue, return, reserve, search, renew, report).
- **4 stored functions** for fines, availability status and member formatting.
- **4 triggers** that keep `available_copies`, membership status and reservation expiry consistent automatically.
- **ER diagram** in both PNG and SVG.
- Realistic seed data: 4 branches, 8 staff, 8 publishers, 12 categories, 14 authors, 20 books, 12 members, 28 loans, 5 reservations, 5 fines.

---

## ER Diagram

![Library Management System ER Diagram](assets/er_diagram.png)

The `books` table is the hub. Lookup tables (`branches`, `publishers`, `categories`, `authors`)
feed into it; transactional tables (`loans`, `reservations`, `fines`) hang off `books` and `members`.
`book_authors` resolves the many-to-many relationship between books and authors.

The high-resolution source is in [`assets/er_diagram.svg`](assets/er_diagram.svg).

---

## Project Structure

```
library-management-system/
├── README.md
├── LICENSE
├── .gitignore
├── assets/
│   ├── er_diagram.png
│   └── er_diagram.svg
├── schema/
│   ├── 01_create_database.sql      # creates the database + charset
│   ├── 02_tables.sql               # 11 tables with PKs, FKs, CHECK, ENUM
│   └── 03_indexes.sql              # B-tree + FULLTEXT performance indexes
├── data/
│   └── 01_seed_data.sql            # realistic sample rows for every table
├── queries/
│   ├── 01_basic_queries.sql        # SELECT, WHERE, LIKE, ORDER BY, LIMIT
│   ├── 02_joins.sql                # INNER / LEFT / RIGHT / multi-table joins
│   ├── 03_aggregations.sql         # GROUP BY, HAVING, COUNT/SUM/AVG
│   ├── 04_subqueries.sql           # scalar, correlated, IN, EXISTS, derived tables
│   └── 05_window_functions.sql     # ROW_NUMBER, RANK, LAG, NTILE, running totals
├── views/
│   └── 01_views.sql                # 7 views: catalog, current loans, summaries...
├── procedures/
│   ├── 01_stored_procedures.sql    # issue / return / reserve / search / report
│   ├── 02_functions.sql            # fine calc, availability status, name format
│   └── 03_triggers.sql             # keep available_copies + memberships in sync
└── docs/
    └── schema_description.md       # human-readable table-by-table reference
```

Files are numbered so they can be sourced in order.

---

## Schema Overview

| Table | Purpose | Key Relationships |
|-------|---------|-------------------|
| `branches` | Physical library locations. | parent of staff, books, members |
| `staff` | Employees at each branch. | belongs to a branch; issues loans |
| `publishers` | Book publishing companies. | parent of books |
| `categories` | Book genres / subjects. | parent of books |
| `authors` | Writers of books. | M:N with books via `book_authors` |
| `books` | The catalogue (the hub). | belongs to publisher, category, branch |
| `book_authors` | Junction table for the M:N books-authors link. | FK to books + authors |
| `members` | Registered library users. | belongs to a branch; has loans, fines |
| `loans` | Records of books lent to members. | FK to books, members, staff |
| `reservations` | Holds placed on unavailable books. | FK to books, members |
| `fines` | Penalties for late returns or lost books. | FK to loans, members |

All tables use `InnoDB` for transactional integrity and foreign-key enforcement.

---

## Quick Start

### Option A - MySQL CLI

```bash
git clone https://github.com/<your-username>/library-management-system.git
cd library-management-system

mysql -u root -p < schema/01_create_database.sql
mysql -u root -p library_management < schema/02_tables.sql
mysql -u root -p library_management < schema/03_indexes.sql
mysql -u root -p library_management < data/01_seed_data.sql
```

### Option B - One-liner

```bash
mysql -u root -p < <(cat schema/01_create_database.sql \
                        schema/02_tables.sql \
                        schema/03_indexes.sql \
                        data/01_seed_data.sql)
```

### Option C - MySQL Workbench / phpMyAdmin

Open each `.sql` file in order and run it. The files are independent and idempotent
(`DROP ... IF EXISTS` everywhere), so re-running them is safe.

### Verify it worked

```sql
USE library_management;

SELECT COUNT(*) AS books    FROM books;       -- 20
SELECT COUNT(*) AS members  FROM members;     -- 12
SELECT COUNT(*) AS loans    FROM loans;       -- 28
SELECT COUNT(*) AS fines    FROM fines;       -- 5

-- A flavour of what the views give you:
SELECT * FROM v_overdue_loans;
SELECT member_name, outstanding_fines
FROM v_member_summary
WHERE outstanding_fines > 0
ORDER BY outstanding_fines DESC;
```

---

## Sample Queries

A few highlights from [`queries/`](queries/). Each file is heavily commented and
numbered (Q1, Q2, ...) so you can follow along.

**Find books whose page count is above average** ([`04_subqueries.sql`](queries/04_subqueries.sql))
```sql
SELECT title, pages
FROM books
WHERE pages > (SELECT AVG(pages) FROM books)
ORDER BY pages DESC;
```

**Top borrowers per branch using a derived table** ([`04_subqueries.sql`](queries/04_subqueries.sql))
```sql
SELECT br.name AS branch,
       CONCAT(m.first_name, ' ', m.last_name) AS top_borrower,
       t.loans_count
FROM (
    SELECT m.branch_id, m.member_id,
           CONCAT(m.first_name, ' ', m.last_name) AS member_name,
           COUNT(l.loan_id) AS loans_count
    FROM members m
    JOIN loans l ON m.member_id = l.member_id
    GROUP BY m.branch_id, m.member_id, m.first_name, m.last_name
) t
JOIN members  m  ON t.member_id = m.member_id
JOIN branches br ON m.branch_id = br.branch_id
ORDER BY br.name;
```

**Running total of paid fines over time** ([`05_window_functions.sql`](queries/05_window_functions.sql))
```sql
SELECT fine_date, amount,
       SUM(amount) OVER (ORDER BY fine_date) AS running_total_fines
FROM fines
WHERE payment_status = 'Paid'
ORDER BY fine_date;
```

**Popularity quartiles with NTILE** ([`05_window_functions.sql`](queries/05_window_functions.sql))
```sql
SELECT title, COUNT(l.loan_id) AS loans,
       NTILE(4) OVER (ORDER BY COUNT(l.loan_id) DESC) AS popularity_quartile
FROM books b
LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title;
```

---

## Views

Defined in [`views/01_views.sql`](views/01_views.sql).

| View | What it gives you |
|------|-------------------|
| `v_book_catalog` | Each book + publisher + category + authors + branch, one row per book. |
| `v_current_loans` | Loans still out, with member and staff names and days overdue. |
| `v_overdue_loans` | The subset of current loans that are overdue, sorted by days overdue. |
| `v_member_summary` | Per-member loan counts, active loans and outstanding fines. |
| `v_book_popularity` | How many times each book has been loaned and when it was last loaned. |
| `v_branch_inventory` | Per-branch stock counts and an availability percentage. |
| `v_unpaid_fines` | Outstanding fines with member + book context, biggest first. |

---

## Stored Procedures

Defined in [`procedures/01_stored_procedures.sql`](procedures/01_stored_procedures.sql).

| Procedure | What it does |
|-----------|--------------|
| `sp_issue_book(book, member, staff, days)` | Issues a book: checks availability, member status and unpaid fines, inserts the loan and decrements `available_copies`. |
| `sp_return_book(loan, is_lost)` | Returns a book: marks the loan, restores the copy, charges a $1/day overdue fine or a $45 lost-book fee. |
| `sp_reserve_book(book, member)` | Creates a pending reservation that expires in 14 days. |
| `sp_search_books(keyword)` | Full-text search across book title and description, ranked by relevance. |
| `sp_member_loan_history(member)` | Full loan history for a member with days overdue. |
| `sp_branch_daily_report(branch)` | One-row snapshot of a branch's stock, active loans and outstanding fines. |
| `sp_renew_membership(member, months)` | Extends a member's membership and re-activates them. |

Example:
```sql
CALL sp_issue_book(13, 5, 2, 21);     -- issue Harry Potter to Sophia for 21 days
CALL sp_return_book(4, 0);            -- return loan 4 (it was overdue -> fine created)
CALL sp_search_books('robot');        -- full-text search
```

---

## Functions

Defined in [`procedures/02_functions.sql`](procedures/02_functions.sql).

| Function | Returns |
|----------|---------|
| `fn_calculate_fine(loan_id)` | The late-return fine for a loan ($1/day, capped at $30; $45 if lost). |
| `fn_book_availability_status(book_id)` | One of `Available`, `Partially available`, `Low stock`, `Out of stock`, `Unknown`. |
| `fn_member_full_name(member_id)` | `"First Last"` for a member. |
| `fn_is_overdue(loan_id)` | `1` if the loan is past due and not yet returned. |

Example:
```sql
SELECT loan_id, fn_calculate_fine(loan_id) AS estimated_fine
FROM loans
WHERE return_status = 'Overdue';
```

---

## Triggers

Defined in [`procedures/03_triggers.sql`](procedures/03_triggers.sql).

| Trigger | When | Effect |
|---------|------|--------|
| `trg_loan_after_insert` | After a loan is created | Decrements `books.available_copies` for active loans; reduces `total_copies` for lost books. |
| `trg_loan_after_update` | After a loan's status changes | Restores a copy on return, reduces `total_copies` on lost, re-decrements on re-borrow. |
| `trg_member_before_update` | Before a member is updated | Auto-expires the membership if the expiry date has passed. |
| `trg_reservation_before_insert` | Before a reservation is inserted | Defaults `expiry_date` to 14 days ahead when not provided. |

> **Note:** the seed data's `available_copies` values are pre-computed to match the active loans,
> so the database is consistent from the moment it is loaded - even before any triggers fire.

---

## Data Integrity Notes

- **Foreign keys** everywhere, with `ON DELETE RESTRICT` on parent lookups so you cannot
  delete a publisher that still has books.
- **`CHECK` constraints** ensure `available_copies <= total_copies`, fine amounts are
  non-negative, and membership expiry is after the join date.
- **`ENUM` columns** constrain `return_status`, `membership_status`, `payment_status`,
  reservation status and gender to known values.
- **Unique indexes** on `books.isbn`, `members.email`, `staff.email`, `publishers.name`,
  `categories.name` and `branches.email` prevent duplicates.
- **Full-text indexes** on `books(title, description)` and `authors(biography)` power
  natural-language search via `sp_search_books`.

---

## Ideas to Extend

- Add a `book_copies` table so each physical copy has its own barcode and condition.
- Add an `audit_log` table populated by triggers for every loan/fine change.
- Add a `branch_transfer` workflow for moving copies between branches.
- Build a thin REST API (Node/Express or Python/FastAPI) on top of the stored procedures.
- Add a read replica and demonstrate `EXPLAIN`-based query optimization.

---

## License

Released under the **MIT License** - see [`LICENSE`](LICENSE).
You are free to use, modify and distribute this project, including for your own
GitHub portfolio. Attribution is appreciated but not required.
