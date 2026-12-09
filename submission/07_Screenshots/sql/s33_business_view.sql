-- 7.25 Business view: financial summary of every booking
USE construction_rental_db;
SELECT booking_id, customer_name, booking_status, rental_charge, late_charges, damage_charges,
       total_charges, amount_received, balance_due, deposit_status
FROM vw_booking_financial_summary;
