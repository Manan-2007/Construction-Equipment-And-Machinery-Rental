-- 7.18 EXISTS / NOT EXISTS: customers who have never booked
USE construction_rental_db;
SELECT c.customer_id, COALESCE(c.organisation_name, c.full_name) AS customer, c.registration_date
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM bookings b WHERE b.customer_id = c.customer_id);
