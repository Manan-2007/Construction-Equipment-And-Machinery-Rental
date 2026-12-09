-- 7.16 Nested subqueries (IN): customers who rented an excavator
USE construction_rental_db;
SELECT customer_id, COALESCE(organisation_name, full_name) AS customer
FROM customers
WHERE customer_id IN (
    SELECT b.customer_id FROM bookings b
    JOIN booking_items bi ON bi.booking_id = b.booking_id
    WHERE b.booking_status <> 'CANCELLED'
      AND bi.equipment_id IN (
          SELECT u.equipment_id FROM equipment_units u
          JOIN equipment_models m ON m.model_id = u.model_id
          WHERE m.category_id = (SELECT category_id FROM equipment_categories
                                 WHERE category_name = 'Excavators')))
ORDER BY customer;
