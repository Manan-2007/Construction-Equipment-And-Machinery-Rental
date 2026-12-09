-- 9 T10: invalid FOREIGN KEY value (EXPECTED ERROR 1452)
USE construction_rental_db;
INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost)
VALUES (999, 1, 'CER-XXX-001', 'SERIAL-X-001', 2025, '2025-01-15', 100000);
