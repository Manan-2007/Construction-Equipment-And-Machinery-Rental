-- UC-13 Session A (mysql command-line client): agent Neha books CER-BHL-002 (unit 7) for 26-28 Nov
USE construction_rental_db;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date, expected_return_date, booking_status, site_address)
VALUES (4, 2, '2026-11-20', '2026-11-26', '2026-11-28', 'RESERVED', 'Session A: Panchkula site');
INSERT INTO booking_items (booking_id, equipment_id, agreed_daily_rate) VALUES (LAST_INSERT_ID(), 7, 5500);
SELECT CONNECTION_ID() AS session_a, LAST_INSERT_ID() AS booking_item_id, CURTIME(3) AS lock_taken_at;
SELECT SLEEP(20) AS holding_lock_20_s;
COMMIT;
SELECT CURTIME(3) AS committed_at;
