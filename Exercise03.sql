--Tạo bảng
CREATE TABLE Products
(
    product_id     BIGSERIAL PRIMARY KEY,
    category_id    INT NOT NULL,
    price          NUMERIC(10, 2),
    stock_quantity INT
);

INSERT INTO Products (category_id, price, stock_quantity)
VALUES (1, 150000.00, 10),
       (2, 200000.00, 5),
       (1, 50000.00, 20),
       (3, 300000.00, 2),
       (1, 120000.00, 15);

--1.Tạo Clustered Index trên cột category_id
-- Tạo sổ chỉ mục
CREATE INDEX idx_products_category_id ON Products (category_id);
CLUSTER Products USING idx_products_category_id;

--2.Tạo Non-clustered Index trên cột price
CREATE INDEX idx_products_price ON Products(price);

--3.Thực hiện truy vấn
EXPLAIN ANALYZE
SELECT *
FROM Products
WHERE category_id = 1
ORDER BY price;

--Giải thích
/*
 Bộ lọc WHERE category_id = 1 (Hưởng lợi từ Clustered): Nhờ lệnh CLUSTER,
 dữ liệu vật lý đã được gộp cụm. Hệ thống chỉ cần mở sổ chỉ mục tìm đến vị trí
 đầu tiên chứa category_id = 1, sau đó đọc cực kỳ nhanh trên ổ cứng cho đến
 khi hết category_id = 1 mà không cần phải nhảy cóc liên tục giữa các trang đĩa
 khác nhau. Điều này làm cho việc quét theo mảng/khoảng (range scan) siêu nhanh
.
 Mệnh đề ORDER BY price (Hưởng lợi từ Non-clustered): Nếu không có Index trên cột price,
 CSDL sau khi nhặt ra được các sản phẩm của danh mục 1 sẽ phải nạp chúng vào bộ nhớ RAM
 để chạy thuật toán sắp xếp lại từ đầu. Tuy nhiên, nhờ Non-clustered Index idx_products_price
 đã được sắp xếp sẵn từ A-Z, CSDL có thể đối chiếu và lấy trực tiếp dữ liệu theo đúng thứ tự
 mà không cần tốn tài nguyên CPU và RAM để thực hiện thao tác Sort nặng nề.
 */