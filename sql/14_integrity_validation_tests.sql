-- =====================================================================
--  File   : 14_integrity_validation_tests.sql
--  Purpose: Data Integrity and Validation Testing with VALID and INVALID
--           inputs. Every test states the EXPECTED behaviour; the ACTUAL
--           behaviour observed in MySQL is recorded in
--           docs/DATA_INTEGRITY_TESTING.md (and in the screenshots).
--  HOW TO RUN: one statement at a time in Workbench (Cmd/Ctrl + Enter), or
--           "run all" with "continue on SQL error" switched on.
--           Tests marked EXPECTED ERROR must fail; the error IS the pass.
--  DATA EFFECT: none - invalid statements change nothing, and the valid
--           INSERT / UPDATE / DELETE tests run inside transactions that are
--           rolled back.
-- =====================================================================

USE construction_rental_db;
SELECT COUNT(*) AS customers_before, (SELECT COUNT(*) FROM equipment_units) AS units_before,
       (SELECT COUNT(*) FROM bookings) AS bookings_before FROM customers;

-- =====================================================================
-- A. PRIMARY KEY
-- =====================================================================
-- T01. EXPECTED ERROR 1062: duplicate primary key depot_id = 1 (depots.PRIMARY)
INSERT INTO depots (depot_id, depot_name, city, state, phone)
VALUES (1, 'Second Mohali Yard', 'Mohali', 'Punjab', '+917087099999');

-- T02. EXPECTED ERROR 1062: duplicate primary key category_id = 1 (equipment_categories.PRIMARY)
INSERT INTO equipment_categories (category_id, category_name) VALUES (1, 'Trenchers');

-- =====================================================================
-- B. UNIQUE
-- =====================================================================
-- T03. EXPECTED ERROR 1062: duplicate customer phone (uq_customers_phone)
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Copy Of Gill', '+919876501001', 'Sector 70', 'Mohali', 'Punjab', '160071');

-- T04. EXPECTED ERROR 1062: duplicate equipment serial number (uq_units_serial)
INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost)
VALUES (1, 1, 'CER-EXC-099', 'CAT0320GKTW10231', 2025, '2025-01-15', 9900000);

-- T05. EXPECTED ERROR 1062: duplicate composite key (manufacturer, model_name) (uq_models_make_name)
INSERT INTO equipment_models (category_id, manufacturer, model_name, daily_rate, deposit_per_unit)
VALUES (2, 'JCB', '3DX Super', 6000, 30000);

-- T06. EXPECTED ERROR 1062: a second return record for booking item 32 (uq_returns_item)
INSERT INTO equipment_returns (booking_item_id, return_date, received_by_staff_id, return_condition, late_charge, damage_charge)
VALUES (32, '2026-11-20', 4, 'GOOD', 15000, 0);

-- =====================================================================
-- C. NOT NULL
-- =====================================================================
-- T07. EXPECTED ERROR 1048: NULL inserted into NOT NULL column customers.full_name
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', NULL, '+919000011111', 'Sector 5', 'Mohali', 'Punjab', '160059');

-- T08. EXPECTED ERROR 1048: NULL inserted into NOT NULL column equipment_units.serial_number
INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost)
VALUES (1, 1, 'CER-EXC-098', NULL, 2025, '2025-01-15', 9900000);

-- T09. EXPECTED ERROR 1364: NOT NULL column depots.phone (no DEFAULT) left out of the INSERT
INSERT INTO depots (depot_name, city, state) VALUES ('Patiala Yard', 'Patiala', 'Punjab');

-- =====================================================================
-- D. FOREIGN KEY (referential integrity)
-- =====================================================================
-- T10. EXPECTED ERROR 1452: unit with a model that does not exist (fk_units_model)
INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost)
VALUES (999, 1, 'CER-XXX-001', 'SERIAL-X-001', 2025, '2025-01-15', 100000);

-- T11. EXPECTED ERROR 1452: booking for customer 9999 that does not exist (fk_bookings_customer)
INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date, expected_return_date, site_address)
VALUES (9999, 2, '2026-11-20', '2026-12-10', '2026-12-12', 'Unknown site');

-- T12. EXPECTED ERROR 1452: model in category 99 that does not exist (fk_models_category)
INSERT INTO equipment_models (category_id, manufacturer, model_name, daily_rate, deposit_per_unit)
VALUES (99, 'Liebherr', 'LTM 1050', 25000, 100000);

-- T13. EXPECTED ERROR 1452: UPDATE a unit to a depot that does not exist (fk_units_depot)
UPDATE equipment_units SET depot_id = 99 WHERE equipment_id = 1;

-- T14. EXPECTED ERROR 1451: delete a retired unit that still has rental history (ON DELETE RESTRICT)
DELETE FROM equipment_units WHERE equipment_id = 30;

-- T15. EXPECTED ERROR 1451: delete a category that still has models (ON DELETE RESTRICT)
DELETE FROM equipment_categories WHERE category_id = 1;

-- =====================================================================
-- E. CHECK constraints, ENUM and DATE domains
-- =====================================================================
-- T16. EXPECTED ERROR 3819: phone must match +91 followed by 10 digits (chk_customers_phone)
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Bad Phone', '98765', 'Sector 5', 'Mohali', 'Punjab', '160059');

-- T17. EXPECTED ERROR 3819: pincode cannot start with 0 (chk_customers_pincode)
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Bad Pin', '+919000022222', 'Sector 5', 'Mohali', 'Punjab', '016005');

-- T18. EXPECTED ERROR 3819: daily rate must be > 0 (chk_models_rate)
UPDATE equipment_models SET daily_rate = -500 WHERE model_id = 4;

-- T19. EXPECTED ERROR 3819: maintenance cannot end before it starts (chk_maint_sched_period)
INSERT INTO maintenance_records (equipment_id, maintenance_type, scheduled_start, scheduled_end, description)
VALUES (32, 'INSPECTION', '2027-05-10', '2027-05-01', 'Dates reversed');

-- T20. EXPECTED ERROR 3819: refund larger than the deposit collected (chk_deposits_balance)
UPDATE security_deposits SET refunded_amount = 999999 WHERE booking_id = 15;

-- T21. EXPECTED ERROR 3819: a RETIRED unit must have a retired_date (chk_units_retired)
UPDATE equipment_units SET lifecycle_status = 'RETIRED' WHERE equipment_id = 32;

-- T22. EXPECTED ERROR 1265: 'NGO' is not one of the ENUM values of customer_type
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('NGO', 'Helping Hands', '+919000033333', 'Sector 5', 'Mohali', 'Punjab', '160059');

-- T23. EXPECTED ERROR 1292: 30 February does not exist (DATE domain)
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode, registration_date)
VALUES ('INDIVIDUAL', 'Bad Date', '+919000044444', 'Sector 5', 'Mohali', 'Punjab', '160059', '2026-02-30');

-- =====================================================================
-- F. DEFAULT values (valid inserts, rolled back)
-- =====================================================================
START TRANSACTION;

-- T24. customers: registration_date and is_active are left out
--      EXPECTED: registration_date = today's date (DEFAULT (CURRENT_DATE)), is_active = 1 (DEFAULT TRUE)
INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode)
VALUES ('INDIVIDUAL', 'Default Check', '+919000055555', 'Sector 5', 'Mohali', 'Punjab', '160059');
SELECT customer_id, full_name, registration_date, is_active FROM customers WHERE phone = '+919000055555';

-- T25. equipment_units: condition_rating, lifecycle_status, retired_date are left out
--      EXPECTED: condition_rating = 'GOOD', lifecycle_status = 'ACTIVE', retired_date = NULL
INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost)
VALUES (17, 1, 'CER-CMP-004', 'WNVP1550-DEFAULTS', 2026, '2026-11-01', 99000);
SELECT asset_tag, condition_rating, lifecycle_status, retired_date FROM equipment_units WHERE asset_tag = 'CER-CMP-004';

-- T26. security_deposits: only booking and required amount given (booking 3 has no deposit)
--      EXPECTED: collected/refunded/retained = 0.00, deposit_status = 'PENDING'
INSERT INTO security_deposits (booking_id, required_amount) VALUES (3, 10000);
SELECT booking_id, required_amount, collected_amount, refunded_amount, retained_amount, deposit_status
FROM security_deposits WHERE booking_id = 3;

-- T27. maintenance_records: status and cost left out
--      EXPECTED: maintenance_status = 'SCHEDULED', maintenance_cost = 0.00
INSERT INTO maintenance_records (equipment_id, maintenance_type, scheduled_start, scheduled_end, description)
VALUES (32, 'INSPECTION', '2027-05-01', '2027-05-01', 'Default value check');
SELECT maintenance_id, maintenance_status, maintenance_cost FROM maintenance_records WHERE description = 'Default value check';

ROLLBACK;                                     -- T24 - T27 undone
SELECT COUNT(*) AS default_test_rows_left FROM customers WHERE phone = '+919000055555';   -- 0

-- =====================================================================
-- G. UPDATE and DELETE operations (valid and invalid), rolled back
-- =====================================================================
START TRANSACTION;

-- T28. Valid UPDATE. EXPECTED: 1 row affected, new e-mail visible
UPDATE customers SET email = 'arjun.verma@outlook.com' WHERE customer_id = 17;
SELECT customer_id, full_name, email FROM customers WHERE customer_id = 17;

-- T29. EXPECTED ERROR 3819: e-mail without '@' and '.' (chk_customers_email)
UPDATE customers SET email = 'arjun-at-gmail' WHERE customer_id = 17;

-- T30. EXPECTED ERROR 1062: UPDATE to a phone that belongs to another customer (UNIQUE)
UPDATE customers SET phone = '+919876501001' WHERE customer_id = 17;

-- T31. ON UPDATE CASCADE: change the key of the Gurugram depot from 3 to 30
--      EXPECTED: the 10 Gurugram units automatically point to depot 30
UPDATE depots SET depot_id = 30 WHERE depot_id = 3;
SELECT depot_id, COUNT(*) AS units FROM equipment_units GROUP BY depot_id ORDER BY depot_id;

-- T32. Valid DELETE of a customer with no bookings. EXPECTED: 1 row deleted
DELETE FROM customers WHERE customer_id = 14;
SELECT COUNT(*) AS bajwa_rows FROM customers WHERE customer_id = 14;     -- 0

-- T33. EXPECTED ERROR 1451: DELETE a customer who has bookings (ON DELETE RESTRICT)
DELETE FROM customers WHERE customer_id = 1;

-- T34. ON DELETE SET NULL: a technician who manages someone and is assigned to a job is deleted
--      EXPECTED: the job's technician and the employee's manager become NULL; nothing else is deleted
INSERT INTO staff (staff_id, full_name, staff_role, phone, email, hire_date, manager_id)
VALUES (90, 'Temp Technician', 'TECHNICIAN', '+919000066666', 'temp.tech@cer-rentals.in', '2026-11-01', 4);
INSERT INTO staff (staff_id, full_name, staff_role, phone, email, hire_date, manager_id)
VALUES (91, 'Temp Helper', 'TECHNICIAN', '+919000077777', 'temp.helper@cer-rentals.in', '2026-11-01', 90);
UPDATE maintenance_records SET technician_staff_id = 90 WHERE maintenance_id = 13;
DELETE FROM staff WHERE staff_id = 90;
SELECT (SELECT manager_id FROM staff WHERE staff_id = 91)                         AS helper_manager_now,
       (SELECT technician_staff_id FROM maintenance_records WHERE maintenance_id = 13) AS job_13_technician_now;

ROLLBACK;                                     -- T28 - T34 undone
SELECT (SELECT COUNT(*) FROM customers WHERE customer_id = 14) AS bajwa_back,
       (SELECT COUNT(*) FROM equipment_units WHERE depot_id = 3) AS gurugram_units_back,
       (SELECT technician_staff_id FROM maintenance_records WHERE maintenance_id = 13) AS job_13_technician;

-- =====================================================================
-- H. Business rules enforced by triggers and procedures (multi-table rules)
-- =====================================================================
-- T35. EXPECTED ERROR 1644: double booking - CER-EXC-006 is already booked 1-15 Dec (booking 22)
CALL sp_create_booking(4, 2, '2026-12-02', '2026-12-03', '29', 'Panchkula', @t35);

-- T36. EXPECTED ERROR 1644: booking a machine that is in the workshop (MAINTENANCE_CONFLICT)
CALL sp_create_booking(4, 2, '2026-11-21', '2026-11-22', '13', 'Panchkula', @t36);

-- T37. EXPECTED ERROR 1644: overpayment - booking 21 is already fully paid
INSERT INTO payments (booking_id, amount, payment_date, payment_method, payment_type)
VALUES (21, 100, '2026-11-20', 'CASH', 'BALANCE');

-- T38. EXPECTED ERROR 1644: invalid status change COMPLETED -> RESERVED
UPDATE bookings SET booking_status = 'RESERVED' WHERE booking_id = 1;

-- T39. EXPECTED ERROR 1644: the same machine cannot be returned twice
CALL sp_return_equipment(32, NULL, 'GOOD', 0, NULL, 4, @t39);

-- Final state: identical to the starting counts at the top of the file
SELECT COUNT(*) AS customers_after, (SELECT COUNT(*) FROM equipment_units) AS units_after,
       (SELECT COUNT(*) FROM bookings) AS bookings_after
FROM customers;
