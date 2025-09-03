-- Create database
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- Customers table
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    country VARCHAR(50),
    signup_date DATE
);

-- Products table
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

-- Orders table
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Order_Items table
CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);



-- Insert Customers
INSERT INTO Customers (name, email, country, signup_date) VALUES
('Alice Johnson', 'alice@example.com', 'UK', '2024-01-15'),
('Bob Smith', 'bob@example.com', 'USA', '2024-02-20'),
('Charlie Brown', 'charlie@example.com', 'Canada', '2024-03-10'),
('Diana Prince', 'diana@example.com', 'UK', '2024-03-22'),
('Ethan Hunt', 'ethan@example.com', 'Germany', '2024-04-05');

-- Insert Products
INSERT INTO Products (product_name, category, price) VALUES
('Laptop Pro 15', 'Electronics', 1200.00),
('Wireless Mouse', 'Electronics', 25.50),
('Office Chair', 'Furniture', 150.00),
('Water Bottle', 'Sports', 12.99),
('Smartphone X', 'Electronics', 850.00),
('Running Shoes', 'Sports', 75.00),
('Desk Lamp', 'Furniture', 45.00),
('Headphones', 'Electronics', 60.00);

-- Insert Orders
INSERT INTO Orders (customer_id, order_date, total_amount) VALUES
(1, '2024-05-01', 1225.50),  -- Alice
(2, '2024-05-03', 850.00),   -- Bob
(3, '2024-05-05', 207.99),   -- Charlie
(1, '2024-05-10', 75.00),    -- Alice
(4, '2024-05-15', 1212.99),  -- Diana
(5, '2024-05-20', 60.00);    -- Ethan

-- Insert Order_Items
INSERT INTO Order_Items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1200.00),   -- Alice Laptop
(1, 2, 1, 25.50),     -- Alice Mouse
(2, 5, 1, 850.00),    -- Bob Smartphone
(3, 3, 1, 150.00),    -- Charlie Chair
(3, 4, 1, 12.99),     -- Charlie Bottle
(3, 8, 1, 45.00),     -- Charlie Lamp
(4, 6, 1, 75.00),     -- Alice Shoes
(5, 1, 1, 1200.00),   -- Diana Laptop
(5, 4, 1, 12.99),     -- Diana Bottle
(6, 8, 1, 60.00);     -- Ethan Headphones




SELECT * FROM Customers;


SELECT * FROM Products;


SELECT * FROM Orders;


SELECT * FROM Order_Items;


-- Task 4: SQL for Data Analysis
-- Database: ecommerce_db

USE ecommerce_db;

-- ============================
-- 1. Basic SELECT with WHERE
-- ============================
-- Find all customers from the UK
SELECT customer_id, name, email, country
FROM Customers
WHERE country = 'UK';

-- ============================
-- 2. ORDER BY
-- ============================
-- Get the top 10 most expensive products
SELECT product_id, product_name, category, price
FROM Products
ORDER BY price DESC
LIMIT 10;

-- ============================
-- 3. GROUP BY with Aggregates
-- ============================
-- Find total spending by each customer
SELECT c.customer_id, c.name, SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- ============================
-- 4. INNER JOIN
-- ============================
-- Show details of each order with customer name
SELECT o.order_id, o.order_date, c.name AS customer_name, o.total_amount
FROM Orders o
INNER JOIN Customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- ============================
-- 5. LEFT JOIN
-- ============================
-- List all customers and their orders (if any)
SELECT c.name, o.order_id, o.total_amount
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
ORDER BY c.name;

-- ============================
-- 6. Subquery
-- ============================
-- Find customers who spent more than the average total order amount
SELECT name, customer_id
FROM Customers
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > (
        SELECT AVG(total_amount) FROM Orders
    )
);

-- ============================
-- 7. Aggregate Function
-- ============================
-- Average order value per customer
SELECT c.customer_id, c.name, AVG(o.total_amount) AS avg_order_value
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY avg_order_value DESC;

-- ============================
-- 8. Create a View
-- ============================
-- Create a view to simplify sales analysis
CREATE OR REPLACE VIEW SalesSummary AS
SELECT c.name AS customer_name, o.order_id, o.order_date, SUM(oi.quantity * oi.unit_price) AS order_value
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
GROUP BY c.name, o.order_id, o.order_date;

-- Use the view
SELECT * FROM SalesSummary ORDER BY order_value DESC;

-- ============================
-- 9. Index Optimization
-- ============================
-- Add index on foreign keys for faster joins
CREATE INDEX idx_orders_customer ON Orders(customer_id);
CREATE INDEX idx_order_items_order ON Order_Items(order_id);
CREATE INDEX idx_order_items_product ON Order_Items(product_id);
