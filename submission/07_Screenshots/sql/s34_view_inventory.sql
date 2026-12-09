-- 7.25 Business view: current state of every machine (derived, not stored)
USE construction_rental_db;
SELECT current_state, COUNT(*) AS units
FROM vw_equipment_inventory
GROUP BY current_state;
SELECT asset_tag, category_name, model_name, depot_name, current_state, next_reservation_start
FROM vw_equipment_inventory ORDER BY category_name, asset_tag;
