DROP SCHEMA IF EXISTS btg2 CASCADE;
CREATE SCHEMA btg2;
SET search_path TO btg2;

-- --- PHAN 1: TAO CAU TRUC BANG ---

CREATE TABLE customer (
                          customer_id SERIAL PRIMARY KEY,
                          full_name VARCHAR(100),
                          region VARCHAR(50)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customer(customer_id),
                        total_amount DECIMAL(10,2),
                        order_date DATE,
                        status VARCHAR(20)
);

CREATE TABLE product (
                         product_id SERIAL PRIMARY KEY,
                         name VARCHAR(100),
                         price DECIMAL(10,2),
                         category VARCHAR(50)
);

CREATE TABLE order_detail (
                              order_id INT REFERENCES orders(order_id),
                              product_id INT REFERENCES product(product_id),
                              quantity INT,
                              PRIMARY KEY (order_id, product_id)
);

-- --- PHAN 2: CHEN DU LIEU "BINH THUONG" (VALUES) ---

-- Chen vai khach hang (ID: 1, 2, 3)
INSERT INTO customer (full_name, region) VALUES
                                             ('Nguyễn Văn A', 'North'),
                                             ('Trần Thị B', 'South'),
                                             ('Lê Hùng C', 'Central');

-- Chen vai san pham (ID: 1, 2, 3, 4)
INSERT INTO product (name, price, category) VALUES
                                                ('Laptop Pro 15"', 1500.00, 'Electronics'),
                                                ('Chuột quang không dây', 50.00, 'Electronics'),
                                                ('Sách Lập Trình SQL', 40.00, 'Books'),
                                                ('Áo thun P', 20.00, 'Clothing');

-- Chen vai don hang (ID: 1, 2, 3)
-- (Tong tien nay se duoc tinh toan dua tren chi tiet don hang)
INSERT INTO orders (customer_id, total_amount, order_date, status) VALUES
                                                                       (1, 1550.00, '2025-10-20', 'Shipped'),   -- Don hang 1 cua Nguyen Van A
                                                                       (2, 80.00, '2025-10-21', 'Pending'),   -- Don hang 2 cua Tran Thi B
                                                                       (1, 70.00, '2025-10-22', 'Delivered'); -- Don hang 3 cua Nguyen Van A

-- Chen chi tiet cho cac don hang
INSERT INTO order_detail (order_id, product_id, quantity) VALUES
-- Don hang 1: 1 Laptop (1500) + 1 Chuot (50) = 1550
(1, 1, 1),
(1, 2, 1),

-- Don hang 2: 2 Sach SQL (2 * 40) = 80
(2, 3, 2),

-- Don hang 3: 1 Chuot (50) + 1 Ao thun (20) = 70
(3, 2, 1),
(3, 4, 1);

CREATE VIEW v_revenue_by_region as
    SELECT c.region,sum(o.total_amount) as total_revenue
    FROM customer c join orders o on c.customer_id = o.customer_id
group by c.region;

SELECT * FROM v_revenue_by_region
ORDER BY total_revenue DESC
LIMIT 3;


CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY DATE_TRUNC('month', order_date);

-- Chay lenh tao Materialized View tu trong anh
CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY DATE_TRUNC('month', order_date);