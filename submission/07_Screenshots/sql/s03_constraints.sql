-- 7.3 Constraints defined: PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK
USE construction_rental_db;
SELECT constraint_type, COUNT(*) AS how_many
FROM information_schema.table_constraints
WHERE constraint_schema = 'construction_rental_db'
GROUP BY constraint_type
ORDER BY constraint_type;
