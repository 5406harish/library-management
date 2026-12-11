-- ============================================================
-- Library Management System
-- File: 01_seed_data.sql
-- Description: Realistic sample data for every table.
--              available_copies values are kept consistent with
--              the active (Borrowed / Overdue / Lost) loans.
-- Engine: MySQL 8.0+
-- ============================================================

USE library_management;

-- ------------------------------------------------------------
-- branches
-- ------------------------------------------------------------
INSERT INTO branches (branch_id, name, address, phone, email, city, established_on) VALUES
(1, 'Central Library',        '12 Knowledge Avenue',  '+1-202-555-0101', 'central@citylib.org',  'New York',    '1952-04-01'),
(2, 'Riverside Branch',       '88 River Road',        '+1-202-555-0102', 'riverside@citylib.org','Boston',      '1978-09-15'),
(3, 'Hilltop Community Lib',  '5 Hilltop Plaza',      '+1-202-555-0103', 'hilltop@citylib.org',  'Chicago',     '1991-02-20'),
(4, 'Sunset Reading Room',    '210 Sunset Boulevard', '+1-202-555-0104', 'sunset@citylib.org',   'San Francisco','2005-11-05');

-- ------------------------------------------------------------
-- staff
-- ------------------------------------------------------------
INSERT INTO staff (staff_id, first_name, last_name, email, phone, position, branch_id, hire_date, salary, is_active) VALUES
(1, 'Margaret', 'Thompson', 'm.thompson@citylib.org', '+1-202-555-0201', 'Head Librarian',      1, '2010-03-12', 72000.00, 1),
(2, 'James',    'Rodriguez', 'j.rodriguez@citylib.org','+1-202-555-0202', 'Librarian',           1, '2015-07-01', 54000.00, 1),
(3, 'Patricia', 'Nguyen',    'p.nguyen@citylib.org',   '+1-202-555-0203', 'Assistant Librarian', 1, '2019-01-20', 41000.00, 1),
(4, 'Robert',   'O''Connor',  'r.oconnor@citylib.org',  '+1-202-555-0204', 'Head Librarian',      2, '2012-05-08', 68000.00, 1),
(5, 'Linda',    'Patel',     'l.patel@citylib.org',    '+1-202-555-0205', 'Librarian',           2, '2017-09-14', 52000.00, 1),
(6, 'Michael',  'Chen',      'm.chen@citylib.org',     '+1-202-555-0206', 'Librarian',           3, '2018-02-28', 51000.00, 1),
(7, 'Susan',    'Williams',  's.williams@citylib.org', '+1-202-555-0207', 'Library Assistant',   3, '2021-06-10', 38000.00, 1),
(8, 'David',    'Kim',       'd.kim@citylib.org',      '+1-202-555-0208', 'Head Librarian',      4, '2014-10-03', 65000.00, 0);

-- ------------------------------------------------------------
-- publishers
-- ------------------------------------------------------------
INSERT INTO publishers (publisher_id, name, address, phone, email, website, founded_year) VALUES
(1, 'Penguin Random House', '1745 Broadway, New York',  '+1-212-555-0301', 'contact@penguin.com',     'penguinrandomhouse.com', 1927),
(2, 'HarperCollins',        '195 Broadway, New York',   '+1-212-555-0302', 'info@harpercollins.com', 'harpercollins.com',      1817),
(3, 'Oxford University Press','Great Clarendon Street, Oxford','+44-1865-555-0303','queries@oup.com','global.oup.com',         1586),
(4, 'Cambridge University Press','University Printing House, Cambridge','+44-1223-555-0304','info@cambridge.org','cambridge.org',1534),
(5, 'Macmillan Publishers', '120 Broadway, New York',   '+1-212-555-0305', 'info@macmillan.com',     'macmillan.com',          1843),
(6, 'Bloomsbury Publishing','1385 Broadway, New York',  '+1-212-555-0306', 'us@bloomsbury.com',      'bloomsbury.com',         1986),
(7, 'Hachette Book Group',  '1290 Avenue of the Americas, New York','+1-212-555-0307','contact@hbgusa.com','hachettebookgroup.com',1837),
(8, 'Simon & Schuster',     '1230 Avenue of the Americas, New York','+1-212-555-0308','info@simonandschuster.com','simonandschuster.com',1924);

-- ------------------------------------------------------------
-- categories
-- ------------------------------------------------------------
INSERT INTO categories (category_id, name, description) VALUES
(1, 'Fiction',          'Imaginative literary works and novels'),
(2, 'Science Fiction',  'Fiction dealing with futuristic concepts and technology'),
(3, 'Mystery',          'Detective and crime fiction'),
(4, 'Romance',          'Love and relationship stories'),
(5, 'Biography',        'Accounts of people''s lives'),
(6, 'History',          'Historical events and analysis'),
(7, 'Science',          'Natural and applied sciences'),
(8, 'Technology',       'Computing, engineering and applied technology'),
(9, 'Philosophy',       'Study of fundamental questions about knowledge and existence'),
(10,'Children',         'Books for young readers'),
(11,'Poetry',           'Verse and poetic works'),
(12,'Self-Help',        'Personal development and improvement');

-- ------------------------------------------------------------
-- authors
-- ------------------------------------------------------------
INSERT INTO authors (author_id, first_name, last_name, birth_date, death_date, nationality, biography) VALUES
(1, 'Isaac',       'Asimov',      '1920-01-02', '1992-04-06', 'American',  'Prolific author of science fiction and popular science works.'),
(2, 'George',      'Orwell',      '1903-06-25', '1950-01-21', 'British',   'Novelist, essayist and critic known for dystopian fiction.'),
(3, 'Jane',        'Austen',      '1775-12-16', '1817-07-18', 'British',   'Novelist known for witty social commentary and romance.'),
(4, 'Agatha',      'Christie',    '1890-09-15', '1976-01-12', 'British',   'Best-selling novelist of all time, famous for detective fiction.'),
(5, 'Stephen',     'Hawking',     '1942-01-08', '2018-03-14', 'British',   'Theoretical physicist and cosmologist of international renown.'),
(6, 'Yuval',       'Harari',      '1976-02-24', NULL,         'Israeli',   'Historian and author of popular macro-history books.'),
(7, 'Walter',      'Isaacson',    '1952-05-20', NULL,         'American',  'Biographer of major innovators and former CEO of the Aspen Institute.'),
(8, 'Toni',        'Morrison',    '1931-02-18', '2019-08-05', 'American',  'Nobel Prize-winning novelist.'),
(9, 'Gabriel',     'Garcia Marquez','1927-03-06','2014-04-17','Colombian', 'Nobel laureate and master of magical realism.'),
(10,'J.K.',        'Rowling',     '1965-07-31', NULL,         'British',   'Author of the Harry Potter series.'),
(11,'Neil',        'Gaiman',      '1960-11-10', NULL,         'British',   'Author of fantasy and graphic novels.'),
(12,'Malcolm',     'Gladwell',    '1963-09-03', NULL,         'Canadian',  'Journalist and author of popular social science books.'),
(13,'Robert',      'Frost',       '1874-03-26', '1963-01-29', 'American',  'Poet known for realistic depictions of rural life.'),
(14,'Andrew',      'Ng',          '1976-04-18', NULL,         'American',  'Computer scientist and pioneer of online AI education.');

-- ------------------------------------------------------------
-- books
-- NOTE: available_copies = total_copies - (count of active loans
--       where return_status IN ('Borrowed','Overdue','Lost'))
-- ------------------------------------------------------------
INSERT INTO books (book_id, title, isbn, publisher_id, category_id, publication_year, language, pages, description, total_copies, available_copies, shelf_location, branch_id) VALUES
(1,  'Foundation',                  '978-0553293357', 1, 2, 1951, 'English', 255, 'First book of the Foundation series, charting the fall of a galactic empire.',                 6, 6, 'F-ASIM-001', 1),
(2,  'I, Robot',                    '978-0553294385', 1, 2, 1950, 'English', 224, 'A collection of nine stories exploring the Three Laws of Robotics.',                          5, 4, 'F-ASIM-002', 1),
(3,  '1984',                        '978-0451524935', 2, 2, 1949, 'English', 328, 'A dystopian social science novel about totalitarian surveillance.',                            8, 8, 'F-ORW-001',  1),
(4,  'Animal Farm',                 '978-0451526342', 2, 6, 1945, 'English', 152, 'A political allegory using farm animals to critique Stalinism.',                              4, 4, 'F-ORW-002',  2),
(5,  'Pride and Prejudice',         '978-0141439518', 1, 4, 1813, 'English', 432, 'A romantic novel of manners following Elizabeth Bennet.',                                     5, 4, 'F-AUS-001',  2),
(6,  'And Then There Were None',    '978-0062073486', 5, 3, 1939, 'English', 272, 'Ten strangers are hunted on an isolated island in this mystery masterpiece.',                 7, 6, 'F-CHR-001',  1),
(7,  'Murder on the Orient Express','978-0062693662', 5, 3, 1934, 'English', 288, 'Hercule Poirot investigates a murder aboard a luxury train.',                                 6, 5, 'F-CHR-002',  3),
(8,  'A Brief History of Time',     '978-0553380163', 3, 7, 1988, 'English', 256, 'A popular-science book on cosmology and the nature of the universe.',                         5, 4, 'S-HAW-001',  1),
(9,  'Sapiens: A Brief History of Humankind','978-0062316097',5,6,2011,'English',464,'A sweeping history of the human species from cognition to the modern age.',          9, 8, 'H-HAR-001',  4),
(10, 'Steve Jobs',                  '978-1451648539', 4, 5, 2011, 'English', 656, 'The definitive biography of Apple''s co-founder by Walter Isaacson.',                         4, 3, 'B-ISA-001',  2),
(11, 'Beloved',                     '978-1400033416', 6, 1, 1987, 'English', 324, 'A novel about an escaped slave haunted by her past, winner of the Pulitzer Prize.',          3, 3, 'F-MOR-001',  3),
(12, 'One Hundred Years of Solitude','978-0060883287',6,1,1967,'English', 417, 'A multi-generational saga of the Buendia family in fictional Macondo.',                       4, 3, 'F-GAR-001', 4),
(13, 'Harry Potter and the Sorcerer''s Stone','978-0590353427',2,10,1997,'English',320,'The first novel in the beloved Harry Potter series.',                                  12,11,'C-ROW-001', 1),
(14, 'Harry Potter and the Chamber of Secrets','978-0439064873',2,10,1998,'English',341,'Second book in the Harry Potter series.',                                              10,9,'C-ROW-002', 2),
(15, 'American Gods',               '978-0060558123', 2, 2, 2001, 'English', 588, 'A road novel blending mythology and Americana by Neil Gaiman.',                               4, 3, 'F-GAI-001',  3),
(16, 'The Tipping Point',           '978-0316346627', 7, 12,2000, 'English', 301, 'How little things can make a big difference in social epidemics.',                            5, 5, 'SH-GLA-001', 1),
(17, 'Outliers',                    '978-0316017930', 7, 12,2008, 'English', 309, 'The story of success and the hidden advantages behind extraordinary people.',                  6, 5, 'SH-GLA-002', 2),
(18, 'The Road Not Taken and Other Poems','978-0486275505',8,11,1916,'English',64,'A selection of Robert Frost''s most celebrated poems.',                                      3, 2, 'P-FRO-001', 1),
(19, 'Machine Learning Yearning',   '978-1734956800', 5, 8, 2019, 'English', 188, 'A practical guide to building machine learning systems, by Andrew Ng.',                       3, 2, 'T-NG-001',   4),
(20, 'Nineteen Eighty-Four: Annotated Edition','978-0141187761',1,2,1949,'English',400, 'An annotated edition of Orwell''s classic with scholarly commentary.',                    2, 2, 'F-ORW-003', 3);

-- ------------------------------------------------------------
-- book_authors
-- ------------------------------------------------------------
INSERT INTO book_authors (book_id, author_id, role) VALUES
(1,1,'Author'), (2,1,'Author'), (3,2,'Author'), (4,2,'Author'), (5,3,'Author'),
(6,4,'Author'), (7,4,'Author'), (8,5,'Author'), (9,6,'Author'), (10,7,'Author'),
(11,8,'Author'), (12,9,'Author'), (13,10,'Author'), (14,10,'Author'),
(15,11,'Author'), (16,12,'Author'), (17,12,'Author'), (18,13,'Author'),
(19,14,'Author'), (20,2,'Author');

-- ------------------------------------------------------------
-- members
-- ------------------------------------------------------------
INSERT INTO members (member_id, first_name, last_name, email, phone, address, date_of_birth, gender, membership_date, membership_expiry, membership_status, branch_id) VALUES
(1, 'Emily',   'Davis',    'emily.davis@example.com',   '+1-202-555-0401', '14 Oak Street, NY',         '1990-04-12', 'Female', '2021-01-10', '2026-01-10', 'Active',    1),
(2, 'Daniel',  'Martinez', 'd.martinez@example.com',    '+1-202-555-0402', '27 Pine Lane, Boston',      '1985-09-23', 'Male',   '2020-06-15', '2025-06-15', 'Active',    2),
(3, 'Olivia',  'Brown',    'olivia.brown@example.com',  '+1-202-555-0403', '8 Maple Road, Chicago',     '1995-02-08', 'Female', '2022-03-01', '2027-03-01', 'Active',    3),
(4, 'William', 'Johnson',  'w.johnson@example.com',     '+1-202-555-0404', '91 Cedar Ave, SF',          '1988-11-30', 'Male',   '2019-11-20', '2024-11-20', 'Expired',   4),
(5, 'Sophia',  'Lee',      'sophia.lee@example.com',    '+1-202-555-0405', '3 Birch Blvd, NY',          '1993-07-14', 'Female', '2021-08-05', '2026-08-05', 'Active',    1),
(6, 'James',   'Wilson',   'j.wilson@example.com',      '+1-202-555-0406', '56 Elm Court, Boston',      '1982-12-03', 'Male',   '2018-02-18', '2023-02-18', 'Expired',   2),
(7, 'Ava',     'Taylor',   'ava.taylor@example.com',    '+1-202-555-0407', '19 Spruce St, Chicago',     '1998-05-21', 'Female', '2023-01-12', '2028-01-12', 'Active',    3),
(8, 'Benjamin','Anderson', 'b.anderson@example.com',    '+1-202-555-0408', '62 Willow Way, SF',         '1991-03-17', 'Male',   '2020-09-25', '2025-09-25', 'Suspended', 4),
(9, 'Mia',     'Thomas',   'mia.thomas@example.com',    '+1-202-555-0409', '7 Aspen Dr, NY',            '1996-10-09', 'Female', '2022-07-30', '2027-07-30', 'Active',    1),
(10,'Ethan',   'Moore',    'ethan.moore@example.com',   '+1-202-555-0410', '33 Poplar Pl, Boston',      '1987-06-25', 'Male',   '2019-04-14', '2024-04-14', 'Expired',   2),
(11,'Isabella','Jackson',  'i.jackson@example.com',     '+1-202-555-0411', '48 Hemlock St, Chicago',    '1994-08-19', 'Female', '2021-12-03', '2026-12-03', 'Active',    3),
(12,'Michael', 'White',    'm.white@example.com',       '+1-202-555-0412', '12 Cypress Ln, SF',         '1983-01-27', 'Male',   '2017-10-08', '2022-10-08', 'Expired',   4);

-- ------------------------------------------------------------
-- loans
-- Active loans (Borrowed / Overdue / Lost) reduce available_copies.
-- ------------------------------------------------------------
INSERT INTO loans (loan_id, book_id, member_id, issued_by, loan_date, due_date, return_date, return_status) VALUES
(1,  1,  1,  2, '2024-09-01', '2024-09-22', '2024-09-20', 'Returned'),
(2,  3,  1,  2, '2024-09-25', '2024-10-16', '2024-10-25', 'Returned'),
(3,  6,  2,  5, '2024-08-12', '2024-09-02', '2024-09-01', 'Returned'),
(4,  9,  3,  6, '2024-10-05', '2024-10-26', NULL,         'Overdue'),
(5,  13, 5,  2, '2024-11-01', '2024-11-22', NULL,         'Borrowed'),
(6,  8,  7,  6, '2024-11-10', '2024-12-01', NULL,         'Borrowed'),
(7,  10, 8,  7, '2024-07-15', '2024-08-05', NULL,         'Overdue'),
(8,  15, 9,  2, '2024-11-20', '2024-12-11', NULL,         'Borrowed'),
(9,  17, 11, 6, '2024-10-18', '2024-11-08', '2024-11-05', 'Returned'),
(10, 2,  1,  3, '2024-11-28', '2024-12-19', NULL,         'Borrowed'),
(11, 4,  6,  5, '2023-12-10', '2023-12-31', '2024-01-15', 'Returned'),
(12, 7,  4,  7, '2024-06-01', '2024-06-22', NULL,         'Lost'),
(13, 11, 3,  6, '2024-09-30', '2024-10-21', '2024-10-19', 'Returned'),
(14, 14, 5,  2, '2024-11-05', '2024-11-26', NULL,         'Borrowed'),
(15, 16, 9,  3, '2024-10-12', '2024-11-02', '2024-10-30', 'Returned'),
(16, 5,  4,  7, '2024-11-15', '2024-12-06', NULL,         'Borrowed'),
(17, 11, 7,  6, '2024-10-25', '2024-11-15', '2024-11-12', 'Returned'),
(18, 16, 1,  2, '2024-09-10', '2024-10-01', '2024-09-28', 'Returned'),
(19, 17, 3,  6, '2024-11-22', '2024-12-13', NULL,         'Borrowed'),
(20, 19, 9,  3, '2024-11-18', '2024-12-09', NULL,         'Borrowed'),
(21, 1,  11, 6, '2024-08-20', '2024-09-10', '2024-09-08', 'Returned'),
(22, 12, 5,  2, '2024-11-12', '2024-12-03', NULL,         'Borrowed'),
(23, 3,  7,  6, '2024-10-28', '2024-11-18', '2024-11-16', 'Returned'),
(24, 9,  11, 6, '2024-07-10', '2024-07-31', '2024-07-28', 'Returned'),
(25, 6,  1,  2, '2024-11-30', '2024-12-21', NULL,         'Borrowed'),
(26, 18, 12, 7, '2024-11-08', '2024-11-29', NULL,         'Borrowed'),
(27, 20, 2,  5, '2024-10-22', '2024-11-12', '2024-11-10', 'Returned'),
(28, 18, 2,  5, '2024-10-05', '2024-10-26', '2024-10-24', 'Returned');

-- ------------------------------------------------------------
-- reservations
-- ------------------------------------------------------------
INSERT INTO reservations (reservation_id, book_id, member_id, reservation_date, expiry_date, status) VALUES
(1, 9,  2,  '2024-11-01 10:15:00', '2024-11-15', 'Pending'),
(2, 13, 6,  '2024-11-05 14:22:00', '2024-11-19', 'Expired'),
(3, 8,  11, '2024-11-20 09:05:00', '2024-12-04', 'Pending'),
(4, 10, 4,  '2024-10-01 16:40:00', '2024-10-15', 'Cancelled'),
(5, 15, 12, '2024-11-25 11:30:00', '2024-12-09', 'Pending');

-- ------------------------------------------------------------
-- fines
-- ------------------------------------------------------------
INSERT INTO fines (fine_id, loan_id, member_id, amount, reason, fine_date, paid_date, payment_status) VALUES
(1, 2,  1,  9.00,  'Late return (9 days)', '2024-10-26', '2024-11-02', 'Paid'),
(2, 4,  3,  15.00, 'Overdue (15 days)',    '2024-11-10', NULL,         'Unpaid'),
(3, 7,  8,  50.00, 'Book reported lost',   '2024-08-06', NULL,         'Unpaid'),
(4, 11, 6,  15.00, 'Late return (15 days)','2024-01-16', '2024-01-20', 'Paid'),
(5, 12, 4,  45.00, 'Lost book replacement','2024-06-23', NULL,         'Waived');
