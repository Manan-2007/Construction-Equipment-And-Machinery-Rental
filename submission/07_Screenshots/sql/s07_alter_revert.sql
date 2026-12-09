-- 7.4 ALTER TABLE ... DROP CHECK, DROP INDEX, DROP COLUMN (structure restored)
USE construction_rental_db;
ALTER TABLE depots
    DROP CHECK chk_depots_area,
    DROP INDEX idx_depots_city,
    DROP COLUMN opening_date,
    DROP COLUMN yard_area_m2;
DESCRIBE depots;
