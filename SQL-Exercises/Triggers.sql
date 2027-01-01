
-- First example: automatically log a new order 
DELIMITER $$

CREATE TRIGGER trg_orders_after_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_audit
        (order_id, action_type, action_note, action_time)
    VALUES
        (NEW.order_id, 'INSERT', 'Order created', NOW());
END $$

DELIMITER ;

INSERT INTO orders (customer_id,order_date,order_status,payment_method,shipping_region) VALUES
(11,'2024-07-05 11:15:00','Delivered','UPI','North');

select * from order_audit;
DROP TRIGGER IF EXISTS trg_orders_after_insert;

-- ================================================================================
-- Example: adjust negative stock before insert
DROP TRIGGER IF EXISTS trg_products_before_insert_stock;

DELIMITER $$
CREATE TRIGGER trg_products_before_insert_stock
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity < 0 THEN
        SET NEW.stock_quantity = 0;
    END IF;
END $$
DELIMITER ;

INSERT INTO products (product_name,category,unit_price,stock_quantity,reorder_level,discount_percent,is_active) VALUES
('Smart Phone','Electronics',20799,-10,10,5,1);

-- =================================================================================
-- BEFORE INSERT triggers
-- Example 1: set a missing order status
DROP TRIGGER IF EXISTS trg_orders_before_insert_status;

DELIMITER $$
CREATE TRIGGER trg_orders_before_insert_status
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF NEW.order_status IS NULL OR NEW.order_status = '' THEN
        SET NEW.order_status = 'Pending';
    END IF;
END $$
DELIMITER ;

INSERT INTO orders (customer_id,order_date,order_status,payment_method,shipping_region) VALUES
(32,'2024-07-05 11:15:00','','UPI','North');

select * from orders;

-- =======================================================================
-- Example 2: clean text on insert 
DROP TRIGGER IF EXISTS trg_customers_before_insert_name;

DELIMITER $$
CREATE TRIGGER trg_customers_before_insert_name
BEFORE INSERT ON customers
FOR EACH ROW
BEGIN
    SET NEW.customer_name = TRIM(NEW.customer_name);
    SET NEW.email = LOWER(TRIM(NEW.email));
END $$
DELIMITER ;

INSERT INTO customers (customer_name,email,phone,region,signup_date,customer_segment) VALUES
('   Tony Stark   ','   Tony.stark@example.com  ','9810000001','North','2023-01-15','Regular');

select * from customers;

-- ==================================================================
-- Example 3: constrain discount
DROP TRIGGER IF EXISTS trg_products_before_insert_discount;
DELIMITER $$
CREATE TRIGGER trg_products_before_insert_discount
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.discount_percent < 0 OR NEW.discount_percent > 80 THEN
        SET NEW.discount_percent = 0;
    END IF;
END $$
DELIMITER ;

INSERT INTO products (product_name,category,unit_price,stock_quantity,reorder_level,discount_percent,is_active) VALUES
('Earbuds','Electronics',20799,-10,10,90,1);

select * from products;

-- =========================================================================
-- BEFORE UPDATE triggers
-- Example 4: prevent negative stock on update
DROP TRIGGER IF EXISTS trg_products_before_update_stock;
DELIMITER $$
CREATE TRIGGER trg_products_before_update_stock
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity < 0 THEN
        SET NEW.stock_quantity = 0;
    END IF;
END $$
DELIMITER ;

UPDATE products SET stock_quantity = -10 WHERE product_id = 1;

select * from products;

-- ==============================================================================
-- Example 5: automatically update a timestamp
DROP TRIGGER IF EXISTS trg_products_before_update_timestamp;
DELIMITER $$
CREATE TRIGGER trg_products_before_update_timestamp
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
END $$
DELIMITER ;

-- ================================================================================
-- Example 6: log only when order status changes
DROP TRIGGER IF EXISTS trg_orders_after_update_status;

DELIMITER $$
CREATE TRIGGER trg_orders_after_update_status
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.order_status <> NEW.order_status THEN
        INSERT INTO order_audit
            (order_id, action_type, action_note, action_time)
        VALUES
            (NEW.order_id, 'STATUS UPDATE',
             CONCAT('Status changed from ', OLD.order_status,
                    ' to ', NEW.order_status), NOW());
    END IF;
END $$
DELIMITER ;

select * from orders;

UPDATE orders SET order_status = 'Cancelled' WHERE order_id = 1;
SELECT * FROM order_audit WHERE order_id = 1 ORDER BY audit_id;

-- ==============================================================================
-- AFTER INSERT / UPDATE / DELETE
-- Example 7: audit each inserted order
DROP TRIGGER IF EXISTS trg_orders_after_insert_audit;

DELIMITER $$
CREATE TRIGGER trg_orders_after_insert_audit
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_audit (order_id, action_type, action_note, action_time)
    VALUES (NEW.order_id, 'INSERT', 'New order inserted', NOW());
END $$
DELIMITER ;

select * from orders;

INSERT INTO orders (customer_id,order_date,order_status,payment_method,shipping_region) VALUES
(26,'2024-07-05 11:15:00','','UPI','North');

select * from order_audit;

-- ================================================================================== 
-- Example 8: save product price history
DROP TRIGGER IF EXISTS trg_products_after_update_price;

DELIMITER $$
CREATE TRIGGER trg_products_after_update_price
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NOT (OLD.unit_price <=> NEW.unit_price) THEN
        INSERT INTO product_price_history
            (product_id, old_price, new_price, changed_at)
        VALUES (NEW.product_id, OLD.unit_price, NEW.unit_price, NOW());
    END IF;
END $$
DELIMITER ;

select * from products;
UPDATE products SET unit_price = '17000' WHERE product_id = 26;
select * from product_price_history;

-- ========================================================================== 
-- Example 9: archive a deleted customer
DROP TRIGGER IF EXISTS trg_customers_after_delete;
DELIMITER $$
CREATE TRIGGER trg_customers_after_delete
AFTER DELETE ON customers
FOR EACH ROW
BEGIN
    INSERT INTO customer_archive
        (customer_id, customer_name, email, phone, archived_at)
    VALUES
        (OLD.customer_id, OLD.customer_name, OLD.email, OLD.phone, NOW());
END $$
DELIMITER ;

select * from customers;
select * from orders;
select * from order_items;
DELETE FROM order_items
WHERE order_id IN (
    SELECT order_id
    FROM orders
    WHERE customer_id = 1
);
DELETE FROM orders
WHERE customer_id = 1;
delete from customers where customer_id = 1;

select * from customer_archive;
-- =========================================================================
-- Example 10: audit stock changes
DROP TRIGGER IF EXISTS trg_products_after_update_stock_audit;
DELIMITER $$
CREATE TRIGGER trg_products_after_update_stock_audit
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NOT (OLD.stock_quantity <=> NEW.stock_quantity) THEN
        INSERT INTO stock_audit (product_id, old_stock, new_stock, changed_at)
        VALUES (NEW.product_id, OLD.stock_quantity, NEW.stock_quantity, NOW());
    END IF;
END $$
DELIMITER ;

select * from products;
update products set stock_quantity = 78 where product_id = 1;
select * from stock_audit;

-- =============================================
SHOW TRIGGERS;
SHOW CREATE TRIGGER trg_orders_after_insert_audit;
DROP TRIGGER IF EXISTS trg_orders_after_insert_audit;


SELECT TRIGGER_NAME, EVENT_MANIPULATION, ACTION_TIMING,
       EVENT_OBJECT_TABLE, ACTION_STATEMENT
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE();-- 
