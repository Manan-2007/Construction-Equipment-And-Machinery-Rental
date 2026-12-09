-- 9 T03: duplicate value in a UNIQUE column (EXPECTED ERROR 1062)
USE construction_rental_db;
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Copy Of Gill', '+919876501001', 'Sector 70', 'Mohali', 'Punjab', '160071');
