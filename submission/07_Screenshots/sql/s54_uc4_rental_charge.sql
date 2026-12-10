-- UC-4 Rental charge of booking 27 = sum of agreed daily rates x inclusive rental days
USE construction_rental_db;
SELECT bi.booking_item_id, u.asset_tag, bi.agreed_daily_rate,
       fn_rental_days(b.start_date, b.expected_return_date) AS rental_days,
       bi.agreed_daily_rate * fn_rental_days(b.start_date, b.expected_return_date) AS item_charge,
       fn_booking_rental_charge(b.booking_id) AS booking_rental_charge
FROM bookings b
JOIN booking_items bi  ON bi.booking_id  = b.booking_id
JOIN equipment_units u ON u.equipment_id = bi.equipment_id
WHERE b.booking_id = 27;
