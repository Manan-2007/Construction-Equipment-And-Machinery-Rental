-- 7.4 The CHECK constraint added with ALTER TABLE rejects a bad value (EXPECTED ERROR 3819)
USE construction_rental_db;
UPDATE depots SET yard_area_m2 = 10 WHERE depot_id = 2;
