-- =====================================================================
--  File   : 15_normalization_demo.sql
--  Purpose: Normalization evidence on the REAL data:
--             N1  check that functional dependencies hold (and one that does not)
--             N2  rebuild the old flat (1NF) rental relation and show its redundancy
--             N3  LOSSLESS decomposition: joining the decomposed tables gives back
--                 exactly the original rows
--             N4  LOSSY decomposition: splitting on a non-key attribute creates
--                 spurious (fake) rows
--  Read-only: only SELECT statements. Theory: docs/03_NORMALIZATION.md
--  Syllabus: Lectures 26-32 (FDs, decomposition, lossless join, 1NF-BCNF)
-- =====================================================================

USE construction_rental_db;

-- =====================================================================
-- N1. Testing functional dependencies on data
--     X -> Y holds in the data if no X value appears with two different Y values,
--     i.e. this query returns NO rows:
--        SELECT X FROM r GROUP BY X HAVING COUNT(DISTINCT Y) > 1;
-- =====================================================================

-- N1a. booking_id -> customer_id   (EXPECTED: empty result = FD holds)
SELECT booking_id, COUNT(DISTINCT customer_id) AS different_customers
FROM bookings
GROUP BY booking_id
HAVING COUNT(DISTINCT customer_id) > 1;

-- N1b. equipment_id -> model_id   (EXPECTED: empty result = FD holds)
SELECT equipment_id, COUNT(DISTINCT model_id) AS different_models
FROM equipment_units
GROUP BY equipment_id
HAVING COUNT(DISTINCT model_id) > 1;

-- N1c. (manufacturer, model_name) -> daily_rate   (EXPECTED: empty result = FD holds)
SELECT manufacturer, model_name, COUNT(DISTINCT daily_rate) AS different_rates
FROM equipment_models
GROUP BY manufacturer, model_name
HAVING COUNT(DISTINCT daily_rate) > 1;

-- N1d. (booking_id, equipment_id) -> agreed_daily_rate   (EXPECTED: empty result = FD holds)
SELECT booking_id, equipment_id, COUNT(DISTINCT agreed_daily_rate) AS different_rates
FROM booking_items
GROUP BY booking_id, equipment_id
HAVING COUNT(DISTINCT agreed_daily_rate) > 1;

-- N1e. model_id -> agreed_daily_rate does NOT hold
--      EXPECTED: rows returned (CAT 320 was rented at 14,000 and 15,000; the BEML dozer at
--      16,000 and 15,000). This is why the agreed rate is stored per booking item and is
--      NOT a redundant copy of the model's list price.
SELECT u.model_id, m.model_name, COUNT(DISTINCT bi.agreed_daily_rate) AS different_agreed_rates,
       GROUP_CONCAT(DISTINCT bi.agreed_daily_rate ORDER BY bi.agreed_daily_rate) AS rates_seen
FROM booking_items bi
JOIN equipment_units u  ON u.equipment_id = bi.equipment_id
JOIN equipment_models m ON m.model_id = u.model_id
GROUP BY u.model_id, m.model_name
HAVING COUNT(DISTINCT bi.agreed_daily_rate) > 1;

-- =====================================================================
-- N2. The old flat rental relation (1NF, one row per machine per booking)
--     rebuilt by joining the normalised tables
-- =====================================================================

-- N2a. The flat relation (47 rows)
SELECT b.booking_id, bi.equipment_id, c.full_name AS customer, c.phone AS customer_phone,
       c.city AS customer_city, b.start_date, b.expected_return_date,
       u.asset_tag, m.manufacturer, m.model_name, cat.category_name,
       m.daily_rate AS list_rate, bi.agreed_daily_rate
FROM booking_items bi
JOIN bookings b              ON b.booking_id    = bi.booking_id
JOIN customers c             ON c.customer_id   = b.customer_id
JOIN equipment_units u       ON u.equipment_id  = bi.equipment_id
JOIN equipment_models m      ON m.model_id      = u.model_id
JOIN equipment_categories cat ON cat.category_id = m.category_id
ORDER BY b.booking_id, bi.equipment_id;

-- N2b. Redundancy in that flat relation: how often the same fact would be stored
--      EXPECTED: Gill Infrastructure's phone 7 copies, CAT 320 list price 7 copies,
--                Excavators description 10 copies (in the normalised schema: 1 copy each)
SELECT 'customer phone of Gill Infrastructure' AS repeated_fact, COUNT(*) AS copies_in_flat_relation
FROM booking_items bi JOIN bookings b ON b.booking_id = bi.booking_id
WHERE b.customer_id = 1
UNION ALL
SELECT 'list price of CAT 320', COUNT(*)
FROM booking_items bi JOIN equipment_units u ON u.equipment_id = bi.equipment_id
WHERE u.model_id = 1
UNION ALL
SELECT 'description of category Excavators', COUNT(*)
FROM booking_items bi JOIN equipment_units u ON u.equipment_id = bi.equipment_id
JOIN equipment_models m ON m.model_id = u.model_id
WHERE m.category_id = 1;

-- =====================================================================
-- N3. LOSSLESS-JOIN decomposition
--     FLAT(booking_id, equipment_id, customer_id, start_date, model_id, agreed_rate)
--     is decomposed into
--        R1(booking_id, customer_id, start_date)            key: booking_id
--        R2(equipment_id, model_id)                         key: equipment_id
--        R3(booking_id, equipment_id, agreed_rate)          key: (booking_id, equipment_id)
--     Test: the common attribute of every join is a KEY of one side, so the
--     natural join R3 |X| R1 |X| R2 must give back exactly the original rows.
-- =====================================================================

-- N3a. Rows in the original flat relation (EXPECTED: 47)
SELECT COUNT(*) AS original_rows
FROM booking_items bi
JOIN bookings b        ON b.booking_id   = bi.booking_id
JOIN equipment_units u ON u.equipment_id = bi.equipment_id;

-- N3b. Join of the three projections (EXPECTED: 47 - no row lost, no row added)
SELECT COUNT(*) AS rows_after_rejoin
FROM (SELECT DISTINCT booking_id, equipment_id, agreed_daily_rate FROM booking_items) AS r3
JOIN (SELECT DISTINCT booking_id, customer_id, start_date FROM bookings)            AS r1 USING (booking_id)
JOIN (SELECT DISTINCT equipment_id, model_id FROM equipment_units)                  AS r2 USING (equipment_id);

-- N3c. Row-by-row comparison (MINUS equivalent in both directions).
--      EXPECTED: 0 and 0 -> the rejoined relation is IDENTICAL to the original
SELECT
 (SELECT COUNT(*)
  FROM (SELECT bi.booking_id, bi.equipment_id, b.customer_id, b.start_date, u.model_id, bi.agreed_daily_rate
        FROM booking_items bi
        JOIN bookings b        ON b.booking_id   = bi.booking_id
        JOIN equipment_units u ON u.equipment_id = bi.equipment_id) AS orig
  WHERE NOT EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT booking_id, equipment_id, agreed_daily_rate FROM booking_items) r3
        JOIN (SELECT DISTINCT booking_id, customer_id, start_date FROM bookings) r1 USING (booking_id)
        JOIN (SELECT DISTINCT equipment_id, model_id FROM equipment_units) r2 USING (equipment_id)
        WHERE r3.booking_id = orig.booking_id AND r3.equipment_id = orig.equipment_id
          AND r1.customer_id = orig.customer_id AND r1.start_date = orig.start_date
          AND r2.model_id = orig.model_id AND r3.agreed_daily_rate = orig.agreed_daily_rate)
 ) AS rows_lost,
 (SELECT COUNT(*)
  FROM (SELECT r3.booking_id, r3.equipment_id
        FROM (SELECT DISTINCT booking_id, equipment_id, agreed_daily_rate FROM booking_items) r3
        JOIN (SELECT DISTINCT booking_id, customer_id, start_date FROM bookings) r1 USING (booking_id)
        JOIN (SELECT DISTINCT equipment_id, model_id FROM equipment_units) r2 USING (equipment_id)) AS rejoined
  WHERE NOT EXISTS (SELECT 1 FROM booking_items bi
                    WHERE bi.booking_id = rejoined.booking_id AND bi.equipment_id = rejoined.equipment_id)
 ) AS rows_added;

-- =====================================================================
-- N4. LOSSY decomposition (what goes wrong with a bad split)
--     booking_items(booking_id, equipment_id, agreed_daily_rate) split into
--        L1(booking_id, agreed_daily_rate)   and   L2(equipment_id, agreed_daily_rate)
--     The common attribute agreed_daily_rate is NOT a key of L1 or L2, so the join
--     matches every booking with every machine that ever had the same rate.
-- =====================================================================

-- N4a. EXPECTED: 96 rows instead of 47 -> 49 spurious tuples
SELECT COUNT(*) AS rows_after_lossy_rejoin
FROM (SELECT DISTINCT booking_id, agreed_daily_rate FROM booking_items)   AS l1
JOIN (SELECT DISTINCT equipment_id, agreed_daily_rate FROM booking_items) AS l2 USING (agreed_daily_rate);

-- N4b. Booking 4 rented ONLY unit 8 (a JCB at Rs 5,500). The lossy join also pairs it
--      with units 6, 7 and 30, which were rented at Rs 5,500 in OTHER bookings.
--      EXPECTED: 1 real row + 3 SPURIOUS rows
SELECT l1.booking_id, l2.equipment_id, agreed_daily_rate,
       IF(EXISTS (SELECT 1 FROM booking_items bi
                  WHERE bi.booking_id = l1.booking_id AND bi.equipment_id = l2.equipment_id),
          'real', 'SPURIOUS') AS tuple_type
FROM (SELECT DISTINCT booking_id, agreed_daily_rate FROM booking_items)   AS l1
JOIN (SELECT DISTINCT equipment_id, agreed_daily_rate FROM booking_items) AS l2 USING (agreed_daily_rate)
WHERE l1.booking_id = 4
ORDER BY tuple_type, l2.equipment_id;
