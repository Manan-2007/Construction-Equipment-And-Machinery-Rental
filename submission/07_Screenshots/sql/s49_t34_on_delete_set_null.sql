-- 9 T34: ON DELETE SET NULL - deleting a technician (ROLLBACK after)
USE construction_rental_db;
START TRANSACTION;
INSERT INTO staff (staff_id, full_name, staff_role, phone, email, hire_date, manager_id)
VALUES (90, 'Temp Technician', 'TECHNICIAN', '+919000066666', 'temp.tech@cer-rentals.in', '2026-11-01', 4),
       (91, 'Temp Helper', 'TECHNICIAN', '+919000077777', 'temp.helper@cer-rentals.in', '2026-11-01', 90);
UPDATE maintenance_records SET technician_staff_id = 90 WHERE maintenance_id = 13;
DELETE FROM staff WHERE staff_id = 90;
SELECT (SELECT manager_id FROM staff WHERE staff_id = 91) AS helper_manager_now,
       (SELECT technician_staff_id FROM maintenance_records WHERE maintenance_id = 13) AS job_13_technician_now;
ROLLBACK;
