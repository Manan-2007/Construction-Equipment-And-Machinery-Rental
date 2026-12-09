-- 7.10 GROUP BY and HAVING
USE construction_rental_db;
SELECT model_id, COUNT(*) AS units_owned, SUM(purchase_cost) AS total_investment
FROM equipment_units
GROUP BY model_id
HAVING SUM(purchase_cost) > 10000000
ORDER BY total_investment DESC;
