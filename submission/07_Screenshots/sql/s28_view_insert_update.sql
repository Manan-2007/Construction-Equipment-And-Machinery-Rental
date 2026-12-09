-- 7.23 INSERT and UPDATE through the view (transaction, then ROLLBACK)
USE construction_rental_db;
START TRANSACTION;
INSERT INTO vw_active_customers (customer_type, full_name, organisation_name, phone, email,
                                 address_line, city, state, pincode, is_active)
VALUES ('COMPANY', 'Simran Gill', 'Gill Steel Structures', '+919988001122', 'simran@gillsteel.in',
        'Industrial Area Phase 8', 'Mohali', 'Punjab', '160071', TRUE);
UPDATE vw_active_customers SET city = 'Kharar', pincode = '140301' WHERE phone = '+919988001122';
SELECT c.customer_id, c.full_name, c.city, c.pincode, c.registration_date
FROM customers c WHERE c.phone = '+919988001122';
ROLLBACK;
