# Construction Equipment & Machinery Rental Management System

DBMS project (24CSE0209), Chitkara University: a MySQL database that manages construction equipment, machinery availability, rental bookings, customers, rental periods, rental charges, security deposits, maintenance schedules and equipment return records. Built and demonstrated with **MySQL and MySQL Workbench only**; there is no frontend.

**Team:** Manan Kochhar (2510993803) · Atharv Bains (2510993832) · Arshpreet Kaur (2510992817) · Group 3G3

![Conceptual ER diagram](diagrams/ER_Diagram_Conceptual_Chen.png)

## Submission (final evaluation)

Everything the assignment asks for is in [`submission/`](submission/):

| # | Required item | File |
|---|---|---|
| 1 | Complete project documentation (PDF) | `01_Project_Documentation.pdf` (55 pages, in the format given by the course teacher: Introduction, E-R Diagram, Database Schema, 53 Use Cases, Conclusion, Annexures); `01_Project_Documentation_Compressed.pdf` is the same 55 pages under 1 MB for online upload |
| 2 | ER diagram | `02_ER_Diagram.pdf` (complete Chen diagram on one landscape page, readable on screen) |
| 3 | Relational schema | `03_Relational_Schema.pdf` (relational schema, Crow's Foot diagram of all 14 tables, keys) |
| 4 | Separate data dictionary for every table | `04_Data_Dictionary.pdf` (14 tables) |
| 5 | Complete MySQL database creation script | `05_Database_Creation_Script.sql` |
| 6 | Script with all table definitions and sample data | `06_Table_Definitions_and_Sample_Data.sql` |
| 7 | Screenshots of executed SQL queries and outputs | `07_Screenshots/` (72 MySQL Workbench screenshots, with the SQL of each in `sql/`) |
| 8 | Data integrity and validation testing evidence | `08_Data_Integrity_Testing.pdf` |
| 9 | Functional dependencies and normalization (1NF–BCNF) | `09_Normalization_and_Decomposition.pdf` |
| 10 | Decomposition: lossless join and dependency preservation | included in `09_Normalization_and_Decomposition.pdf` (Sections 8.8–8.9) |
| — | Project presentation | `10_Presentation.pptx` (16 slides, speaker script in the notes), `10_Presentation.pdf` and `10_Presentation_Script.docx` (about 3 minutes) |

The editable source of the documentation is [`docs/PROJECT_DOCUMENTATION.md`](docs/PROJECT_DOCUMENTATION.md).

## Quick start (MySQL Workbench)

1. Connect to your local MySQL server (8.0.16 or newer) in MySQL Workbench.
2. **File → Open SQL Script → `sql/00_master_setup.sql` → Execute (⚡).**
   The final result shows 14 tables, 8 views, 21 routines and 12 triggers.
   ⚠ This script **drops and recreates** `construction_rental_db`. Running it again is also the way to reset the database.
3. Open any other script in `sql/` and execute it. Statements marked **EXPECTED ERROR** are meant to fail.

Detailed steps and troubleshooting: [`docs/WORKBENCH_SETUP.md`](docs/WORKBENCH_SETUP.md).

## Project structure

```
├── submission/                      everything to hand in (see table above)
├── sql/
│   ├── 00_master_setup.sql          one-file installer = 01 + 02 + 06 + 07 + 08 (also the reset)
│   ├── 01_create_database.sql       CREATE DATABASE, 14 CREATE TABLE, constraints, indexes, ALTER TABLE
│   ├── 02_seed_data.sql             284 rows of realistic sample data (15 business scenarios)
│   ├── 03_basic_queries.sql         SELECT/WHERE/ORDER BY, aggregates, GROUP BY/HAVING, INSERT/UPDATE/DELETE
│   ├── 04_joins_and_subqueries.sql  INNER/LEFT/RIGHT/FULL OUTER (equivalent)/SELF/CROSS joins,
│   │                                subqueries, UNION, INTERSECT and MINUS equivalents
│   ├── 05_advanced_queries.sql      25 business reports
│   ├── 06_views.sql                 8 views
│   ├── 07_procedures_functions.sql  7 functions, 14 stored procedures
│   ├── 08_triggers.sql              12 triggers
│   ├── 09_transactions.sql          transactions and ACID (COMMIT, ROLLBACK, SAVEPOINT)
│   ├── 10_demo_queries.sql          classroom demo script
│   ├── 11_indexing_and_explain.sql  indexes and EXPLAIN
│   ├── 12_dcl_security.sql          optional: GRANT / REVOKE with roles
│   ├── 13_ddl_alter_drop_and_views.sql  ALTER, RENAME, TRUNCATE, DROP; operations on views
│   ├── 14_integrity_validation_tests.sql 39 integrity tests (valid and invalid inputs)
│   └── 15_normalization_demo.sql    FD checks, lossless vs lossy decomposition on real data
├── diagrams/                        ER diagram (Chen) and relational schema diagram (Crow's Foot), vector PDF + PNG
├── docs/
│   ├── PROJECT_DOCUMENTATION.md     main documentation (source of the PDF)
│   ├── DATA_DICTIONARY.md           one dictionary per table
│   ├── 03_NORMALIZATION.md          FDs, closure, 1NF-BCNF, lossless join, dependency preservation
│   ├── DATA_INTEGRITY_TESTING.md    expected vs actual results of the 39 tests
│   ├── BUSINESS_RULES.md, 02_ER_MODEL_EXPLANATION.md, 01_COURSE_REQUIREMENTS.md,
│   ├── 04_INDEXING_AND_OPTIMIZATION.md, WORKBENCH_SETUP.md, VIVA_PREPARATION.md, PROJECT_REPORT.md
├── tests/                           automated test suites (143 tests) and verify_database.sql (41 checks)
└── references/REFERENCES.md
```

## Key design points

- **Model vs unit:** prices live on `equipment_models`; bookings reference individual physical machines (`equipment_units`).
- **M:N resolved:** `booking_items` links bookings and machines and stores the price agreed on the booking date.
- **Availability is derived, not stored:** it is computed from bookings, returns and maintenance.
- **No double booking:** a trigger locks the machine row and checks for overlapping dates on every new booking item.
- **History is protected:** `ON DELETE RESTRICT` on all history; `ON DELETE SET NULL` for optional staff links; `ON UPDATE CASCADE` everywhere.
- **BCNF:** every determinant in every table is a candidate key; decompositions are lossless and dependency-preserving.
- **Fixed demo date:** the business "today" is 2026-11-20 (`system_settings`), so overdue and future scenarios always look the same.

## Verification

Executed on the team's MySQL 9.7.1 server with Workbench-style safe-update mode:
- the 39 integrity tests behaved as expected;
- the 143 automated tests passed;
- the 41 database health checks passed.

The 72 screenshots were taken in MySQL Workbench while the scripts ran. See [`tests/TEST_RESULTS.md`](tests/TEST_RESULTS.md).
