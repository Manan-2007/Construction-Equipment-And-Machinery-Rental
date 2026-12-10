-- UC-7 Partial return on 25 Nov: the compactor comes back, the JCB stays out; a second return is refused (EXPECTED ERROR 1644)
USE construction_rental_db;
CALL sp_set_business_date('2026-11-25');
SET @item_compactor = (SELECT booking_item_id FROM booking_items WHERE booking_id = 27 AND equipment_id = 27);
CALL sp_return_equipment(@item_compactor, NULL, 'GOOD', 0, NULL, 4, @ret1);
CALL sp_return_equipment(@item_compactor, NULL, 'GOOD', 0, NULL, 4, @ret_dup);
