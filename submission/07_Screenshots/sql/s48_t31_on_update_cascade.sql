-- 9 T31: ON UPDATE CASCADE - changing a depot key updates its machines (ROLLBACK after)
USE construction_rental_db;
START TRANSACTION;
UPDATE depots SET depot_id = 30 WHERE depot_id = 3;
SELECT depot_id, COUNT(*) AS units FROM equipment_units GROUP BY depot_id ORDER BY depot_id;
ROLLBACK;
