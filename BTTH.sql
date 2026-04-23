CREATE DATABASE IF NOT EXISTS QuanLyBanHang;
USE QuanLyBanHang;

-- 1. Bảng Khách hàng (Customer)
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender TINYINT COMMENT '1: Nam, 0: Nữ',
    birth_date DATE NOT NULL
);

-- 2. Bảng Danh mục (Category)
CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

-- 3. Bảng Sản phẩm (Product)
CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(12, 2) NOT NULL CHECK (price >= 0),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE SET NULL
);

-- 4. Bảng Đơn hàng (Order)
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Processing',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE
);

-- 5. Bảng Chi tiết đơn hàng (Order_Detail)
CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- Nhập dữ liệu Khách hàng
INSERT INTO Customer (full_name, email, gender, birth_date) VALUES
('Nguyen Van A', 'a@gmail.com', 1, '1995-05-12'),
('Tran Thi B', 'b@gmail.com', 0, '2004-10-20'),
('Le Van C', 'c@gmail.com', 1, '1988-02-28'),
('Pham Thi D', 'd@gmail.com', 0, '2005-07-15'),
('Hoang Van E', 'e@gmail.com', 1, '1992-12-01');

-- Nhập dữ liệu Danh mục
INSERT INTO Category (category_name) VALUES
('Điện tử'), ('Gia dụng'), ('Thời trang'), ('Sách'), ('Thể thao');

-- Nhập dữ liệu Sản phẩm
INSERT INTO Product (product_name, price, category_id) VALUES
('Laptop Dell XPS', 25000000, 1),
('Điện thoại iPhone 15', 22000000, 1),
('Nồi chiên không dầu', 1500000, 2),
('Áo thun nam', 200000, 3),
('Sách SQL Cơ Bản', 150000, 4);

-- Nhập dữ liệu Đơn hàng
INSERT INTO Orders (customer_id, order_date) VALUES
(1, '2026-04-10 10:00:00'),
(2, '2026-04-12 14:30:00'),
(1, '2026-04-15 09:15:00'),
(4, '2026-04-20 16:45:00'),
(3, '2026-04-21 11:20:00');

-- Nhập dữ liệu Chi tiết đơn hàng
INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 25000000),
(1, 4, 2, 200000),
(2, 2, 1, 22000000),
(3, 3, 1, 1500000),
(4, 5, 3, 150000);

-- Cập nhật giá bán cho một sản phẩm (VD: Tăng giá Laptop Dell XPS)
UPDATE Product 
SET price = 26000000 
WHERE product_id = 1;

-- Cập nhật email cho một khách hàng
UPDATE Customer 
SET email = 'nguyenvana_new@gmail.com' 
WHERE customer_id = 1;

-- Xóa một bản ghi chi tiết đơn hàng (VD: Khách trả lại 1 sản phẩm trong đơn hàng số 1)
DELETE FROM Order_Detail 
WHERE order_id = 1 AND product_id = 4;

#TRUY VẤN DỮ LIỆU
-- 1. Lấy danh sách khách hàng gồm họ tên, email và hiển thị giới tính
SELECT 
    full_name AS 'Họ Tên', 
    email AS 'Email', 
    CASE 
        WHEN gender = 1 THEN 'Nam' 
        WHEN gender = 0 THEN 'Nữ' 
        ELSE 'Không xác định' 
    END AS 'Giới Tính'
FROM Customer;

-- 2. Lấy thông tin 3 khách hàng trẻ tuổi nhất
SELECT 
    full_name, 
    birth_date,
    (YEAR(NOW()) - YEAR(birth_date)) AS Age
FROM Customer
ORDER BY Age ASC
LIMIT 3;

-- 3. Hiển thị danh sách tất cả các đơn hàng kèm theo tên khách hàng tương ứng
SELECT 
    o.order_id, 
    c.full_name, 
    o.order_date, 
    o.status
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

-- 4. Đếm số lượng sản phẩm theo từng danh mục, chỉ hiển thị danh mục có >= 2 sản phẩm
SELECT 
    c.category_name, 
    COUNT(p.product_id) AS Total_Products
FROM Category c
LEFT JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

-- 5. (Scalar Subquery) Lấy danh sách sản phẩm có giá lớn hơn giá trị trung bình
SELECT product_name, price 
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

-- 6. (Column Subquery) Khách hàng chưa từng đặt đơn hàng nào
SELECT full_name, email 
FROM Customer
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);

-- 7. (Subquery với hàm tổng hợp) Danh mục có tổng doanh thu > 120% doanh thu trung bình mỗi danh mục
SELECT 
    c.category_name, 
    SUM(od.quantity * od.unit_price) AS Total_Revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.unit_price) > 1.2 * (
    -- Subquery tính doanh thu trung bình của tất cả các danh mục có phát sinh doanh thu
    SELECT AVG(CatRevenue)
    FROM (
        SELECT SUM(quantity * unit_price) AS CatRevenue
        FROM Order_Detail od2
        JOIN Product p2 ON od2.product_id = p2.product_id
        GROUP BY p2.category_id
    ) AS AvgRevenueTable
);

-- 8. (Correlated Subquery) Sản phẩm có giá đắt nhất trong từng danh mục
SELECT p1.product_name, p1.price, p1.category_id
FROM Product p1
WHERE p1.price = (
    SELECT MAX(p2.price) 
    FROM Product p2 
    WHERE p1.category_id = p2.category_id
);

-- 9. (Truy vấn lồng nhiều cấp) Khách hàng đã mua sản phẩm thuộc danh mục 'Điện tử'
SELECT full_name 
FROM Customer 
WHERE customer_id IN (
    SELECT customer_id FROM Orders WHERE order_id IN (
        SELECT order_id FROM Order_Detail WHERE product_id IN (
            SELECT product_id FROM Product WHERE category_id = (
                SELECT category_id FROM Category WHERE category_name = 'Điện tử'
            )
        )
    )
);


