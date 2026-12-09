-- 9 T16: CHECK constraint with an invalid value (EXPECTED ERROR 3819)
USE construction_rental_db;
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Bad Phone', '98765', 'Sector 5', 'Mohali', 'Punjab', '160059');
