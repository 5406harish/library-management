# Schema Description

A plain-English, table-by-table reference for the `library_management` database.
For the exact column types and constraints, see [`schema/02_tables.sql`](../schema/02_tables.sql).
For a visual overview, see [`assets/er_diagram.png`](../assets/er_diagram.png).

## branches

Physical library locations. Each book, staff member and member belongs to a branch.

| Column | Type | Notes |
|--------|------|-------|
| branch_id | INT, AUTO_INCREMENT | Primary key |
| name | VARCHAR(120) | Branch name |
| address | VARCHAR(255) | Street address |
| phone | VARCHAR(20) | Contact phone |
| email | VARCHAR(120) | Unique contact email |
| city | VARCHAR(80) | City |
| established_on | DATE | When the branch opened |

## staff

Employees who work at a branch and issue loans.

| Column | Type | Notes |
|--------|------|-------|
| staff_id | INT, AUTO_INCREMENT | Primary key |
| first_name, last_name | VARCHAR(60) | |
| email | VARCHAR(120) | Unique |
| phone | VARCHAR(20) | |
| position | VARCHAR(60) | e.g. Head Librarian |
| branch_id | INT | FK -> branches |
| hire_date | DATE | |
| salary | DECIMAL(10,2) | |
| is_active | TINYINT(1) | 1 = currently employed |

## publishers

Book publishing companies.

| Column | Type | Notes |
|--------|------|-------|
| publisher_id | INT, AUTO_INCREMENT | Primary key |
| name | VARCHAR(150) | Unique |
| address, phone, email, website | various | Contact details |
| founded_year | YEAR | |

## categories

Book genres / subjects. A book belongs to exactly one category.

| Column | Type | Notes |
|--------|------|-------|
| category_id | INT, AUTO_INCREMENT | Primary key |
| name | VARCHAR(80) | Unique |
| description | VARCHAR(255) | |

## authors

Writers. An author can have many books; a book can have many authors
(resolved in `book_authors`).

| Column | Type | Notes |
|--------|------|-------|
| author_id | INT, AUTO_INCREMENT | Primary key |
| first_name, last_name | VARCHAR(60) | |
| birth_date, death_date | DATE | death_date is NULL for living authors |
| nationality | VARCHAR(60) | |
| biography | TEXT | Full-text indexed for search |

## books (the hub)

The catalogue. Each row is a title held at a branch, with a count of total and
available copies.

| Column | Type | Notes |
|--------|------|-------|
| book_id | INT, AUTO_INCREMENT | Primary key |
| title | VARCHAR(255) | Full-text indexed |
| isbn | VARCHAR(20) | Unique |
| publisher_id | INT | FK -> publishers |
| category_id | INT | FK -> categories |
| publication_year | YEAR | |
| language | VARCHAR(40) | Default 'English' |
| pages | INT | |
| description | TEXT | Full-text indexed |
| total_copies | INT | CHECK >= 0 |
| available_copies | INT | CHECK <= total_copies |
| shelf_location | VARCHAR(30) | e.g. F-ASIM-001 |
| branch_id | INT | FK -> branches |
| added_on | TIMESTAMP | Default CURRENT_TIMESTAMP |

## book_authors

Junction table for the many-to-many relationship between books and authors.
Composite primary key (book_id, author_id).

| Column | Type | Notes |
|--------|------|-------|
| book_id | INT | PK + FK -> books |
| author_id | INT | PK + FK -> authors |
| role | VARCHAR(40) | e.g. Author, Editor, Translator |

## members

Registered library users.

| Column | Type | Notes |
|--------|------|-------|
| member_id | INT, AUTO_INCREMENT | Primary key |
| first_name, last_name | VARCHAR(60) | |
| email | VARCHAR(120) | Unique |
| phone, address | various | |
| date_of_birth | DATE | |
| gender | ENUM('Male','Female','Other') | |
| membership_date | DATE | When they joined |
| membership_expiry | DATE | CHECK > membership_date |
| membership_status | ENUM('Active','Suspended','Expired') | |
| branch_id | INT | FK -> branches |

## loans

Records of books lent to members. Each loan is issued by a staff member.

| Column | Type | Notes |
|--------|------|-------|
| loan_id | INT, AUTO_INCREMENT | Primary key |
| book_id | INT | FK -> books |
| member_id | INT | FK -> members |
| issued_by | INT | FK -> staff |
| loan_date | DATE | |
| due_date | DATE | CHECK > loan_date |
| return_date | DATE | NULL until returned |
| return_status | ENUM('Borrowed','Returned','Overdue','Lost') | |

## reservations

Holds placed on books that are currently unavailable.

| Column | Type | Notes |
|--------|------|-------|
| reservation_id | INT, AUTO_INCREMENT | Primary key |
| book_id | INT | FK -> books |
| member_id | INT | FK -> members |
| reservation_date | TIMESTAMP | Default CURRENT_TIMESTAMP |
| expiry_date | DATE | Auto-defaults to +14 days via trigger |
| status | ENUM('Pending','Fulfilled','Cancelled','Expired') | |

## fines

Penalties for late returns or lost books.

| Column | Type | Notes |
|--------|------|-------|
| fine_id | INT, AUTO_INCREMENT | Primary key |
| loan_id | INT | FK -> loans |
| member_id | INT | FK -> members |
| amount | DECIMAL(10,2) | CHECK >= 0 |
| reason | VARCHAR(120) | e.g. "Late return (9 days)" |
| fine_date | DATE | Default CURDATE() |
| paid_date | DATE | NULL until paid |
| payment_status | ENUM('Unpaid','Paid','Waived') | |
