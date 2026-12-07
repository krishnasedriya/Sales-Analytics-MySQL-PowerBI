-- ============================================================================
-- Project: SalesAnalytics_Pro
-- Description: Complete Database Schema, Stored Procedures, Data Reconciliation,
--              Analytical Views, and Business KPI Queries
-- ============================================================================

CREATE DATABASE IF NOT EXISTS SalesAnalytics_Pro;
USE SalesAnalytics_Pro;

-- 1. Customers Table
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    gender ENUM('Male','Female'),
    age INT,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    city VARCHAR(50),
    state VARCHAR(50),
    registration_date DATE
);

-- 2. Products Table
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    brand VARCHAR(50),
    price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    stock_quantity INT
);

-- 3. Orders Table
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    order_status ENUM('Pending','Shipped','Delivered','Cancelled'),
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- 4. Order Details Table
CREATE TABLE Order_Details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- 5. Payments Table
CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    payment_date DATE,
    payment_method ENUM('Cash','Credit Card','Debit Card','UPI','Net Banking'),
    payment_status ENUM('Paid','Pending','Failed'),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- ============================================================================
-- STORED PROCEDURES FOR DATA GENERATION & RECONCILIATION
-- ============================================================================

DROP PROCEDURE IF EXISTS GenerateCustomers;
DELIMITER //
CREATE PROCEDURE GenerateCustomers()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 200 DO
        INSERT INTO Customers (
            customer_name, gender, age, email, phone, city, state, registration_date
        )
        VALUES (
            CONCAT('Customer ', i),
            IF(MOD(i, 2) = 0, 'Male', 'Female'),
            18 + MOD(i, 43),
            CONCAT('customer', i, '@gmail.com'),
            CONCAT('9', LPAD(i, 9, '0')),
            ELT(1 + MOD(i, 10),
                'Ratlam','Indore','Bhopal','Ujjain','Dewas',
                'Jaipur','Delhi','Mumbai','Pune','Ahmedabad'),
            ELT(1 + MOD(i, 5),
                'Madhya Pradesh','Rajasthan','Delhi','Maharashtra','Gujarat'),
            DATE_ADD('2024-01-01', INTERVAL MOD(i, 900) DAY)
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL GenerateCustomers();

DROP PROCEDURE IF EXISTS GenerateProducts;
DELIMITER //
CREATE PROCEDURE GenerateProducts()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 100 DO
        INSERT INTO Products (
            product_name, category, brand, price, cost_price, stock_quantity
        )
        VALUES (
            CONCAT(
                ELT(1 + MOD(i-1, 10),
                'Laptop','Smartphone','Keyboard','Mouse','Monitor',
                'Headphones','Tablet','Printer','Smart Watch','Speaker'),
                ' Model ', i
            ),
            ELT(1 + MOD(i-1, 5),
                'Electronics','Accessories','Computers',
                'Mobile','Home Appliances'
            ),
            ELT(1 + MOD(i-1, 8),
                'HP','Dell','Samsung','Apple',
                'Lenovo','Sony','Logitech','Boat'
            ),
            ROUND(1000 + RAND() * 49000, 2),
            ROUND(500 + RAND() * 30000, 2),
            FLOOR(10 + RAND() * 491)
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL GenerateProducts();

UPDATE Products
SET cost_price = ROUND(price * (0.55 + RAND() * 0.25), 2)
WHERE product_id > 0;

DROP PROCEDURE IF EXISTS GenerateOrders;
DELIMITER //
CREATE PROCEDURE GenerateOrders()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 500 DO
        INSERT INTO Orders (
            customer_id, order_date, order_status, total_amount
        )
        VALUES (
            FLOOR(1 + RAND() * 200),
            DATE_ADD('2024-01-01', INTERVAL FLOOR(RAND() * 1065) DAY),
            ELT(FLOOR(1 + RAND() * 4), 'Pending','Shipped','Delivered','Cancelled'),
            ROUND(1000 + RAND() * 49000, 2)
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL GenerateOrders();

DROP PROCEDURE IF EXISTS GenerateOrderDetails;
DELIMITER //
CREATE PROCEDURE GenerateOrderDetails()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_order_id INT;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_price DECIMAL(10,2);

    WHILE i <= 700 DO
        SET v_order_id = FLOOR(1 + RAND() * 500);
        SET v_product_id = FLOOR(1 + RAND() * 100);
        SET v_quantity = FLOOR(1 + RAND() * 5);

        SELECT price INTO v_price FROM Products WHERE product_id = v_product_id;

        INSERT INTO Order_Details (order_id, product_id, quantity, unit_price)
        VALUES (v_order_id, v_product_id, v_quantity, v_price);

        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL GenerateOrderDetails();

DROP PROCEDURE IF EXISTS FillMissingOrderDetails;
DELIMITER //
CREATE PROCEDURE FillMissingOrderDetails()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_price DECIMAL(10,2);

    WHILE i <= 500 DO
        IF NOT EXISTS (SELECT 1 FROM Order_Details WHERE order_id = i) THEN
            SET v_product_id = FLOOR(1 + RAND() * 100);
            SET v_quantity = FLOOR(1 + RAND() * 5);
            SELECT price INTO v_price FROM Products WHERE product_id = v_product_id;

            INSERT INTO Order_Details (order_id, product_id, quantity, unit_price)
            VALUES (i, v_product_id, v_quantity, v_price);
        END IF;
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL FillMissingOrderDetails();

-- Synchronize Order Total Amounts with Line-Item Sums
UPDATE Orders o
JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS calculated_total
    FROM Order_Details
    GROUP BY order_id
) d ON o.order_id = d.order_id
SET o.total_amount = d.calculated_total
WHERE o.order_id > 0;

DROP PROCEDURE IF EXISTS GeneratePayments;
DELIMITER //
CREATE PROCEDURE GeneratePayments()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_order_date DATE;

    WHILE i <= 500 DO
        SELECT order_date INTO v_order_date FROM Orders WHERE order_id = i;

        INSERT INTO Payments (order_id, payment_date, payment_method, payment_status)
        VALUES (
            i,
            DATE_ADD(v_order_date, INTERVAL FLOOR(RAND() * 3) DAY),
            ELT(FLOOR(1 + RAND() * 5), 'Cash','Credit Card','Debit Card','UPI','Net Banking'),
            ELT(FLOOR(1 + RAND() * 3), 'Paid','Pending','Failed')
        );
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

CALL GeneratePayments();

-- Align Payment Status with Order Status
UPDATE Payments p
JOIN Orders o ON p.order_id = o.order_id
SET p.payment_status =
    CASE
        WHEN o.order_status = 'Pending' THEN 'Pending'
        WHEN o.order_status IN ('Shipped', 'Delivered') THEN 'Paid'
        WHEN o.order_status = 'Cancelled' THEN 'Failed'
    END
WHERE p.payment_id > 0;

-- ============================================================================
-- ANALYTICAL VIEWS FOR POWER BI INTEGRATION
-- ============================================================================

CREATE OR REPLACE VIEW vw_Sales_Analysis AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    c.customer_id,
    c.customer_name,
    c.city,
    c.state,
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    od.quantity,
    od.unit_price,
    p.cost_price,
    (od.quantity * od.unit_price) AS Revenue,
    (od.quantity * p.cost_price) AS Total_Cost,
    (od.quantity * (od.unit_price - p.cost_price)) AS Profit,
    pm.payment_method,
    pm.payment_status
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id
LEFT JOIN Payments pm ON o.order_id = pm.order_id;

CREATE OR REPLACE VIEW vw_Sales_KPI AS
SELECT
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    COUNT(DISTINCT CASE WHEN o.order_status IN ('Shipped', 'Delivered') THEN o.order_id END) AS Completed_Orders,
    COUNT(DISTINCT CASE WHEN o.order_status = 'Pending' THEN o.order_id END) AS Pending_Orders,
    COUNT(DISTINCT CASE WHEN o.order_status = 'Cancelled' THEN o.order_id END) AS Cancelled_Orders,
    SUM(CASE WHEN o.order_status IN ('Shipped', 'Delivered') THEN od.quantity * od.unit_price ELSE 0 END) AS Total_Revenue,
    SUM(CASE WHEN o.order_status IN ('Shipped', 'Delivered') THEN od.quantity * (od.unit_price - p.cost_price) ELSE 0 END) AS Total_Profit
FROM Orders o
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id;

-- ============================================================================
-- BUSINESS INTELLIGENCE & KPI QUERIES
-- ============================================================================

-- 1. Executive Summary KPIs
SELECT
    Total_Orders,
    Completed_Orders,
    Pending_Orders,
    Cancelled_Orders,
    Total_Revenue,
    Total_Profit,
    ROUND((Total_Profit / NULLIF(Total_Revenue, 0)) * 100, 2) AS Profit_Margin_Percentage
FROM vw_Sales_KPI;

-- 2. Monthly Revenue Trend
SELECT
    YEAR(o.order_date) AS Sales_Year,
    MONTH(o.order_date) AS Sales_Month,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(od.quantity * od.unit_price) AS Total_Revenue
FROM Orders o
JOIN Order_Details od ON o.order_id = od.order_id
WHERE o.order_status IN ('Shipped', 'Delivered')
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY Sales_Year, Sales_Month;

-- 3. Top 10 Products by Quantity Sold
SELECT
    p.product_name,
    p.category,
    SUM(od.quantity) AS Total_Quantity_Sold,
    SUM(od.quantity * od.unit_price) AS Total_Revenue,
    SUM(od.quantity * (od.unit_price - p.cost_price)) AS Total_Profit
FROM Order_Details od
JOIN Products p ON od.product_id = p.product_id
JOIN Orders o ON od.order_id = o.order_id
WHERE o.order_status IN ('Shipped', 'Delivered')
GROUP BY p.product_id, p.product_name, p.category
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;

-- 4. Top 10 Customers by Spending
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    SUM(od.quantity * od.unit_price) AS Total_Spending
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Details od ON o.order_id = od.order_id
WHERE o.order_status IN ('Shipped', 'Delivered')
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY Total_Spending DESC
LIMIT 10;

-- 5. Category-Wise Profitability
SELECT
    p.category,
    SUM(od.quantity) AS Total_Quantity_Sold,
    SUM(od.quantity * od.unit_price) AS Total_Revenue,
    SUM(od.quantity * p.cost_price) AS Total_Cost,
    SUM(od.quantity * (od.unit_price - p.cost_price)) AS Total_Profit,
    ROUND(SUM(od.quantity * (od.unit_price - p.cost_price)) / NULLIF(SUM(od.quantity * od.unit_price), 0) * 100, 2) AS Profit_Margin
FROM Products p
JOIN Order_Details od ON p.product_id = od.product_id
JOIN Orders o ON od.order_id = o.order_id
WHERE o.order_status IN ('Shipped', 'Delivered')
GROUP BY p.category
ORDER BY Total_Revenue DESC;

-- 6. City-Wise Sales Performance
SELECT
    c.city,
    COUNT(DISTINCT o.order_id) AS Total_Orders,
    COUNT(DISTINCT c.customer_id) AS Total_Customers,
    SUM(od.quantity * od.unit_price) AS Total_Revenue,
    SUM(od.quantity * (od.unit_price - p.cost_price)) AS Total_Profit
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id
WHERE o.order_status IN ('Shipped', 'Delivered')
GROUP BY c.city
ORDER BY Total_Revenue DESC;

-- 7. Payment Method Performance
SELECT
    payment_method,
    COUNT(payment_id) AS Total_Payments,
    SUM(CASE WHEN payment_status = 'Paid' THEN 1 ELSE 0 END) AS Successful_Payments,
    SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) AS Failed_Payments
FROM Payments
GROUP BY payment_method
ORDER BY Total_Payments DESC;
