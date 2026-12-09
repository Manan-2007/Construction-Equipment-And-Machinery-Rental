-- 7.22 CREATE VIEW (updatable, WITH CHECK OPTION) and SELECT from it
USE construction_rental_db;
CREATE VIEW vw_active_customers AS
SELECT customer_id, customer_type, full_name, organisation_name, phone, email,
       address_line, city, state, pincode, is_active
FROM customers
WHERE is_active = TRUE
WITH CHECK OPTION;
SELECT customer_id, full_name, organisation_name, city, is_active FROM vw_active_customers;
