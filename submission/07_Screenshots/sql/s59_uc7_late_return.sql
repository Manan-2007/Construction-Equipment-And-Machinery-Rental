-- UC-7 Late return: the JCB due on 27 Nov comes back on 29 Nov (late fee = 2 x 5,500 x 1.5)
USE construction_rental_db;
CALL sp_set_business_date('2026-11-29');
SET @item_jcb = (SELECT booking_item_id FROM booking_items WHERE booking_id = 27 AND equipment_id = 7);
CALL sp_return_equipment(@item_jcb, NULL, 'GOOD', 0, NULL, 5, @ret2);
