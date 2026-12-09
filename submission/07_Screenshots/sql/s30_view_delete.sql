-- 7.23 DELETE through the view (transaction, then ROLLBACK)
USE construction_rental_db;
START TRANSACTION;
DELETE FROM vw_active_customers WHERE customer_id = 14;
SELECT COUNT(*) AS customer_14_rows_left FROM customers WHERE customer_id = 14;
ROLLBACK;
