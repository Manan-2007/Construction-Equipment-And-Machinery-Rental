-- UC-11 Service for the returned JCB on 30 Nov (allowed); service for CER-EXC-006 during its booking (EXPECTED ERROR 1644)
USE construction_rental_db;
CALL sp_schedule_maintenance(7, 'PREVENTIVE', '2026-11-30', '2026-11-30', 5, 'Post-rental service', @m1);
CALL sp_schedule_maintenance(29, 'PREVENTIVE', '2026-12-05', '2026-12-06', 5, 'Mid-rental service', @m2);
