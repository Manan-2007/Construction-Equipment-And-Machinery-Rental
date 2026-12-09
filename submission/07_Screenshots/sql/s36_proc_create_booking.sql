-- 7.26 Stored procedure: create a booking for two machines (one atomic transaction)
USE construction_rental_db;
CALL sp_create_booking(17, 2, '2026-11-23', '2026-11-27', '7,27', 'Plot 5, Sector 88, Mohali', @new_booking);
SELECT @new_booking AS new_booking_id;
