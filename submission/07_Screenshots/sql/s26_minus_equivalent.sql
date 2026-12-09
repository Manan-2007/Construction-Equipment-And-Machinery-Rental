-- 7.21 MINUS equivalent (NOT IN): active machines never booked
USE construction_rental_db;
SELECT equipment_id
FROM equipment_units
WHERE lifecycle_status = 'ACTIVE'
  AND equipment_id NOT IN (SELECT equipment_id FROM booking_items)
ORDER BY equipment_id;
