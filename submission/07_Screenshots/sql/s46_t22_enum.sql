-- 9 T22: value outside the ENUM list (EXPECTED ERROR 1265)
USE construction_rental_db;
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('NGO', 'Helping Hands', '+919000033333', 'Sector 5', 'Mohali', 'Punjab', '160059');
