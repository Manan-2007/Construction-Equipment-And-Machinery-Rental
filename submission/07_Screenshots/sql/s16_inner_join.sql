-- 7.11 INNER JOIN (bookings with customer and staff names)
USE construction_rental_db;
SELECT b.booking_id, COALESCE(c.organisation_name, c.full_name) AS customer,
       s.full_name AS booked_by, b.start_date, b.expected_return_date, b.booking_status
FROM bookings b
INNER JOIN customers c ON c.customer_id = b.customer_id
INNER JOIN staff     s ON s.staff_id    = b.created_by_staff_id
ORDER BY b.booking_id;
