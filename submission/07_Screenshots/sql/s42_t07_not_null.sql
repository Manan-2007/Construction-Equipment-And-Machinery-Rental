-- 9 T07: NULL in a NOT NULL column (EXPECTED ERROR 1048)
USE construction_rental_db;
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', NULL, '+919000011111', 'Sector 5', 'Mohali', 'Punjab', '160059');
