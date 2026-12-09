-- 7.13 RIGHT JOIN (every machine with its number of bookings)
USE construction_rental_db;
SELECT u.asset_tag, COUNT(bi.booking_item_id) AS times_booked
FROM booking_items bi
RIGHT JOIN equipment_units u ON u.equipment_id = bi.equipment_id
GROUP BY u.equipment_id, u.asset_tag
ORDER BY times_booked, u.asset_tag;
