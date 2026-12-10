-- UC-13 Session B: agent Gurpreet books the SAME machine for 27-30 Nov at the same moment
USE construction_rental_db;
SELECT CONNECTION_ID() AS session_b;
CALL sp_create_booking(10, 3, '2026-11-27', '2026-11-30', '7', 'Session B: Zirakpur site', @b);
