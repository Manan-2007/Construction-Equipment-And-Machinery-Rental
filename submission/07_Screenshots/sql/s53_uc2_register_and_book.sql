-- UC-2 Register a new customer and book a backhoe loader + a plate compactor in one transaction
USE construction_rental_db;
INSERT INTO customers (customer_type, full_name, organisation_name, phone, email, address_line, city, state, pincode, registration_date)
VALUES ('COMPANY', 'Mehar Singh Brar', 'Brar Constructions', '+919417012345', 'mehar@brarconstructions.in',
        'Near Bus Stand, Kharar Road', 'Kurali', 'Punjab', '140103', '2026-11-20');
SET @cust = LAST_INSERT_ID();
CALL sp_create_booking(@cust, 2, '2026-11-23', '2026-11-27', '7,27', 'Brar Residency, Kurali', @bk);
SELECT b.booking_id, c.organisation_name AS customer, u.asset_tag, CONCAT(m.manufacturer, ' ', m.model_name) AS machine,
       bi.agreed_daily_rate, b.start_date, b.expected_return_date, b.booking_status, sd.required_amount AS deposit, sd.deposit_status
FROM bookings b
JOIN customers c        ON c.customer_id  = b.customer_id
JOIN booking_items bi   ON bi.booking_id  = b.booking_id
JOIN equipment_units u  ON u.equipment_id = bi.equipment_id
JOIN equipment_models m ON m.model_id     = u.model_id
LEFT JOIN security_deposits sd ON sd.booking_id = b.booking_id
WHERE b.booking_id = @bk;
