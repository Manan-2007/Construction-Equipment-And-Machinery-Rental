-- 7.8 SELECT with WHERE and ORDER BY
USE construction_rental_db;
SELECT customer_id, organisation_name, full_name AS contact_person, city
FROM customers
WHERE customer_type = 'COMPANY' AND state = 'Punjab' AND is_active = TRUE
ORDER BY organisation_name;
