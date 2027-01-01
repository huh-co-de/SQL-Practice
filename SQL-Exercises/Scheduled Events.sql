-- Scheduled Events
SHOW VARIABLES LIKE 'event_scheduler';
SET GLOBAL event_scheduler = ON;
-- Example 1: one-time event in one minute
CREATE EVENT ev_demo_one_time
ON SCHEDULE AT CURRENT_TIMESTAMP + INTERVAL 1 MINUTE
DO
    INSERT INTO event_log (event_name, event_message, created_at)
    VALUES ('ev_demo_one_time', 'One-time event ran', NOW());
    
    select * from event_log;
    
-- Example 2: run every minute
CREATE EVENT ev_demo_every_minute
ON SCHEDULE EVERY 1 MINUTE
DO
    INSERT INTO event_log (event_name, event_message, created_at)
    VALUES ('ev_demo_every_minute', 'Recurring event ran', NOW());
    
--     Example 3: bounded schedule
CREATE EVENT ev_demo_limited_schedule
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
ENDS CURRENT_TIMESTAMP + INTERVAL 7 DAY
DO
    INSERT INTO event_log (event_name, event_message, created_at)
    VALUES ('ev_demo_limited_schedule', 'Daily task ran', NOW());
    select * from event_log;