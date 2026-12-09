-- 7.4 ALTER TABLE: ADD COLUMN, MODIFY, RENAME COLUMN, SET DEFAULT, ADD CHECK, ADD INDEX
USE construction_rental_db;
ALTER TABLE depots ADD COLUMN opening_date DATE NULL AFTER state;
ALTER TABLE depots ADD COLUMN yard_area_sqm INT NOT NULL DEFAULT 5000;
ALTER TABLE depots MODIFY COLUMN yard_area_sqm MEDIUMINT UNSIGNED NOT NULL DEFAULT 5000;
ALTER TABLE depots RENAME COLUMN yard_area_sqm TO yard_area_m2;
ALTER TABLE depots ALTER COLUMN opening_date SET DEFAULT '2020-01-01';
ALTER TABLE depots ADD CONSTRAINT chk_depots_area CHECK (yard_area_m2 BETWEEN 500 AND 200000);
ALTER TABLE depots ADD INDEX idx_depots_city (city);
UPDATE depots SET opening_date = '2018-04-01', yard_area_m2 = 12000 WHERE depot_id = 1;
SELECT depot_id, depot_name, city, opening_date, yard_area_m2 FROM depots;
