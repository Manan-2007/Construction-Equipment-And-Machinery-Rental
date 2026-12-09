-- 7.7 UPDATE operation (inside a transaction, then ROLLBACK)
USE construction_rental_db;
START TRANSACTION;
UPDATE customers SET email = 'arjun.verma@outlook.com', city = 'Kharar' WHERE customer_id = 17;
SELECT customer_id, full_name, email, city FROM customers WHERE customer_id = 17;
ROLLBACK;
