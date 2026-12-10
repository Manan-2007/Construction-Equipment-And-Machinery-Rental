-- 7.12 Indexes of bookings and booking_items: PRIMARY (clustered), UNIQUE, foreign-key and composite secondary indexes
USE construction_rental_db;
SELECT table_name, index_name, seq_in_index, column_name, non_unique
FROM information_schema.statistics
WHERE table_schema = 'construction_rental_db' AND table_name IN ('bookings', 'booking_items')
ORDER BY table_name, index_name, seq_in_index;
