-- 7.24 A view with GROUP BY / aggregates cannot be updated (EXPECTED ERROR 1288)
USE construction_rental_db;
UPDATE vw_booking_financial_summary SET balance_due = 0 WHERE booking_id = 16;
