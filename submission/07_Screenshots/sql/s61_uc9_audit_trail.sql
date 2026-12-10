-- UC-9 Audit trail of booking 27: every row was written by the AFTER INSERT / AFTER UPDATE triggers
USE construction_rental_db;
SELECT log_id, booking_id, old_status, new_status, changed_at, changed_by
FROM booking_status_log
WHERE booking_id = 27
ORDER BY log_id;
