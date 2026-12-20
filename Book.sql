-- 1. Users Table: Stores library member details
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20),
    membership_status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (membership_status IN ('ACTIVE', 'SUSPENDED', 'EXPIRED')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Books Table: Stores bibliographic catalog details
CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50)
);

-- 3. Authors & Book_Authors Tables: Handles many-to-many authorship
CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL
);

CREATE TABLE book_authors (
    book_id INT REFERENCES books(book_id) ON DELETE CASCADE,
    author_id INT REFERENCES authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

-- 4. Book Copies Table: Tracks individual physical inventory items
CREATE TABLE book_copies (
    copy_id SERIAL PRIMARY KEY,
    book_id INT NOT NULL REFERENCES books(book_id) ON DELETE RESTRICT,
    barcode VARCHAR(50) UNIQUE NOT NULL,
    status VARCHAR(20) DEFAULT 'AVAILABLE' CHECK (status IN ('AVAILABLE', 'ISSUED', 'MAINTENANCE', 'LOST'))
);


-- 5. Transactions Table: Logs issuing, returning, and fines
CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    copy_id INT NOT NULL REFERENCES book_copies(copy_id) ON DELETE RESTRICT,
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE,
    fine_amount DECIMAL(10, 2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'ISSUED' CHECK (status IN ('ISSUED', 'RETURNED', 'OVERDUE'))
);

-- Indexes to optimize frequent lookups
CREATE INDEX idx_transactions_user ON transactions(user_id);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_book_copies_book ON book_copies(book_id);


-- Step 1: Verify the copy is available and lock the row
SELECT status FROM book_copies 
WHERE copy_id = 101 AND status = 'AVAILABLE' 
FOR UPDATE;

-- Step 2: Insert the borrowing record (e.g., 14-day loan period)
INSERT INTO transactions (user_id, copy_id, issue_date, due_date, status) VALUES (42, 101, CURRENT_DATE, CURRENT_DATE + INTERVAL '14 days', 'ISSUED');


-- Step 3: Mark the physical copy as issued
UPDATE book_copies
SET status = 'ISSUED'
WHERE copy_id = 101;
