-- UC-6 Advance payment of Rs 10,000; then an overpayment attempt of Rs 50,000 (EXPECTED ERROR 1644)
USE construction_rental_db;
CALL sp_record_payment(27, 10000, 'UPI', 'ADVANCE', 'UPI-DEMO-27', @pay1);
CALL sp_record_payment(27, 50000, 'CASH', 'BALANCE', NULL, @pay2);
