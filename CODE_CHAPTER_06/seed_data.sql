
SET client_encoding = 'UTF8';

INSERT INTO users
    (id, email, pwd, salt, iterations_count, last_login)
VALUES
    (1, 'daniele@library.com',
     '39cfcfdf899d6884509a668e9fdd1c82bcfd6c0b206da12'
     || '34cac7b26f18950be3eff7170d0a281ed',
     '{52246926-1C78-4C21-8878-2F4A07BD4298}',
     100000, CURRENT_TIMESTAMP),
    (2, 'peter@library.com',
     'c1d14fb63b9c3384a7b14e67b23d3b12dd0e98bd11b055'
     || 'f0f18b85f039d734156660e4b66cb70163',
     '{A4C07D11-F614-49A5-BB17-B76D83EAE49A}',
     100000, CURRENT_TIMESTAMP);

INSERT INTO authors (id, full_name, dob) VALUES
    (2, 'Charlotte Brontë',        '1816-04-21'),
    (3, 'Mark Twain',              '1835-11-30'),
    (4, 'Daniel Defoe',            '1660-09-13'),
    (5, 'William Shakespeare',     '1564-04-23'),
    (6, 'Alexandre Dumas',         '1802-07-24'),
    (7, 'Robert Louis Stevenson',  '1850-11-13'),
    (8, 'Carlo Collodi',           '1826-11-24'),
    (9, 'Dante Alighieri',         '1321-09-14');

INSERT INTO books (id, author_id, title, pub_year) VALUES
    (4,  8, 'The Adventures of Pinocchio',         1883),
    (5,  3, 'The Adventures of Tom Sawyer',        1875),
    (6,  4, 'Robinson Crusoe',                     1719),
    (7,  5, 'Romeo and Juliet',                    1595),
    (8,  5, 'A Midsummer Night''s Dream',          1595),
    (9,  5, 'King Lear',                           1603),
    (10, 6, 'The Count of Monte Cristo',           1844),
    (11, 6, 'The Three Musketeers',                1844),
    (12, 7, 'Treasure Island',                     1882),
    (13, 7, 'The Strange Case of Dr. Jekyll '
         || 'and Mr. Hyde',                        1886),
    (14, 3, 'The Adventures of Huckleberry Finn',  1884),
    (15, 9, 'The Divine Comedy',                   1308);

INSERT INTO customers (id, first_name, last_name, dob, note) VALUES
    (1, 'Daniele',     'Teti',    '1979-11-04', NULL),
    (2, 'Peter',       'Parker',  '1969-10-01', NULL),
    (3, 'Sue',         'Storm',   '1980-08-04', NULL),
    (4, 'Scott',       'Summers', '1975-04-24', NULL),
    (5, 'Giuseppe',    'Verdi',   '1813-10-10', NULL),
    (6, 'Mario',       'Rossi',   '2000-05-10', NULL),
    (7, 'Jack',        'Black',   '1980-10-05', NULL),
    (8, 'Dero',        'Embarca', '1990-01-05', NULL),
    (9, 'Prof. Essio', 'Nal',     '1989-07-02', NULL);

INSERT INTO lendings
    (id, customer_id, book_id, lending_start, lending_end,
     lending_start_user_id, lending_end_user_id)
VALUES
    (1, 2,  8, '2020-02-12 00:00:00', NULL, 1, NULL),
    (2, 4, 11, '2020-03-12 00:00:00', NULL, 1, NULL),
    (3, 3, 10, '2020-01-10 00:00:00', NULL, 2, NULL);

SELECT setval(pg_get_serial_sequence('authors', 'id'),
    (SELECT max(id) FROM authors));
SELECT setval(pg_get_serial_sequence('books', 'id'),
    (SELECT max(id) FROM books));
SELECT setval(pg_get_serial_sequence('customers', 'id'),
    (SELECT max(id) FROM customers));
SELECT setval(pg_get_serial_sequence('users', 'id'),
    (SELECT max(id) FROM users));
SELECT setval(pg_get_serial_sequence('lendings', 'id'),
    (SELECT max(id) FROM lendings));
