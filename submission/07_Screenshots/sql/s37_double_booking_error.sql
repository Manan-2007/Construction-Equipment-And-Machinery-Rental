-- 7.27 Trigger + procedure: the same machine cannot be double-booked (EXPECTED ERROR 1644)
USE construction_rental_db;
CALL sp_create_booking(4, 3, '2026-11-25', '2026-11-26', '7', 'Panchkula', @second_booking);
