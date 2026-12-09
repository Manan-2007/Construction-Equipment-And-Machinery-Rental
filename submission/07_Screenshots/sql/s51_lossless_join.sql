-- 8 Lossless-join decomposition: joining the parts gives back exactly the 47 rows
USE construction_rental_db;
SELECT
 (SELECT COUNT(*) FROM booking_items bi JOIN bookings b ON b.booking_id = bi.booking_id
                  JOIN equipment_units u ON u.equipment_id = bi.equipment_id) AS original_rows,
 (SELECT COUNT(*)
  FROM (SELECT DISTINCT booking_id, equipment_id, agreed_daily_rate FROM booking_items) r3
  JOIN (SELECT DISTINCT booking_id, customer_id, start_date FROM bookings) r1 USING (booking_id)
  JOIN (SELECT DISTINCT equipment_id, model_id FROM equipment_units) r2 USING (equipment_id)) AS rows_after_rejoin,
 (SELECT COUNT(*)
  FROM (SELECT DISTINCT booking_id, agreed_daily_rate FROM booking_items) l1
  JOIN (SELECT DISTINCT equipment_id, agreed_daily_rate FROM booking_items) l2 USING (agreed_daily_rate)) AS rows_after_LOSSY_rejoin;
