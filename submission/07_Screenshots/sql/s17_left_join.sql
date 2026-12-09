-- 7.12 LEFT JOIN (every category, even with no models)
USE construction_rental_db;
SELECT c.category_name, COUNT(m.model_id) AS models
FROM equipment_categories c
LEFT JOIN equipment_models m ON m.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY models DESC, c.category_name;
