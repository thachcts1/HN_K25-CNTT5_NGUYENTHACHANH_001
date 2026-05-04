CREATE DATABASE Library;
USE Library;

CREATE TABLE Books (
    book_id VARCHAR(5) PRIMARY KEY NOT NULL,
    title VARCHAR(150) NOT NULL UNIQUE,
    author VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK(price > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'Available',
    published_year INT
);


CREATE TABLE Members (
    member_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL,
    membership_type VARCHAR(50) NOT NULL
);


CREATE TABLE Loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    book_id VARCHAR(5) NOT NULL,
    member_id VARCHAR(5) NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE,

    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id)
);


CREATE TABLE Fines (
    fine_id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    loan_id INT NOT NULL,
    fine_amount DECIMAL(10,2) NOT NULL,
    fine_reason VARCHAR(255) NOT NULL,

    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id)
);

INSERT INTO Books
(book_id, title, author, category, price, status, published_year)
VALUES
('B01', 'Đất rừng phương Nam', 'Đoàn Giỏi', 'Tiểu thuyết', 120000.00, 'Available', 2020),
('B02', 'Lập trình Python', 'Nguyễn Anh', 'Công nghệ', 250000.00, 'Borrowed', 2022),
('B03', 'Kỹ thuật lập trình C', 'Lê Nam', 'Công nghệ', 180000.00, 'Available', 2021),
('B04', 'Số đỏ', 'Vũ Trọng Phụng', 'Tiểu thuyết', 85000.00, 'Borrowed', 2019),
('B05', 'Tư duy logic', 'Phạm Minh', 'Kỹ năng', 150000.00, 'Available', 2023);

-- DỮ LIỆU BẢNG MEMBERS

INSERT INTO Members
(member_id, full_name, email, phone, membership_type)
VALUES
('M01', 'Trần Văn An', 'an.tv@gmail.com', '0912345678', 'Student'),
('M02', 'Nguyễn Thị Bình', 'binh.nt@gmail.com', '0987654321', 'Teacher'),
('M03', 'Nguyễn Minh Hiếu', 'hieu.nm@gmail.com', '0911223344', 'Student'),
('M04', 'Phạm Bảo Ngọc', 'ngoc.pb@gmail.com', '0922334455', 'Guest'),
('M05', 'Lê Hồng Anh', 'anh.lh@gmail.com', '0933445566', 'Student');

-- DỮ LIỆU BẢNG LOANS

INSERT INTO Loans
(loan_id, book_id, member_id, loan_date, return_date)
VALUES
(1, 'B02', 'M01', '2025-11-10', '2025-11-20'),
(2, 'B04', 'M03', '2025-11-12', NULL),
(3, 'B01', 'M02', '2025-11-15', '2025-11-25'),
(4, 'B02', 'M05', '2025-12-01', NULL),
(5, 'B03', 'M01', '2025-12-05', '2025-12-15'),
(6, 'B05', 'M03', '2025-12-10', NULL);

-- DỮ LIỆU BẢNG FINES

INSERT INTO Fines
(fine_id, loan_id, fine_amount, fine_reason)
VALUES
(1, 1, 15000.00, 'Quá hạn 5 ngày'),
(2, 3, 5000.00, 'Làm rách trang sách'),
(3, 5, 20000.00, 'Quá hạn 7 ngày');

-- 1. Cập nhật membership_type của M01 thành Teacher

UPDATE Members
SET membership_type = 'Teacher'
WHERE member_id = 'M01';

-- 2. Tăng giá sách thêm 5% cho thể loại Công nghệ

UPDATE Books
SET price = price * 1.05
WHERE category = 'Công nghệ';

-- 3. Xóa các khoản phạt dưới 10,000

DELETE FROM Fines
WHERE fine_amount < 10000;

-- 4. Cập nhật status = 'Lost' cho sách xuất bản trước 2020

UPDATE Books
SET status = 'Lost'
WHERE published_year < 2020;

-- 5. Cập nhật return_date hiện tại cho các đơn của M01 chưa trả

UPDATE Loans
SET return_date = CURDATE()
WHERE member_id = 'M01'
AND return_date IS NULL;

-- TRUY VẤN
-- 1. Liệt kê sách có giá từ 100,000 đến 500,000

SELECT *
FROM Books
WHERE price BETWEEN 100000 AND 500000;

-- 2. Lấy full_name, email của độc giả họ Nguyễn

SELECT full_name, email
FROM Members
WHERE full_name LIKE 'Nguyễn%';

-- 3. Hiển thị title, author sắp xếp giá giảm dần

SELECT title, author, price
FROM Books
ORDER BY price DESC;

-- 4. Lấy ra 3 cuốn sách mới nhất

SELECT *
FROM Books
ORDER BY published_year DESC
LIMIT 3;

-- 5. Thông tin mượn sách trong tháng 11/2025

SELECT *
FROM Loans
WHERE loan_date BETWEEN '2025-11-01' AND '2025-11-30';

-- 6. Sách bắt đầu bằng L hoặc kết thúc bằng n

SELECT *
FROM Books
WHERE title LIKE 'L%'
OR title LIKE '%n';

-- 7. Đơn mượn từ 2025-11-01 đến 2025-12-15

SELECT *
FROM Loans
WHERE loan_date BETWEEN '2025-11-01' AND '2025-12-15';

-- 8. Danh sách độc giả sắp xếp A-Z

SELECT member_id, full_name, phone
FROM Members
ORDER BY full_name ASC;

-- TRUY VẤN NÂNG CAO

-- 1. loan_id, full_name, title, loan_date của Student

SELECT
    l.loan_id,
    m.full_name,
    b.title,
    l.loan_date
FROM Loans l
JOIN Members m
    ON l.member_id = m.member_id
JOIN Books b
    ON l.book_id = b.book_id
WHERE m.membership_type = 'Student';

-- 2. Thống kê số lượng sách theo thể loại

SELECT
    category,
    COUNT(*) AS total_books
FROM Books
GROUP BY category;

-- 3. Danh sách độc giả và tổng số lần mượn

SELECT
    m.member_id,
    m.full_name,
    COUNT(l.loan_id) AS total_loans
FROM Members m
LEFT JOIN Loans l
    ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name;

-- 4. Tìm sách chưa từng được mượn

SELECT
    b.book_id,
    b.title
FROM Books b
LEFT JOIN Loans l
    ON b.book_id = l.book_id
WHERE l.loan_id IS NULL;

-- 5. Tổng tiền phạt mỗi độc giả

SELECT
    m.full_name,
    IFNULL(SUM(f.fine_amount), 0) AS total_fine
FROM Members m
LEFT JOIN Loans l
    ON m.member_id = l.member_id
LEFT JOIN Fines f
    ON l.loan_id = f.loan_id
GROUP BY m.full_name;

-- 6. Độc giả mượn trên 2 cuốn sách khác nhau

SELECT
    m.full_name,
    COUNT(DISTINCT l.book_id) AS total_books
FROM Members m
JOIN Loans l
    ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
HAVING COUNT(DISTINCT l.book_id) > 2;

-- 7. Độc giả đã mượn sách có giá cao nhất

SELECT
    m.full_name,
    b.title,
    b.price
FROM Loans l
JOIN Members m
    ON l.member_id = m.member_id
JOIN Books b
    ON l.book_id = b.book_id
WHERE b.price = (
    SELECT MAX(price)
    FROM Books
);

-- 8. Sách Tiểu thuyết đã được mượn ít nhất 1 lần

SELECT DISTINCT
    b.book_id,
    b.title,
    b.author
FROM Books b
JOIN Loans l
    ON b.book_id = l.book_id
WHERE b.category = 'Tiểu thuyết';