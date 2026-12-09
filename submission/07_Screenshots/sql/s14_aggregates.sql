-- 7.9 Aggregate functions COUNT, SUM, AVG, MIN, MAX
USE construction_rental_db;
SELECT COUNT(*)              AS completed_payments,
       SUM(amount)           AS total_received,
       ROUND(AVG(amount), 2) AS average_payment,
       MIN(amount)           AS smallest_payment,
       MAX(amount)           AS largest_payment
FROM payments
WHERE payment_status = 'COMPLETED';
