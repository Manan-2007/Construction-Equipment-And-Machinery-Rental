-- UC-14 SAVEPOINT: keep the deposit collection, undo only the payment, then undo everything
USE construction_rental_db;
START TRANSACTION;
UPDATE security_deposits SET collected_amount = required_amount, collected_date = '2026-11-20', deposit_status = 'HELD'
WHERE booking_id = 23;
SAVEPOINT deposit_collected;
INSERT INTO payments (booking_id, amount, payment_date, payment_method, payment_type, payment_status, reference_no)
VALUES (23, 5000.00, '2026-11-20', 'UPI', 'ADVANCE', 'COMPLETED', 'UPI-TXN-DEMO-0023B');
SELECT deposit_status, payments_received INTO @dep1, @paid1 FROM vw_booking_financial_summary WHERE booking_id = 23;
ROLLBACK TO SAVEPOINT deposit_collected;
SELECT deposit_status, payments_received INTO @dep2, @paid2 FROM vw_booking_financial_summary WHERE booking_id = 23;
ROLLBACK;
SELECT deposit_status INTO @dep3 FROM security_deposits WHERE booking_id = 23;
SELECT @dep1 AS deposit_1, @paid1 AS paid_1,      -- after UPDATE + INSERT
       @dep2 AS deposit_2, @paid2 AS paid_2,      -- after ROLLBACK TO SAVEPOINT
       @dep3 AS deposit_3;                        -- after ROLLBACK
