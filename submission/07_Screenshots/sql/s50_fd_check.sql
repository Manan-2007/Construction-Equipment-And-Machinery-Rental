-- 8 Functional dependency check on data: model_id -> agreed_daily_rate does NOT hold
USE construction_rental_db;
SELECT u.model_id, m.model_name, COUNT(DISTINCT bi.agreed_daily_rate) AS different_agreed_rates,
       GROUP_CONCAT(DISTINCT bi.agreed_daily_rate ORDER BY bi.agreed_daily_rate) AS rates_seen
FROM booking_items bi
JOIN equipment_units u  ON u.equipment_id = bi.equipment_id
JOIN equipment_models m ON m.model_id = u.model_id
GROUP BY u.model_id, m.model_name
HAVING COUNT(DISTINCT bi.agreed_daily_rate) > 1;
