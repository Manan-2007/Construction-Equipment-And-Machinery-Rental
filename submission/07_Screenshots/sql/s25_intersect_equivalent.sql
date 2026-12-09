-- 7.20 INTERSECT equivalent (IN): machines rented AND maintained in 2026
USE construction_rental_db;
SELECT DISTINCT bi.equipment_id
FROM booking_items bi
JOIN bookings b ON b.booking_id = bi.booking_id
WHERE YEAR(b.start_date) = 2026 AND b.booking_status <> 'CANCELLED'
  AND bi.equipment_id IN (SELECT mr.equipment_id FROM maintenance_records mr
                          WHERE YEAR(mr.scheduled_start) = 2026
                            AND mr.maintenance_status <> 'CANCELLED')
ORDER BY bi.equipment_id;
