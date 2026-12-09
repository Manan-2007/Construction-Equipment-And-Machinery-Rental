-- 7.24 ALTER VIEW, SHOW which views are updatable, DROP VIEW
USE construction_rental_db;
ALTER VIEW vw_active_customers AS
SELECT customer_id, organisation_name, full_name AS contact_person, phone, city
FROM customers WHERE is_active = TRUE AND customer_type = 'COMPANY';
SELECT * FROM vw_active_customers;
SELECT table_name AS view_name, is_updatable FROM information_schema.views
WHERE table_schema = 'construction_rental_db' ORDER BY table_name;
DROP VIEW vw_active_customers;
