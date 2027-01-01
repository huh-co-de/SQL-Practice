
-- Retail Operations SQL Practice Database | MySQL 8.x
-- Run the entire script in MySQL Workbench.
-- WARNING: drops and recreates retail_ops_practice. Do not use on data you need.
DROP DATABASE IF EXISTS retail_ops_practice;
CREATE DATABASE retail_ops_practice;
USE retail_ops_practice;

CREATE TABLE customers (
 customer_id INT PRIMARY KEY AUTO_INCREMENT,
 customer_name VARCHAR(100) NOT NULL,
 email VARCHAR(150) UNIQUE,
 phone VARCHAR(25),
 region VARCHAR(30) NOT NULL,
 signup_date DATE NOT NULL,
 customer_segment VARCHAR(20) DEFAULT 'Regular'
);
CREATE TABLE products (
 product_id INT PRIMARY KEY AUTO_INCREMENT,
 product_name VARCHAR(100) NOT NULL,
 category VARCHAR(40) NOT NULL,
 unit_price DECIMAL(10,2) NOT NULL,
 stock_quantity INT NOT NULL DEFAULT 0,
 reorder_level INT NOT NULL DEFAULT 5,
 discount_percent DECIMAL(5,2) DEFAULT 0,
 is_active TINYINT(1) DEFAULT 1,
 created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE orders (
 order_id INT PRIMARY KEY AUTO_INCREMENT,
 customer_id INT NOT NULL,
 order_date DATETIME NOT NULL,
 order_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
 payment_method VARCHAR(20) NOT NULL,
 shipping_region VARCHAR(30) NOT NULL,
 CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
 order_item_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT NOT NULL,
 product_id INT NOT NULL,
 quantity INT NOT NULL,
 unit_price DECIMAL(10,2) NOT NULL,
 discount_percent DECIMAL(5,2) DEFAULT 0,
 CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
 CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Helper tables for trigger/event exercises
CREATE TABLE order_audit (
 audit_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT,
 action_type VARCHAR(30),
 action_note VARCHAR(255),
 action_time DATETIME NOT NULL
);
CREATE TABLE stock_audit (
 stock_audit_id INT PRIMARY KEY AUTO_INCREMENT,
 product_id INT,
 old_stock INT,
 new_stock INT,
 changed_at DATETIME NOT NULL
);
CREATE TABLE product_price_history (
 price_history_id INT PRIMARY KEY AUTO_INCREMENT,
 product_id INT,
 old_price DECIMAL(10,2),
 new_price DECIMAL(10,2),
 changed_at DATETIME NOT NULL
);
CREATE TABLE customer_archive (
 archive_id INT PRIMARY KEY AUTO_INCREMENT,
 customer_id INT,
 customer_name VARCHAR(100),
 email VARCHAR(150),
 phone VARCHAR(25),
 archived_at DATETIME NOT NULL
);
CREATE TABLE order_archive (
 archive_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT UNIQUE,
 customer_id INT,
 order_date DATETIME,
 order_status VARCHAR(20),
 archived_at DATETIME NOT NULL
);
CREATE TABLE event_log (
 event_log_id INT PRIMARY KEY AUTO_INCREMENT,
 event_name VARCHAR(100),
 event_message VARCHAR(255),
 created_at DATETIME NOT NULL
);
CREATE TABLE daily_sales_summary (
 summary_id INT PRIMARY KEY AUTO_INCREMENT,
 summary_date DATE NOT NULL UNIQUE,
 order_count INT NOT NULL,
 sales_amount DECIMAL(12,2) NOT NULL
);

-- Customers: 25 rows
INSERT INTO customers (customer_name,email,phone,region,signup_date,customer_segment) VALUES
('Aarav Sharma','aarav.sharma@example.com','9810000001','North','2023-01-15','Regular'),
('Asha Mehta','asha.mehta@example.com','9810000002','West','2023-02-10','Premium'),
('Kabir Verma','kabir.verma@example.com','9810000003','South','2023-03-22','Regular'),
('Diya Nair','diya.nair@example.com','9810000004','South','2023-04-04','Premium'),
('Ishaan Gupta','ishaan.gupta@example.com','9810000005','North','2023-04-18','Regular'),
('Meera Iyer','meera.iyer@example.com','9810000006','East','2023-05-02','Regular'),
('Arjun Rao','arjun.rao@example.com','9810000007','West','2023-05-20','Premium'),
('Ananya Das','ananya.das@example.com','9810000008','East','2023-06-11','Regular'),
('Vivaan Singh','vivaan.singh@example.com','9810000009','North','2023-06-25','Regular'),
('Saanvi Kapoor','saanvi.kapoor@example.com','9810000010','West','2023-07-09','Premium'),
('Reyansh Joshi','reyansh.joshi@example.com','9810000011','South','2023-07-28','Regular'),
('Myra Chawla','myra.chawla@example.com','9810000012','North','2023-08-12','Regular'),
('Aditya Menon','aditya.menon@example.com','9810000013','South','2023-09-01','Premium'),
('Kiara Roy','kiara.roy@example.com','9810000014','East','2023-09-17','Regular'),
('Atharv Jain','atharv.jain@example.com','9810000015','West','2023-10-05','Regular'),
('Riya Malhotra','riya.malhotra@example.com','9810000016','North','2023-10-29','Premium'),
('Krish Patel','krish.patel@example.com','9810000017','West','2023-11-14','Regular'),
('Pari Sethi','pari.sethi@example.com','9810000018','East','2023-12-03','Regular'),
('Dev Khanna','dev.khanna@example.com','9810000019','North','2024-01-08','Premium'),
('Tara Bose','tara.bose@example.com','9810000020','East','2024-01-26','Regular'),
('Neil Fernandes','neil.fernandes@example.com','9810000021','South','2024-02-13','Regular'),
('Ira Saxena','ira.saxena@example.com','9810000022','North','2024-03-07','Premium'),
('Yash Bhatia','yash.bhatia@example.com','9810000023','West','2024-03-19','Regular'),
('Nisha Pillai','nisha.pillai@example.com','9810000024','South','2024-04-02','Regular'),
('Om Prakash','om.prakash@example.com','9810000025','East','2024-04-21','Premium');

-- Products: 25 rows
INSERT INTO products (product_name,category,unit_price,stock_quantity,reorder_level,discount_percent,is_active) VALUES
('Wireless Mouse','Electronics',799,45,10,5,1),('Mechanical Keyboard','Electronics',2499,18,5,10,1),
('USB-C Hub','Electronics',1899,12,5,0,1),('Laptop Stand','Electronics',1199,25,8,5,1),
('Headphones','Electronics',3299,9,6,10,1),('Notebook A5','Stationery',99,120,25,0,1),
('Ballpoint Pen Pack','Stationery',149,80,20,0,1),('Desk Organizer','Stationery',499,14,8,5,1),
('Whiteboard','Stationery',899,7,5,0,1),('Sticky Notes Set','Stationery',79,150,30,0,1),
('Office Chair','Furniture',7999,6,3,10,1),('Study Desk','Furniture',6499,4,2,5,1),
('Bookshelf','Furniture',5499,8,3,0,1),('Filing Cabinet','Furniture',8999,2,2,5,1),
('Table Lamp','Furniture',1499,16,5,0,1),('Water Bottle','Lifestyle',599,35,10,5,1),
('Backpack','Lifestyle',1999,20,7,10,1),('Lunch Box','Lifestyle',749,22,8,0,1),
('Travel Mug','Lifestyle',899,11,5,5,1),('Yoga Mat','Lifestyle',1299,13,5,0,1),
('Monitor 24 Inch','Electronics',11999,5,3,5,1),('Webcam HD','Electronics',2199,10,4,0,1),
('Printer Paper Ream','Stationery',349,60,15,0,1),('Footrest','Furniture',1799,3,4,5,1),
('Phone Charger','Electronics',699,0,10,0,0);

-- Orders: 30 rows
INSERT INTO orders (customer_id,order_date,order_status,payment_method,shipping_region) VALUES
(1,'2024-01-05 10:15:00','Delivered','UPI','North'),(2,'2024-01-08 12:30:00','Delivered','Card','West'),
(3,'2024-01-12 15:45:00','Cancelled','UPI','South'),(4,'2024-01-18 09:20:00','Delivered','NetBanking','South'),
(5,'2024-02-02 11:10:00','Delivered','Card','North'),(6,'2024-02-07 13:05:00','Pending','UPI','East'),
(7,'2024-02-14 16:25:00','Delivered','Card','West'),(8,'2024-02-20 10:50:00','Shipped','UPI','East'),
(9,'2024-03-03 14:00:00','Delivered','Cash','North'),(10,'2024-03-09 17:35:00','Delivered','Card','West'),
(11,'2024-03-16 09:40:00','Cancelled','UPI','South'),(12,'2024-03-22 12:15:00','Delivered','NetBanking','North'),
(13,'2024-04-01 11:00:00','Delivered','UPI','South'),(14,'2024-04-06 15:30:00','Pending','Card','East'),
(15,'2024-04-13 10:05:00','Delivered','UPI','West'),(16,'2024-04-21 18:10:00','Shipped','Card','North'),
(17,'2024-05-02 09:25:00','Delivered','NetBanking','West'),(18,'2024-05-08 14:45:00','Delivered','UPI','East'),
(19,'2024-05-15 16:00:00','Delivered','Card','North'),(20,'2024-05-22 10:35:00','Cancelled','Cash','East'),
(21,'2024-06-03 12:20:00','Delivered','UPI','South'),(22,'2024-06-10 13:55:00','Delivered','Card','North'),
(23,'2024-06-17 17:10:00','Pending','UPI','West'),(24,'2024-06-24 08:50:00','Delivered','NetBanking','South'),
(25,'2024-07-02 11:30:00','Delivered','Card','East'),(1,'2024-07-09 15:00:00','Delivered','UPI','North'),
(3,'2024-07-18 09:15:00','Shipped','Card','South'),(7,'2024-07-26 14:25:00','Delivered','UPI','West'),
(10,'2024-08-04 10:45:00','Pending','Card','West'),(19,'2024-08-12 16:35:00','Delivered','NetBanking','North');

-- 60 order item rows
INSERT INTO order_items (order_id,product_id,quantity,unit_price,discount_percent) VALUES
(1,1,2,799,5),(1,6,5,99,0),(2,2,1,2499,10),(2,8,1,499,5),(3,16,2,599,5),
(4,11,1,7999,10),(4,15,1,1499,0),(5,3,1,1899,0),(5,7,3,149,0),(6,10,4,79,0),
(6,23,2,349,0),(7,5,1,3299,10),(7,17,1,1999,10),(8,4,1,1199,5),(8,22,1,2199,0),
(9,1,1,799,5),(9,18,2,749,0),(10,21,1,11999,5),(10,6,10,99,0),(11,20,1,1299,0),
(12,12,1,6499,5),(12,13,1,5499,0),(13,2,1,2499,10),(13,3,1,1899,0),(14,9,1,899,0),
(14,10,5,79,0),(15,14,1,8999,5),(15,7,2,149,0),(16,5,1,3299,10),(16,19,2,899,5),
(17,11,1,7999,10),(17,1,2,799,5),(18,8,2,499,5),(18,23,3,349,0),(19,21,1,11999,5),
(19,22,1,2199,0),(20,16,3,599,5),(21,17,1,1999,10),(21,20,1,1299,0),(22,12,1,6499,5),
(22,15,2,1499,0),(23,6,8,99,0),(23,7,5,149,0),(24,13,1,5499,0),(24,18,2,749,0),
(25,4,2,1199,5),(25,1,1,799,5),(26,3,1,1899,0),(26,10,10,79,0),(27,5,1,3299,10),
(27,16,2,599,5),(28,2,1,2499,10),(28,8,1,499,5),(29,22,1,2199,0),(29,19,1,899,5),
(30,21,1,11999,5),(30,6,4,99,0);

-- Verify row counts
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL 
SELECT 'products', COUNT(*) FROM products
UNION ALL 
SELECT 'orders', COUNT(*) FROM orders
UNION ALL 
SELECT 'order_items', COUNT(*) FROM order_items;

-- Sample join to confirm relationships and calculate line revenue
SELECT o.order_id, c.customer_name, o.order_date, p.product_name,
       oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price * (1 - oi.discount_percent / 100) AS line_revenue
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
ORDER BY o.order_id, oi.order_item_id;
-- Create and test trigger/event examples separately from the notes.
