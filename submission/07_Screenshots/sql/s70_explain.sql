-- 7.12 EXPLAIN of the most frequent query ("is machine 7 busy?"): key = idx_items_equipment_booking (type ref)
USE construction_rental_db;
EXPLAIN FORMAT=TRADITIONAL
SELECT COUNT(*)
FROM booking_items bi
JOIN bookings b ON b.booking_id = bi.booking_id
LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
WHERE bi.equipment_id = 7
  AND b.booking_status IN ('RESERVED','ACTIVE','COMPLETED')
  AND b.start_date <= '2026-11-27'
  AND COALESCE(r.return_date, b.expected_return_date) >= '2026-11-23';
