-- 7.7 DELETE operation (customer with no bookings; inside a transaction, then ROLLBACK)
USE construction_rental_db;
START TRANSACTION;
SELECT COUNT(*) AS customers_before FROM customers;
DELETE FROM customers WHERE customer_id = 14;
SELECT COUNT(*) AS customers_after_delete FROM customers;
ROLLBACK;
