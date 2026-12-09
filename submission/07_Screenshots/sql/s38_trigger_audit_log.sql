-- 7.27 AFTER INSERT / AFTER UPDATE triggers write the audit log automatically
USE construction_rental_db;
SELECT log_id, booking_id, old_status, new_status, changed_at, changed_by
FROM booking_status_log
ORDER BY log_id DESC
LIMIT 6;
