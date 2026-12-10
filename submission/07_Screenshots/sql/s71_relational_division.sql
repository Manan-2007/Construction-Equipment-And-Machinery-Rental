-- 7.11 Relational division: categories that have an ACTIVE machine at EVERY depot
--      pi(category_id, depot_id)(units JOIN models)  /  pi(depot_id)(depots)
USE construction_rental_db;
SELECT c.category_id, c.category_name
FROM equipment_categories c
WHERE NOT EXISTS (
    SELECT 1 FROM depots d
    WHERE NOT EXISTS (
        SELECT 1
        FROM equipment_units u JOIN equipment_models m ON m.model_id = u.model_id
        WHERE m.category_id = c.category_id AND u.depot_id = d.depot_id
          AND u.lifecycle_status = 'ACTIVE'))
ORDER BY c.category_id;
