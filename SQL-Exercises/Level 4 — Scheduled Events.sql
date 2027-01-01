
-- Level 4 — Scheduled Events
-- Create a one-time event that logs a message 2 minutes from now.
DROP EVENT IF EXISTS ev_demo_one_time;
SHOW VARIABLES LIKE 'event_scheduler';
SHOW EVENTS FROM retail_ops_practice;
select * from event_log;
create event ev_demo_one_time
on schedule at current_timestamp  + interval 2 minute
do 
	insert into event_log(event_name,event_message,created_at)
    values('ev_demo_one_time','one time event run',now());

-- =============================================================================
-- Create a heartbeat event every 5 minutes.
DROP EVENT IF EXISTS heartbeat;
create event heartbeat
on schedule every 5 minute
do 
	insert into event_log(event_name,event_message,created_at)
    values('heartbeat','run every 5 mintues',now());
    
-- ================================================================================
-- Create an event that runs daily and ends after 14 days.
DROP EVENT IF EXISTS daily_task_14days;
create event daily_task_14days
on schedule every 1 day
starts current_timestamp() + interval 1 day 
ends  current_timestamp() + interval 14 day 
do 
	insert into event_log(event_name,event_message,created_at)
    values('daily_task_14days','daily task',now());
    
-- =============================================================================
-- Create a daily event that deactivates zero-stock products.
select * from products;
DROP EVENT IF EXISTS deactivates_zero_stock_products;
create event deactivates_zero_stock_products
on schedule every 1 day
do
	update products
    set is_active = 0
    where stock_quantity = 0;

-- ============================================================================
-- Create a daily sales summary for yesterday.
DROP EVENT IF EXISTS daily_sales_summary;
select * from daily_sales_summary;
create event daily_summery
on schedule every 1 day
starts current_timestamp() + interval 1 day
do
	insert into daily_sales_summary(summary_date,order_count,sales_amount)
    select current_date() - interval 1 day,
    count(distinct o.order_id),
	COALESCE(SUM(oi.quantity * oi.unit_price), 0)
    from orders as o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE DATE(o.order_date) = CURRENT_DATE - INTERVAL 1 DAY
      AND o.order_status <> 'Cancelled';
    
-- ==============================================================================
-- Design a safe way to avoid duplicate daily summaries.
ALTER TABLE daily_sales_summary
ADD CONSTRAINT uq_summary_date UNIQUE (summary_date);

DELIMITER $$
CREATE EVENT daily_summary
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
DO
BEGIN

    INSERT IGNORE INTO daily_sales_summary
    (
        summary_date,
        order_count,
        sales_amount
    )
    SELECT
        CURRENT_DATE() - INTERVAL 1 DAY,
        COUNT(DISTINCT o.order_id),
        COALESCE(SUM(oi.quantity * oi.unit_price), 0)

    FROM orders AS o

    JOIN order_items AS oi
        ON oi.order_id = o.order_id

    WHERE DATE(o.order_date) = CURRENT_DATE() - INTERVAL 1 DAY
      AND o.order_status <> 'Cancelled';

END $$

DELIMITER ;