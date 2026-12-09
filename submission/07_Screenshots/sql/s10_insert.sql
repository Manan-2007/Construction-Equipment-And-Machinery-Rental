-- 7.6 INSERT a record (inside a transaction, then ROLLBACK)
USE construction_rental_db;
START TRANSACTION;
INSERT INTO customers (customer_type, full_name, organisation_name, phone, email, address_line, city, state, pincode)
VALUES ('COMPANY', 'Simran Kaur', 'Kaur Infra Projects', '+919988776655', 'simran@kaurinfra.in', 'Sector 115', 'Mohali', 'Punjab', '140307');
SELECT * FROM customers WHERE phone = '+919988776655';
ROLLBACK;
