-- UC-5 Hand-over on 23 Nov before the security deposit is paid (EXPECTED ERROR 1644)
USE construction_rental_db;
CALL sp_set_business_date('2026-11-23');
CALL sp_start_rental(27);
