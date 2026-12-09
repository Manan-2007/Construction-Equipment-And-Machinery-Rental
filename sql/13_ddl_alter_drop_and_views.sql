-- =====================================================================
--  File   : 13_ddl_alter_drop_and_views.sql
--  Purpose: DDL demonstrations required for evaluation:
--             PART A  ALTER TABLE  (add / modify / rename / drop columns,
--                                   add / drop CHECK constraints and indexes,
--                                   change DEFAULT values)
--             PART B  CREATE, RENAME, TRUNCATE and DROP TABLE,
--                     DROP FOREIGN KEY, DROP TABLE IF EXISTS
--             PART C  Views: CREATE VIEW, SELECT on a view, INSERT / UPDATE /
--                     DELETE through an updatable view, WITH CHECK OPTION,
--                     CREATE OR REPLACE VIEW, ALTER VIEW, a non-updatable
--                     view, DROP VIEW
--  HOW TO RUN: one statement at a time in Workbench (Cmd/Ctrl + Enter).
--             Statements marked "EXPECTED ERROR" are meant to fail.
--  DATA EFFECT: none. Every structural change is undone at the end of its
--             part and every data change is rolled back. (If you stop half
--             way, re-run 00_master_setup.sql to get the original schema.)
--  Syllabus: Lectures 13-14 (DDL), 25 (views), Labs 1, 2, 8
-- =====================================================================

USE construction_rental_db;

-- #####################################################################
-- PART A - ALTER TABLE on the real "depots" table
-- #####################################################################

-- A1. Structure before any change
DESCRIBE depots;

-- A2. ADD COLUMN (nullable): existing rows get NULL
ALTER TABLE depots ADD COLUMN opening_date DATE NULL AFTER state;

-- A3. ADD COLUMN with NOT NULL + DEFAULT: existing rows receive the default value
ALTER TABLE depots ADD COLUMN yard_area_sqm INT NOT NULL DEFAULT 5000;

SELECT depot_id, depot_name, opening_date, yard_area_sqm FROM depots;   -- opening_date NULL, area 5000

-- A4. MODIFY COLUMN: change the data type (INT -> MEDIUMINT UNSIGNED), keep NOT NULL and DEFAULT
ALTER TABLE depots MODIFY COLUMN yard_area_sqm MEDIUMINT UNSIGNED NOT NULL DEFAULT 5000;

-- A5. RENAME COLUMN
ALTER TABLE depots RENAME COLUMN yard_area_sqm TO yard_area_m2;

-- A6. ALTER COLUMN ... SET DEFAULT: change only the default value
ALTER TABLE depots ALTER COLUMN opening_date SET DEFAULT '2020-01-01';

-- A7. ADD CONSTRAINT ... CHECK on the new column
ALTER TABLE depots ADD CONSTRAINT chk_depots_area CHECK (yard_area_m2 BETWEEN 500 AND 200000);

-- A8. ADD INDEX
ALTER TABLE depots ADD INDEX idx_depots_city (city);

-- A9. Use the new columns
UPDATE depots SET opening_date = '2018-04-01', yard_area_m2 = 12000 WHERE depot_id = 1;
UPDATE depots SET opening_date = '2020-07-15', yard_area_m2 = 8000  WHERE depot_id = 2;
UPDATE depots SET opening_date = '2022-01-10', yard_area_m2 = 9500  WHERE depot_id = 3;
SELECT depot_id, depot_name, city, opening_date, yard_area_m2 FROM depots;

-- A10. EXPECTED ERROR 3819: Check constraint 'chk_depots_area' is violated (10 m2 is too small)
UPDATE depots SET yard_area_m2 = 10 WHERE depot_id = 2;

-- A11. Structure after the changes (2 new columns, new default, new index)
DESCRIBE depots;
SHOW INDEX FROM depots;

-- A12. Undo everything: DROP CHECK, DROP INDEX, DROP COLUMN (one ALTER can do several changes)
ALTER TABLE depots
    DROP CHECK chk_depots_area,
    DROP INDEX idx_depots_city,
    DROP COLUMN opening_date,
    DROP COLUMN yard_area_m2;

DESCRIBE depots;                               -- back to the original 5 columns

-- #####################################################################
-- PART B - CREATE, RENAME, TRUNCATE and DROP a table
-- Scenario: a staging table for next year's price revisions.
-- #####################################################################

-- B1. CREATE TABLE with PK, FK, NOT NULL, CHECK and DEFAULT
CREATE TABLE price_revision_staging (
    revision_id     INT           NOT NULL AUTO_INCREMENT,
    model_id        INT           NOT NULL,
    new_daily_rate  DECIMAL(10,2) NOT NULL,
    effective_from  DATE          NOT NULL,
    approved        BOOLEAN       NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_price_revision PRIMARY KEY (revision_id),
    CONSTRAINT chk_price_revision_rate CHECK (new_daily_rate > 0),
    CONSTRAINT fk_price_revision_model FOREIGN KEY (model_id)
        REFERENCES equipment_models (model_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- B2. INSERT rows (approved takes its DEFAULT FALSE)
INSERT INTO price_revision_staging (model_id, new_daily_rate, effective_from) VALUES
    (1, 15750.00, '2027-04-01'),     -- CAT 320
    (4,  5800.00, '2027-04-01'),     -- JCB 3DX Super
    (14, 3200.00, '2027-04-01');     -- Kirloskar 62.5 kVA

SELECT r.revision_id, m.manufacturer, m.model_name, m.daily_rate AS current_rate,
       r.new_daily_rate, r.effective_from, r.approved
FROM price_revision_staging r
JOIN equipment_models m ON m.model_id = r.model_id;

-- B3. RENAME the table
ALTER TABLE price_revision_staging RENAME TO price_revisions_2027;
SHOW TABLES LIKE 'price%';

-- B4. TRUNCATE: removes ALL rows at once (DDL: cannot be rolled back, resets AUTO_INCREMENT)
TRUNCATE TABLE price_revisions_2027;
SELECT COUNT(*) AS rows_after_truncate FROM price_revisions_2027;   -- 0

-- B5. DROP FOREIGN KEY, then DROP TABLE
ALTER TABLE price_revisions_2027 DROP FOREIGN KEY fk_price_revision_model;
DROP TABLE price_revisions_2027;

-- B6. DROP TABLE IF EXISTS: no error when the table is already gone (only a warning)
DROP TABLE IF EXISTS price_revisions_2027;
SHOW TABLES LIKE 'price%';                     -- empty result
-- (DROP DATABASE is demonstrated in 01_create_database.sql: DROP DATABASE IF EXISTS construction_rental_db)

-- #####################################################################
-- PART C - Views and operations on views
-- #####################################################################

-- C1. CREATE VIEW: a simple (updatable) view over ONE table, with CHECK OPTION
--     It includes every NOT NULL column without a default, so rows can be inserted through it.
CREATE VIEW vw_active_customers AS
SELECT customer_id, customer_type, full_name, organisation_name, phone, email,
       address_line, city, state, pincode, is_active
FROM customers
WHERE is_active = TRUE
WITH CHECK OPTION;

-- C2. SELECT from the view (17 rows: inactive Bhatia Contractors is hidden)
SELECT customer_id, full_name, organisation_name, city, is_active
FROM vw_active_customers
ORDER BY customer_id;

-- C3. Aggregate query on a view
SELECT state, COUNT(*) AS active_customers
FROM vw_active_customers
GROUP BY state
ORDER BY active_customers DESC;

-- C4 - C8 run inside a transaction so the demo data is not changed
START TRANSACTION;

-- C4. INSERT through the view -> the row goes into the base table "customers"
INSERT INTO vw_active_customers (customer_type, full_name, organisation_name, phone, email,
                                 address_line, city, state, pincode, is_active)
VALUES ('COMPANY', 'Simran Gill', 'Gill Steel Structures', '+919988001122', 'simran@gillsteel.in',
        'Industrial Area Phase 8', 'Mohali', 'Punjab', '160071', TRUE);

SELECT customer_id, full_name, city, registration_date, is_active
FROM customers WHERE phone = '+919988001122';            -- registration_date filled by its DEFAULT

-- C5. UPDATE through the view
UPDATE vw_active_customers SET city = 'Kharar', pincode = '140301' WHERE phone = '+919988001122';
SELECT full_name, city, pincode FROM vw_active_customers WHERE phone = '+919988001122';

-- C6. EXPECTED ERROR 1369: CHECK OPTION failed 'construction_rental_db.vw_active_customers'
--     (making the row inactive would make it disappear from the view, which CHECK OPTION forbids)
UPDATE vw_active_customers SET is_active = FALSE WHERE phone = '+919988001122';

-- C7. DELETE through the view
DELETE FROM vw_active_customers WHERE phone = '+919988001122';
SELECT COUNT(*) AS still_there FROM customers WHERE phone = '+919988001122';   -- 0

ROLLBACK;                                                 -- C4 - C7 undone

-- C8. CREATE OR REPLACE VIEW: change the definition (add registration_date)
CREATE OR REPLACE VIEW vw_active_customers AS
SELECT customer_id, customer_type, full_name, organisation_name, phone, email,
       address_line, city, state, pincode, registration_date, is_active
FROM customers
WHERE is_active = TRUE
WITH CHECK OPTION;

-- C9. ALTER VIEW: another way to change a view (here: companies only)
ALTER VIEW vw_active_customers AS
SELECT customer_id, organisation_name, full_name AS contact_person, phone, city
FROM customers
WHERE is_active = TRUE AND customer_type = 'COMPANY';

SELECT * FROM vw_active_customers;                        -- 10 active companies
SHOW CREATE VIEW vw_active_customers;

-- C10. Which views can be updated? A view is updatable when each of its rows
--      maps to exactly one row of a base table. Views that use aggregate
--      functions, GROUP BY, DISTINCT, UNION or derived tables are NOT
--      updatable (e.g. vw_booking_financial_summary). A join view without
--      those (vw_equipment_inventory) is reported as updatable, but an UPDATE
--      may change only one of its base tables at a time.
SELECT table_name AS view_name, is_updatable
FROM information_schema.views
WHERE table_schema = 'construction_rental_db'
ORDER BY table_name;

-- C11. EXPECTED ERROR 1288: The target table vw_booking_financial_summary of the UPDATE is not updatable
UPDATE vw_booking_financial_summary SET balance_due = 0 WHERE booking_id = 16;

-- C12. DROP VIEW (the base table and its data are not affected)
DROP VIEW vw_active_customers;
DROP VIEW IF EXISTS vw_active_customers;                  -- no error, already gone
SELECT COUNT(*) AS customers_unchanged FROM customers;   -- still 18
