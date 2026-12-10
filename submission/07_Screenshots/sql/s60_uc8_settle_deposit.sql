-- UC-8 Customer pays the rent balance; the deposit covers the late fee and the rest is refunded
USE construction_rental_db;
CALL sp_record_payment(27, 22000, 'UPI', 'BALANCE', 'UPI-DEMO-BAL-27', @pay3);
CALL sp_settle_deposit(27);
SELECT f.booking_id, f.booking_status, f.rental_charge, f.late_charges, f.total_charges, f.payments_received,
       f.deposit_retained, sd.refunded_amount AS deposit_refunded, f.balance_due, f.deposit_status
FROM vw_booking_financial_summary f JOIN security_deposits sd ON sd.booking_id = f.booking_id
WHERE f.booking_id = 27;
