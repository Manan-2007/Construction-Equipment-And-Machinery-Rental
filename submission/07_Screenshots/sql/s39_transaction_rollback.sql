-- 7.28 Transaction: a wrong UPDATE is undone with ROLLBACK
USE construction_rental_db;
START TRANSACTION;
UPDATE equipment_models SET daily_rate = daily_rate * 2 WHERE model_id > 0;
SELECT model_name, daily_rate AS rate_inside_transaction FROM equipment_models WHERE model_id IN (1, 4);
ROLLBACK;
SELECT model_name, daily_rate AS rate_after_rollback FROM equipment_models WHERE model_id IN (1, 4);
