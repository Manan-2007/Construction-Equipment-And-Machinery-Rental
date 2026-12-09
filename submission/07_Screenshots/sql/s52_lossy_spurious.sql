-- 8 Lossy decomposition: spurious tuples for booking 4
USE construction_rental_db;
SELECT l1.booking_id, l2.equipment_id, agreed_daily_rate,
       IF(EXISTS (SELECT 1 FROM booking_items bi
                  WHERE bi.booking_id = l1.booking_id AND bi.equipment_id = l2.equipment_id),
          'real', 'SPURIOUS') AS tuple_type
FROM (SELECT DISTINCT booking_id, agreed_daily_rate FROM booking_items)   AS l1
JOIN (SELECT DISTINCT equipment_id, agreed_daily_rate FROM booking_items) AS l2 USING (agreed_daily_rate)
WHERE l1.booking_id = 4
ORDER BY tuple_type, l2.equipment_id;
