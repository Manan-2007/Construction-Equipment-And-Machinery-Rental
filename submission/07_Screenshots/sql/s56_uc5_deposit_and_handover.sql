-- UC-5 Collect the deposit, then hand the machines over (RESERVED -> ACTIVE)
USE construction_rental_db;
CALL sp_collect_deposit(27);
CALL sp_start_rental(27);
SELECT b.booking_id, b.booking_status, sd.required_amount, sd.collected_amount, sd.collected_date, sd.deposit_status
FROM bookings b JOIN security_deposits sd ON sd.booking_id = b.booking_id
WHERE b.booking_id = 27;
