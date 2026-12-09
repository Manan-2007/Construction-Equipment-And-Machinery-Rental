-- 7.17 Correlated subquery: bookings above that customer's own average
USE construction_rental_db;
SELECT b1.booking_id, b1.customer_id, f1.rental_charge
FROM bookings b1
JOIN vw_booking_financial_summary f1 ON f1.booking_id = b1.booking_id
WHERE b1.booking_status <> 'CANCELLED'
  AND f1.rental_charge > (SELECT AVG(f2.rental_charge)
                          FROM bookings b2
                          JOIN vw_booking_financial_summary f2 ON f2.booking_id = b2.booking_id
                          WHERE b2.customer_id = b1.customer_id
                            AND b2.booking_status <> 'CANCELLED')
ORDER BY b1.customer_id;
