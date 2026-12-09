-- 7.26 Stored procedure: machines free for 23-27 Nov 2026 (backhoe loaders)
USE construction_rental_db;
CALL sp_check_availability('2026-11-23', '2026-11-27', 2);
