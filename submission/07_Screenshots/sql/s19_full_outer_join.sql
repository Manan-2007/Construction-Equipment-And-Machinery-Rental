-- 7.14 FULL OUTER JOIN equivalent = LEFT JOIN UNION RIGHT JOIN
USE construction_rental_db;
SELECT t.full_name AS technician, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
LEFT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id
UNION
SELECT t.full_name, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
RIGHT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id
ORDER BY technician, maintenance_id;
