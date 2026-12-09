-- 7.15 SELF JOIN (staff and their managers)
USE construction_rental_db;
SELECT e.staff_id, e.full_name AS employee, e.staff_role, m.full_name AS reports_to
FROM staff e
LEFT JOIN staff m ON m.staff_id = e.manager_id
ORDER BY e.staff_id;
