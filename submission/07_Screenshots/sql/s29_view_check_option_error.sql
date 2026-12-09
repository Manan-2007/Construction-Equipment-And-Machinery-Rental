-- 7.23 WITH CHECK OPTION blocks an update that would hide the row (EXPECTED ERROR 1369)
USE construction_rental_db;
UPDATE vw_active_customers SET is_active = FALSE WHERE customer_id = 1;
