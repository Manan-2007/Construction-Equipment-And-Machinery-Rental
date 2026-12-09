-- 7.6 Meaningful sample records inserted (row counts per table)
USE construction_rental_db;
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'equipment_categories', COUNT(*) FROM equipment_categories
UNION ALL SELECT 'equipment_models', COUNT(*) FROM equipment_models
UNION ALL SELECT 'equipment_units', COUNT(*) FROM equipment_units
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'booking_items', COUNT(*) FROM booking_items
UNION ALL SELECT 'security_deposits', COUNT(*) FROM security_deposits
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'equipment_returns', COUNT(*) FROM equipment_returns
UNION ALL SELECT 'maintenance_records', COUNT(*) FROM maintenance_records;
