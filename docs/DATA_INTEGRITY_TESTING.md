# Data Integrity and Validation Testing

Script: [`sql/14_integrity_validation_tests.sql`](../sql/14_integrity_validation_tests.sql). Each test was run against the installed `construction_rental_db` on the team's MySQL server (9.7.1, safe-update mode on, as in Workbench). The **Actual** column is copied from MySQL's real output; nothing in it was typed by hand.

- **Invalid inputs** must be **rejected**. The error code and message prove *which* rule stopped them.
- **Valid inputs** (DEFAULT values, UPDATE, DELETE, cascades) must be **accepted** with the shown result. They run inside transactions that are rolled back, so the demo data is unchanged afterwards. Before and after counts: 18 customers, 32 units, 26 bookings.

| Error code | Meaning |
|---|---|
| 1062 | duplicate value for a PRIMARY KEY or UNIQUE key |
| 1048 | NULL given for a NOT NULL column |
| 1364 | NOT NULL column without a DEFAULT was left out |
| 1452 | foreign key: the parent row does not exist |
| 1451 | foreign key: the parent row still has child rows (ON DELETE RESTRICT) |
| 3819 | CHECK constraint violated |
| 1265 | value is not in the ENUM list |
| 1292 | invalid DATE value |
| 1644 | business rule raised by a trigger or stored procedure (SIGNAL) |


## A. PRIMARY KEY

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T01 | duplicate primary key depot_id = 1 (depots.PRIMARY) | `INSERT INTO depots (depot_id, depot_name, city, state, phone) VALUES (1, 'Second Mohali Yard', 'Mohali', 'Punjab', '+917087099999')` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '1' for key 'depots.PRIMARY' | ✅ PASS |
| T02 | duplicate primary key category_id = 1 (equipment_categories.PRIMARY) | `INSERT INTO equipment_categories (category_id, category_name) VALUES (1, 'Trenchers')` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '1' for key 'equipment_categories.PRIMARY' | ✅ PASS |

## B. UNIQUE

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T03 | duplicate customer phone (uq_customers_phone) | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', 'Copy Of Gill', '+919876501001', 'Se…` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '+919876501001' for key 'customers.uq_customers_phone' | ✅ PASS |
| T04 | duplicate equipment serial number (uq_units_serial) | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (1, 1, 'CER-EXC-099'…` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry 'CAT0320GKTW10231' for key 'equipment_units.uq_units_serial' | ✅ PASS |
| T05 | duplicate composite key (manufacturer, model_name) (uq_models_make_name) | `INSERT INTO equipment_models (category_id, manufacturer, model_name, daily_rate, deposit_per_unit) VALUES (2, 'JCB', '3DX Super', 6000, 30000)` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry 'JCB-3DX Super' for key 'equipment_models.uq_models_make_name' | ✅ PASS |
| T06 | a second return record for booking item 32 (uq_returns_item) | `INSERT INTO equipment_returns (booking_item_id, return_date, received_by_staff_id, return_condition, late_charge, damage_charge) VALUES (32, '2026-11-…` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '32' for key 'equipment_returns.uq_returns_item' | ✅ PASS |

## C. NOT NULL

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T07 | NULL inserted into NOT NULL column customers.full_name | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', NULL, '+919000011111', 'Sector 5', '…` | Rejected, ERROR 1048 | ERROR 1048: Column 'full_name' cannot be null | ✅ PASS |
| T08 | NULL inserted into NOT NULL column equipment_units.serial_number | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (1, 1, 'CER-EXC-098'…` | Rejected, ERROR 1048 | ERROR 1048: Column 'serial_number' cannot be null | ✅ PASS |
| T09 | NOT NULL column depots.phone (no DEFAULT) left out of the INSERT | `INSERT INTO depots (depot_name, city, state) VALUES ('Patiala Yard', 'Patiala', 'Punjab')` | Rejected, ERROR 1364 | ERROR 1364: Field 'phone' doesn't have a default value | ✅ PASS |

## D. FOREIGN KEY (referential integrity)

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T10 | unit with a model that does not exist (fk_units_model) | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (999, 1, 'CER-XXX-00…` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_units`, CONSTRAINT `fk_units_model` FOREIGN KEY  | ✅ PASS |
| T11 | booking for customer 9999 that does not exist (fk_bookings_customer) | `INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date, expected_return_date, site_address) VALUES (9999, 2, '2026-11-20', '…` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`bookings`, CONSTRAINT `fk_bookings_customer` FOREIGN KEY ( | ✅ PASS |
| T12 | model in category 99 that does not exist (fk_models_category) | `INSERT INTO equipment_models (category_id, manufacturer, model_name, daily_rate, deposit_per_unit) VALUES (99, 'Liebherr', 'LTM 1050', 25000, 100000)` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_models`, CONSTRAINT `fk_models_category` FOREIGN | ✅ PASS |
| T13 | UPDATE a unit to a depot that does not exist (fk_units_depot) | `UPDATE equipment_units SET depot_id = 99 WHERE equipment_id = 1` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_units`, CONSTRAINT `fk_units_depot` FOREIGN KEY  | ✅ PASS |
| T14 | delete a retired unit that still has rental history (ON DELETE RESTRICT) | `DELETE FROM equipment_units WHERE equipment_id = 30` | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`booking_items`, CONSTRAINT `fk_items_equipment` FOREIG | ✅ PASS |
| T15 | delete a category that still has models (ON DELETE RESTRICT) | `DELETE FROM equipment_categories WHERE category_id = 1` | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`equipment_models`, CONSTRAINT `fk_models_category` FOR | ✅ PASS |

## E. CHECK constraints, ENUM and DATE domains

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T16 | phone must match +91 followed by 10 digits (chk_customers_phone) | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', 'Bad Phone', '98765', 'Sector 5', 'M…` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_phone' is violated. | ✅ PASS |
| T17 | pincode cannot start with 0 (chk_customers_pincode) | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', 'Bad Pin', '+919000022222', 'Sector …` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_pincode' is violated. | ✅ PASS |
| T18 | daily rate must be > 0 (chk_models_rate) | `UPDATE equipment_models SET daily_rate = -500 WHERE model_id = 4` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_models_rate' is violated. | ✅ PASS |
| T19 | maintenance cannot end before it starts (chk_maint_sched_period) | `INSERT INTO maintenance_records (equipment_id, maintenance_type, scheduled_start, scheduled_end, description) VALUES (32, 'INSPECTION', '2027-05-10', …` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_maint_sched_period' is violated. | ✅ PASS |
| T20 | refund larger than the deposit collected (chk_deposits_balance) | `UPDATE security_deposits SET refunded_amount = 999999 WHERE booking_id = 15` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_deposits_balance' is violated. | ✅ PASS |
| T21 | a RETIRED unit must have a retired_date (chk_units_retired) | `UPDATE equipment_units SET lifecycle_status = 'RETIRED' WHERE equipment_id = 32` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_units_retired' is violated. | ✅ PASS |
| T22 | 'NGO' is not one of the ENUM values of customer_type | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('NGO', 'Helping Hands', '+919000033333', 'Sector 5…` | Rejected, ERROR 1265 | ERROR 1265: Data truncated for column 'customer_type' at row 1 | ✅ PASS |
| T23 | 30 February does not exist (DATE domain) | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode, registration_date) VALUES ('INDIVIDUAL', 'Bad Date', '+919…` | Rejected, ERROR 1292 | ERROR 1292: Incorrect date value: '2026-02-30' for column 'registration_date' at row 1 | ✅ PASS |

## F. DEFAULT values (valid inserts, rolled back)

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T24 | customers: registration_date and is_active are left out | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', 'Default Check', '+919000055555', 'S…` | Accepted: registration_date = today's date (DEFAULT (CURRENT_DATE)), is_active = 1 (DEFAULT TRUE) | 1 row affected → customer_id=20, full_name=Default Check, registration_date=2026-12-09, is_active=1 | ✅ PASS |
| T25 | equipment_units: condition_rating, lifecycle_status, retired_date are left out | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (17, 1, 'CER-CMP-004…` | Accepted: condition_rating = 'GOOD', lifecycle_status = 'ACTIVE', retired_date = NULL | 1 row affected → asset_tag=CER-CMP-004, condition_rating=GOOD, lifecycle_status=ACTIVE, retired_date=NULL | ✅ PASS |
| T26 | security_deposits: only booking and required amount given (booking 3 has no deposit) | `INSERT INTO security_deposits (booking_id, required_amount) VALUES (3, 10000) …` | Accepted: collected/refunded/retained = 0.00, deposit_status = 'PENDING' | 1 row affected → booking_id=3, required_amount=10000.00, collected_amount=0.00, refunded_amount=0.00, retained_amount=0.00, deposit_status=PENDING | ✅ PASS |
| T27 | maintenance_records: status and cost left out | `INSERT INTO maintenance_records (equipment_id, maintenance_type, scheduled_start, scheduled_end, description) VALUES (32, 'INSPECTION', '2027-05-01', …` | Accepted: maintenance_status = 'SCHEDULED', maintenance_cost = 0.00 | 1 row affected → maintenance_id=16, maintenance_status=SCHEDULED, maintenance_cost=0.00 | ✅ PASS |

## G. UPDATE and DELETE operations (valid and invalid), rolled back

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T28 | Valid UPDATE | `UPDATE customers SET email = 'arjun.verma@outlook.com' WHERE customer_id = 17 …` | Accepted: 1 row affected, new e-mail visible | 1 row affected → customer_id=17, full_name=Arjun Verma, email=arjun.verma@outlook.com | ✅ PASS |
| T29 | e-mail without '@' and '.' (chk_customers_email) | `UPDATE customers SET email = 'arjun-at-gmail' WHERE customer_id = 17` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_email' is violated. | ✅ PASS |
| T30 | UPDATE to a phone that belongs to another customer (UNIQUE) | `UPDATE customers SET phone = '+919876501001' WHERE customer_id = 17` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '+919876501001' for key 'customers.uq_customers_phone' | ✅ PASS |
| T31 | ON UPDATE CASCADE: change the key of the Gurugram depot from 3 to 30 | `UPDATE depots SET depot_id = 30 WHERE depot_id = 3 …` | Accepted: the 10 Gurugram units automatically point to depot 30 | 1 row affected → depot_id=1, units=13; depot_id=2, units=9; depot_id=30, units=10 | ✅ PASS |
| T32 | Valid DELETE of a customer with no bookings | `DELETE FROM customers WHERE customer_id = 14 …` | Accepted: 1 row deleted | 1 row affected → bajwa_rows=0 | ✅ PASS |
| T33 | DELETE a customer who has bookings (ON DELETE RESTRICT) | `DELETE FROM customers WHERE customer_id = 1` | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`bookings`, CONSTRAINT `fk_bookings_customer` FOREIGN K | ✅ PASS |
| T34 | ON DELETE SET NULL: a technician who manages someone and is assigned to a job is deleted | `INSERT INTO staff (staff_id, full_name, staff_role, phone, email, hire_date, manager_id) VALUES (90, 'Temp Technician', 'TECHNICIAN', '+919000066666',…` | Accepted: the job's technician and the employee's manager become NULL; nothing else is deleted | 1 row affected → 1 row affected → 1 row affected → 1 row affected → helper_manager_now=NULL, job_13_technician_now=NULL | ✅ PASS |

## H. Business rules enforced by triggers and procedures (multi-table rules)

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T35 | double booking - CER-EXC-006 is already booked 1-15 Dec (booking 22) | `CALL sp_create_booking(4, 2, '2026-12-02', '2026-12-03', '29', 'Panchkula', @t35)` | Rejected, ERROR 1644 | ERROR 1644: Equipment CER-EXC-006 is not available for the requested period (BOOKING_CONFLICT) | ✅ PASS |
| T36 | booking a machine that is in the workshop (MAINTENANCE_CONFLICT) | `CALL sp_create_booking(4, 2, '2026-11-21', '2026-11-22', '13', 'Panchkula', @t36)` | Rejected, ERROR 1644 | ERROR 1644: Equipment CER-CRN-003 is not available for the requested period (MAINTENANCE_CONFLICT) | ✅ PASS |
| T37 | overpayment - booking 21 is already fully paid | `INSERT INTO payments (booking_id, amount, payment_date, payment_method, payment_type) VALUES (21, 100, '2026-11-20', 'CASH', 'BALANCE')` | Rejected, ERROR 1644 | ERROR 1644: Overpayment: amount exceeds the balance due on this booking | ✅ PASS |
| T38 | invalid status change COMPLETED -> RESERVED | `UPDATE bookings SET booking_status = 'RESERVED' WHERE booking_id = 1` | Rejected, ERROR 1644 | ERROR 1644: Invalid booking status transition | ✅ PASS |
| T39 | the same machine cannot be returned twice | `CALL sp_return_equipment(32, NULL, 'GOOD', 0, NULL, 4, @t39)` | Rejected, ERROR 1644 | ERROR 1644: This machine has already been returned (duplicate return refused) | ✅ PASS |

## Summary

**39 of 39 tests behaved exactly as expected** (31 invalid inputs rejected with the expected error code, 8 valid operations accepted with the expected result).

Further automated evidence: `tests/integrity_tests.sql` (31 tests), `tests/business_rule_tests.sql` (68), `tests/financial_tests.sql` (44) and `tests/verify_database.sql` (41 checks) all pass. See `tests/TEST_RESULTS.md`.
