-- UC-10 Cancel reserved booking 24; cancelling the completed booking 27 is refused (EXPECTED ERROR 1644)
USE construction_rental_db;
CALL sp_cancel_booking(24, 'Customer postponed the project');
CALL sp_cancel_booking(27, 'Change of plan');
