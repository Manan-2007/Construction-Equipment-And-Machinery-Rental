-- 9 T33: DELETE a parent row that has children - ON DELETE RESTRICT (EXPECTED ERROR 1451)
USE construction_rental_db;
DELETE FROM customers WHERE customer_id = 1;
