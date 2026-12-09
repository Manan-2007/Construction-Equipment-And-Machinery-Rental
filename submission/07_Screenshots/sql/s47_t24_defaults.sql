-- 9 T24-T25: DEFAULT values filled in automatically (transaction, then ROLLBACK)
USE construction_rental_db;
START TRANSACTION;
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Default Check', '+919000055555', 'Sector 5', 'Mohali', 'Punjab', '160059');
INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost)
VALUES (17, 1, 'CER-CMP-004', 'WNVP1550-DEFAULTS', 2026, '2026-11-01', 99000);
SELECT c.full_name, c.registration_date, c.is_active, u.asset_tag, u.condition_rating, u.lifecycle_status, u.retired_date
FROM customers c, equipment_units u
WHERE c.phone = '+919000055555' AND u.asset_tag = 'CER-CMP-004';
ROLLBACK;
