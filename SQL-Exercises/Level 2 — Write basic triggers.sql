
-- Level 2 — Write basic triggers
-- BEFORE INSERT: trim product names.
delimiter $$
create trigger tri_trim_product_name
before insert on products
for each row
begin
	set new.product_name = trim(new.product_name);
end $$

delimiter ;

DROP TRIGGER IF EXISTS tri_trim_product_name;
select * from products;
INSERT INTO products (product_name,category,unit_price,stock_quantity,reorder_level,discount_percent,is_active) VALUES
('    Wired Keyboard   ','Electronics',799,45,10,5,1);

-- =========================================================================
-- BEFORE INSERT: set missing order status to Pending.
select * from orders;
select * from customers;

delimiter $$
create trigger trg_miss_order_pending
before insert on orders
for each row 
begin
    if new.order_status is null or trim(new.order_status) = '' 
		then 
			set new.order_status = 'Pending';
    end if;
    end $$ 
    delimiter ;
    
INSERT INTO orders (customer_id,order_date,order_status,payment_method,shipping_region) VALUES
(26,'2024-01-05 10:15:00',' ','UPI','North');
show triggers;
DROP TRIGGER IF EXISTS trg_miss_order_pending;

-- ====================================================================
-- BEFORE UPDATE: refresh products.updated_at.
select * from products;
delimiter $$
create trigger trg_refresh_product
before update on  products
for each row
begin
		set new.updated_at = now();
    end $$
delimiter ;

update products set product_name = 'wireless keyboard' where product_id = 29;
DROP TRIGGER IF EXISTS trg_refresh_product ;

-- ================================================================
-- AFTER INSERT: log a new order.
select * from orders;
select * from order_audit;
delimiter $$
create trigger trg_log_new_order
after insert on orders
for each row
begin
    insert into order_audit(order_id,action_type,action_note,action_time)
    values(new.order_id,'inserted','order created',now());
end $$
delimiter ;
INSERT INTO orders (customer_id,order_date,order_status,payment_method,shipping_region) VALUES
(26,'2024-01-05 10:15:00','Pending','UPI','North');
DROP TRIGGER IF EXISTS trg_log_new_order;

-- ==================================================================================
-- AFTER DELETE: archive customer details.
select * from customer_archive;
delimiter $$
create trigger trg_archive_cust_details
after delete on customers
for each row
begin 
	insert into customer_archive(customer_id,customer_name,email,phone,archived_at)
    values(old.customer_id,old.customer_name,old.email,old.phone,now());
end $$
delimiter ;

delete from order_items
where order_id in (
select order_id
from orders where customer_id = 3);
DELETE FROM orders
WHERE customer_id = 3;
delete from customers where customer_id = 3;
select * from customers;
DROP TRIGGER IF EXISTS trg_archive_cust_details;

-- ======================================================================

-- BEFORE INSERT: reject negative price using SIGNAL.
select * from products;
DROP TRIGGER IF EXISTS trg_reject_negative_price;
delimiter $$
create trigger trg_reject_negative_price
before insert on products
for each row
begin 
    if new.unit_price < 0 
		then 
			signal sqlstate '45000'
			SET MESSAGE_TEXT = 'please! enter valid unit price';
	end if;
end $$
delimiter ;
INSERT INTO products
(product_name, category, unit_price, stock_quantity,
 reorder_level, discount_percent, is_active)
VALUES
('Gaming Mouse', 'Electronics', -500, 20, 5, 10, 1);

-- ========================================================================
-- AFTER UPDATE: log only stock changes.
select * from stock_audit;
select * from products;
delimiter $$
create trigger trg_log_stock_changes
after update on products
for each row
begin 
	IF OLD.stock_quantity <> NEW.stock_quantity THEN
    INSERT INTO stock_audit
    (product_id, old_stock, new_stock, changed_at)
    VALUES
    (NEW.product_id, OLD.stock_quantity, NEW.stock_quantity, NOW());
END IF;
end $$
delimiter ;
update products set stock_quantity = 100 where product_id = 1;
DROP TRIGGER IF EXISTS trg_log_stock_changes;

-- =====================================================================================
-- AFTER UPDATE: log only order status changes.
select * from order_audit;
select * from orders;
DROP TRIGGER IF EXISTS trg_order_status_change;
delimiter $$
create trigger trg_order_status_change
after update on orders
for each row
begin
 if not(old.order_status <=> new.order_status) 
	then
		insert into order_audit(order_id,action_type,action_note,action_time)
        values(new.order_id,'status updated',concat('status changed from ', old.order_status,' ','to',' ',new.order_status),now());
        end if;
end $$
delimiter ;
update orders set order_status = 'Delivered' where order_id = 5;


-- ===================================================================
-- BEFORE INSERT: lowercase customer email.
select * from customers;
delimiter $$
create trigger trg_lower_cust_email
before insert on customers
for each row
begin
	set new.email = lower(new.email);
end $$
delimiter ;

INSERT INTO customers (customer_name,email,phone,region,signup_date,customer_segment) VALUES
('Aarav Sharma','Aarav.sHaRma@eXample.com','9810000001','North','2023-01-15','Regular');

DROP TRIGGER IF EXISTS trg_lower_cust_email;


-- =========================================================================
-- BEFORE INSERT: reject order item quantity <= 0.
select * from products;
DROP TRIGGER IF EXISTS trg_reject_negative_quantity;
delimiter $$
create trigger trg_reject_negative_quantity
before insert on products
for each row
begin 
    if new. stock_quantity <= 0
		then 
			signal sqlstate '45000'
			set message_text = 'please! enter valid quantity';
    end if;
end $$
delimiter ;
INSERT INTO products
(product_name, category, unit_price, stock_quantity,
 reorder_level, discount_percent, is_active)
VALUES
('Gaming Mouse2.0', 'Electronics', 500, -20, 5, 10, 1);
show triggers;