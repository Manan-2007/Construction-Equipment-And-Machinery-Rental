-- 7.19 UNION: one phone directory of customers and staff
USE construction_rental_db;
SELECT COALESCE(organisation_name, full_name) AS name, phone, 'CUSTOMER' AS contact_type FROM customers
UNION
SELECT full_name, phone, CONCAT('STAFF - ', staff_role) FROM staff
ORDER BY contact_type, name;
