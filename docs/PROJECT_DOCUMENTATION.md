<div class="titlepage">

<div class="tp-uni">Chitkara University Institute of Engineering and Technology<br>Department of Computer Science &amp; Engineering</div>

<div class="tp-course">Database Management System (24CSE0209) · B.E. CSE (AI &amp; ML) · Semester 3 · July–Dec 2026</div>

<div class="tp-title">Construction Equipment &amp; Machinery Rental Management System</div>

<div class="tp-sub">DBMS Project Documentation<br>MySQL Server · MySQL Workbench</div>

| Team member | University Roll No. |
|---|---|
| Arshpreet Kaur | 2510992817 |
| Manan Kochhar | 2510993803 |
| Atharv Bains | 2510993832 |

<div class="tp-foot">Course Coordinator: Dr. Niharika Thakur<br>Database: <code>construction_rental_db</code></div>

</div>

<div class="pagebreak"></div>

# Contents

1. Project Overview
2. Learning Outcomes
3. Scope and Functional Requirements
4. Business Rules
5. ER Model and Relational Schema
6. Data Dictionary (one per table)
7. Database Implementation
8. Functional Dependencies and Normalization
9. Data Integrity and Validation Testing
10. Submission Checklist
11. Conclusion and References

All screenshots in this document were taken from **MySQL Workbench** while the queries were being executed against the project database on the team's own MySQL server. Every "expected / actual" result was produced by running the scripts. No output was typed by hand.

<div class="pagebreak"></div>

# 1. Project Overview

## 1.1 Introduction

Construction companies often rent heavy machinery (excavators, backhoe loaders, cranes, road rollers, generators) instead of buying it for every project. A rental business has to know at every moment which **physical machine** is free, booked, out on a site or in the workshop. It also has to bill customers correctly, hold and refund security deposits, charge for late or damaged returns and keep the fleet serviced.

This project implements that business as a relational database in **MySQL**, managed through **MySQL Workbench**, as the official project description requires:

> *"A database system to manage construction equipment, machinery availability, rental bookings, customers, rental periods, rental charges, security deposits, maintenance schedules, and equipment return records."*

## 1.2 Business scenario

The (fictional) company **CER Rentals** operates three yards: Mohali, Ludhiana and Gurugram. It owns **32 machines** of **17 models** in **12 categories**. Its customers are individuals building homes, construction companies and government departments.

A typical rental runs like this:

1. A customer calls and asks for, say, a JCB backhoe loader and a plate compactor from 23 to 27 November.
2. A rental agent checks which units are free on **every** day of that period and creates a booking. The price agreed today is recorded.
3. The customer pays the **security deposit** (government departments are exempt). The machines are then handed over and the booking becomes *active*.
4. Machines come back, possibly on different days (partial return), late, or damaged. Late fees and damage charges are calculated.
5. When everything is back, the deposit is settled: what is needed to cover unpaid charges is kept and the rest is refunded.
6. Technicians service machines regularly and repair damaged ones. A machine in the workshop cannot be rented.

## 1.3 Problem statement

The company tracked rentals on paper slips and spreadsheets. That caused:
- the same excavator being promised to two customers for overlapping dates;
- no quick answer to "which machines are free next week?" or "which rentals are overdue?";
- deposits forgotten, or refunded twice;
- late fees calculated differently by different clerks;
- machines booked while they were in the workshop;
- old invoices changing when the price list was updated;
- customer details copied (and mistyped) on every slip.

The company needs a database in which these errors are **impossible**, not merely unlikely.

## 1.4 Objectives

1. Design a normalised relational schema (BCNF) for customers, staff, depots, equipment categories, models, physical units, bookings, booking items, payments, deposits, returns and maintenance.
2. Enforce data integrity with primary keys, foreign keys (with meaningful ON DELETE / ON UPDATE actions), UNIQUE, NOT NULL, CHECK and DEFAULT constraints.
3. Derive equipment availability from bookings and maintenance instead of storing a status that can go out of date.
4. Prevent overlapping bookings of the same machine, even when two users book at the same time.
5. Implement the DDL and DML required by the course: CREATE, ALTER, DROP, INSERT, UPDATE, DELETE, SELECT with joins, subqueries, set operations, aggregates and views.
6. Normalise the data step by step (1NF → BCNF) and prove lossless-join and dependency preservation.
7. Test the database with valid and invalid inputs and record expected vs actual behaviour.

## 1.5 Scope

| In scope | Out of scope |
|---|---|
| Customers (individual, company, government) | GST / tax invoices |
| Staff with roles and reporting hierarchy; depots | Weekly / monthly tariffs |
| Equipment categories, models (price list), physical units | Operator, transport and fuel charges |
| Availability check for any date range | Online payment gateway |
| Bookings with one or more machines; cancellation | Multiple currencies |
| Security deposits (collect, refund, retain, forfeit) | Any frontend / web application |
| Payments (methods, statuses, no overpayment) | |
| Returns (on time, early, late, damaged, partial) | |
| Maintenance (scheduled, in progress, completed) | |
| Reports through SQL queries and views | |

## 1.6 Limitations

- **Daily pricing only.** Charge = agreed daily rate × rental days (inclusive dates). An early return is still billed for the booked period.
- **One rental period per booking.** All machines in a booking share the same dates, although they can be returned on different days.
- **Usage-based servicing** counts rental days, not engine hours.
- **Fixed demo date.** The business "today" is fixed at **20 November 2026** (table `system_settings`), so demo scenarios such as "overdue" stay correct whenever the scripts are run.
- Users with full table privileges can still edit tables directly. The core rules are nevertheless protected by constraints and triggers.

<div class="pagebreak"></div>

# 2. Learning Outcomes

The project demonstrates the following DBMS concepts and practical skills from the course syllabus (24CSE0209):

| Course outcome | Concepts demonstrated | Where in this document |
|---|---|---|
| **CLO01** Concepts, ER modelling, relational model, keys, constraints | entities, attributes (simple, composite, derived, key), relationships with cardinality (1:1, 1:M, M:N) and participation, recursive relationship, associative entity, ER-to-relational mapping, PK, FK, candidate and composite keys | Sections 5, 6 |
| **CLO02** SQL and relational algebra | DDL (CREATE, ALTER, DROP, TRUNCATE, RENAME), DML (INSERT, UPDATE, DELETE), SELECT with WHERE / ORDER BY / DISTINCT / LIMIT, aggregate functions, GROUP BY / HAVING, INNER / LEFT / RIGHT / FULL OUTER (equivalent) / SELF / CROSS joins, nested and correlated subqueries, EXISTS / NOT EXISTS, UNION and the MySQL equivalents of INTERSECT and MINUS, views and operations on views, relational-algebra equivalents of queries | Section 7 |
| **CLO03** Functional dependencies and normalization | FD types, Armstrong's axioms, attribute closure, candidate keys, anomalies, 1NF, 2NF, 3NF, BCNF, decomposition, lossless join, dependency preservation | Section 8 |
| **CLO04** MySQL stored programs | stored procedures with IN / OUT parameters, functions, variables, IF / WHILE / LOOP, cursors, error handlers (SIGNAL / RESIGNAL), BEFORE / AFTER triggers | Section 7.15 |
| **CLO05** Transactions, concurrency, indexing | START TRANSACTION / COMMIT / ROLLBACK, ACID, row locking to prevent double booking, indexes | Section 7.16 |
| **CLO06** Practical database work | creating the database and tables with constraints, inserting realistic data, executing and verifying queries in MySQL Workbench, testing with valid and invalid inputs | Sections 7, 9 |

**Practical skills gained**
- Designing a schema from a business description, then turning the ER diagram into tables.
- Choosing data types (`DECIMAL` for money, `DATE` for periods, `ENUM` for fixed status lists) and constraints for each column.
- Writing and organising SQL scripts so that the whole database can be rebuilt from one file in MySQL Workbench.
- Reading MySQL error codes (1062, 1048, 1452, 1451, 3819 …) and understanding which constraint produced them.
- Testing a database systematically with expected vs actual results.

<div class="pagebreak"></div>

# 3. Scope and Functional Requirements

## 3.1 Major modules

| # | Module | What it does | Main tables / objects |
|---|---|---|---|
| M1 | **Customer Management** | Register, update and deactivate customers; validate phone, PIN code and e-mail; classify customers as individual, company or government | `customers` |
| M2 | **Staff & Depot Management** | Keep employees with roles (manager, rental agent, technician, accountant) and the reporting hierarchy; keep the three yards | `staff`, `depots` |
| M3 | **Equipment Catalogue & Inventory** | Categories, models with list prices and deposits, and every physical machine with asset tag, serial number, yard and condition; retire old machines; show each machine's current state | `equipment_categories`, `equipment_models`, `equipment_units`, view `vw_equipment_inventory` |
| M4 | **Availability & Booking** | Find machines free for a date range; book one or more machines in one all-or-nothing operation; stop double booking; cancel bookings | `bookings`, `booking_items`, `sp_check_availability`, `sp_create_booking`, `sp_cancel_booking`, trigger `trg_booking_items_bi` |
| M5 | **Rental Operations (Handover & Returns)** | Hand machines over after the deposit is paid; record returns (on time, early, late, damaged, partial); compute late fees; complete the booking automatically | `equipment_returns`, `sp_start_rental`, `sp_return_equipment`, triggers on returns |
| M6 | **Payments & Security Deposits** | Record payments by method; block overpayment; collect, refund, retain or forfeit deposits | `payments`, `security_deposits`, `sp_record_payment`, `sp_collect_deposit`, `sp_settle_deposit` |
| M7 | **Maintenance Management** | Schedule, start and complete preventive, corrective and inspection jobs; block bookings during maintenance; show machines due for service | `maintenance_records`, `sp_schedule_maintenance`, view `vw_maintenance_summary` |
| M8 | **Reports & Views** | Inventory, active and overdue rentals, booking finances, customer history, revenue per machine, pending refunds | 8 views, `sql/05_advanced_queries.sql` |
| M9 | **Audit & Configuration** | Log every booking status change; keep the business date and late-fee policy | `booking_status_log`, `system_settings` |

## 3.2 Functional requirement tables

**M1 Customer Management**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR1.1 | Store each customer's type, name, organisation, phone, e-mail, address (street, city, state, PIN) and registration date | `customers` | data dictionary 6.4, Fig. 7.11 |
| FR1.2 | Phone must be +91 followed by 10 digits; PIN must be 6 digits not starting with 0; e-mail must look valid | CHECK constraints | T16, T17, T29 |
| FR1.3 | Phone and e-mail must be unique | UNIQUE | T03, T30 |
| FR1.4 | A company or government customer must have an organisation name | CHECK `chk_customers_org` | integrity suite IT13 |
| FR1.5 | Registration date defaults to today; new customers are active by default | DEFAULT | T24 |
| FR1.6 | A customer with bookings cannot be deleted (only deactivated) | FK ON DELETE RESTRICT | T33 |

**M2 Staff & Depot Management**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR2.1 | Store staff with role, contact details, hire date and manager | `staff` (self FK `manager_id`) | Fig. 7.21 (SELF JOIN) |
| FR2.2 | If a manager or technician is removed, references to them become NULL | ON DELETE SET NULL | T34 |
| FR2.3 | Store depots with unique names | `depots` | T01 |

**M3 Equipment Catalogue & Inventory**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR3.1 | Categories contain models; models contain physical units | FKs category → model → unit | Fig. 7.18 (LEFT JOIN) |
| FR3.2 | Asset tag and serial number unique; (manufacturer, model name) unique | UNIQUE keys | T04, T05 |
| FR3.3 | Daily rate > 0; deposit ≥ 0 | CHECK | T18 |
| FR3.4 | A RETIRED unit must have a retired date | CHECK | T21 |
| FR3.5 | Show the current state of every machine (available / reserved / on rent / in maintenance / retired), derived and not stored | view `vw_equipment_inventory` | Fig. 7.35 |

**M4 Availability & Booking**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR4.1 | List machines free on every day of a requested period | `sp_check_availability`, query B3 | Fig. 7.36 |
| FR4.2 | Create a booking for several machines in one transaction; if any machine is busy, nothing is booked | `sp_create_booking` (transaction + handler) | Fig. 7.37, test BR09/BR10 |
| FR4.3 | A machine cannot be in two overlapping bookings (also under concurrent use) | trigger `trg_booking_items_bi` + row lock | Fig. 7.38, T35 |
| FR4.4 | A machine in maintenance or retired cannot be booked | `fn_unit_conflict` | T36, BR11, BR14 |
| FR4.5 | Return date cannot be before start date; rental ≤ 180 days | CHECK + trigger | IT16, BR17, BR19 |
| FR4.6 | The agreed price is frozen when the booking is made | `booking_items.agreed_daily_rate` | Fig. 8.1, FT04 |
| FR4.7 | Only RESERVED bookings can be cancelled; cancelled bookings block nothing | `sp_cancel_booking` | BR23–BR28 |

**M5 Rental Operations**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR5.1 | Machines are handed over only after the deposit is collected | trigger `trg_bookings_bu` | BR30–BR32 |
| FR5.2 | Each machine is returned once; machines can come back on different days | UNIQUE `booking_item_id` in returns | T06, T39, BR41–BR43 |
| FR5.3 | Late fee = late days × agreed daily rate × 1.5 | `fn_late_charge`, trigger check | FT28–FT30 |
| FR5.4 | Booking becomes COMPLETED automatically when the last machine returns | trigger `trg_equipment_returns_ai` | BR46 |
| FR5.5 | A machine returned with major damage is scheduled for repair | `sp_return_equipment` | BR47 |

**M6 Payments & Deposits**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR6.1 | Payment amount > 0; non-cash payments need a unique reference | CHECK, UNIQUE | IT17, IT18 |
| FR6.2 | Total received can never exceed total charges | trigger `trg_payments_bi/bu` | T37, FT07, FT08 |
| FR6.3 | Deposit: refunded + retained ≤ collected ≤ required; status must match amounts | CHECK constraints | T20, FT18 |
| FR6.4 | Deposit settled after completion: retain unpaid charges, refund rest | `sp_settle_deposit` | FT26, FT34, FT38 |

**M7 Maintenance**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR7.1 | Maintenance cannot end before it starts | CHECK | T19 |
| FR7.2 | Maintenance cannot overlap a booking or another job of the same machine | `sp_schedule_maintenance`, trigger | BR50–BR53 |
| FR7.3 | New jobs default to SCHEDULED with cost 0 | DEFAULT | T27 |
| FR7.4 | Show which machines are due for preventive service | view `vw_maintenance_summary` | query B18 |

**M8 / M9 Reports, Audit, Configuration**

| ID | Requirement | Implemented by | Verified by |
|---|---|---|---|
| FR8.1 | Financial summary per booking (charges, received, balance) | view `vw_booking_financial_summary` | Fig. 7.34 |
| FR8.2 | Overdue rentals with accrued late fee | view `vw_overdue_rentals` | query B8 |
| FR9.1 | Every booking status change is logged automatically | triggers `trg_bookings_ai/au` | Fig. 7.39 |
| FR9.2 | Only one configuration row may exist | CHECK `settings_id = 1` | IT25 |

<div class="pagebreak"></div>

# 4. Business Rules

## 4.1 Rules and conditions

| ID | Rule | Enforced by |
|---|---|---|
| BR1 | Rental periods are **inclusive**: 10 to 12 November = 3 days = `DATEDIFF(end, start) + 1` | function `fn_rental_days` |
| BR2 | Two periods overlap if `start1 <= end2 AND start2 <= end1`. A machine returned on day *d* can be rented again from day *d+1* | function `fn_unit_conflict` |
| BR3 | A machine cannot be in two overlapping live bookings | trigger + row lock |
| BR4 | A booking with several machines is all or nothing | transaction in `sp_create_booking` |
| BR5 | Booking lifecycle: RESERVED → ACTIVE → COMPLETED, or RESERVED → CANCELLED | trigger `trg_bookings_bu` |
| BR6 | Machines are handed over only after the security deposit is collected | trigger |
| BR7 | Government customers pay no security deposit | `sp_create_booking` |
| BR8 | Rental charge = Σ agreed daily rates × rental days; early return is still billed for the booked period | view, functions |
| BR9 | Late fee = late days × agreed daily rate × 1.5 | `fn_late_charge` |
| BR10 | A deposit can only be settled after all machines are back; the part needed for unpaid charges is retained, the rest refunded | `sp_settle_deposit` |
| BR11 | Payments can never exceed the total charges | trigger |
| BR12 | Maintenance blocks bookings for its whole window; a SCHEDULED job does not make the machine unavailable *today* | `fn_unit_conflict`, view |
| BR13 | Only staff with role TECHNICIAN can be assigned maintenance | trigger |
| BR14 | History is never deleted: customers, machines, bookings and payments with history cannot be deleted (deactivate / retire instead) | FK ON DELETE RESTRICT |
| BR15 | A cancelled booking has no charges and blocks no machine | view, `fn_unit_conflict` |

## 4.2 Data validation and integrity requirements

| Requirement | Columns | Constraint type |
|---|---|---|
| Every row uniquely identified | all `*_id` columns | PRIMARY KEY (AUTO_INCREMENT) |
| References must point to existing rows | 16 foreign keys | FOREIGN KEY |
| No duplicate business identifiers | phone, e-mail, asset_tag, serial_number, depot_name, category_name, reference_no, (manufacturer, model_name), (booking_id, equipment_id) | UNIQUE |
| Mandatory data | names, phones, dates, amounts, statuses | NOT NULL |
| Indian phone format | all phone columns | CHECK `REGEXP '^\+91[6-9][0-9]{9}$'` |
| PIN code format | `customers.pincode` | CHECK `REGEXP '^[1-9][0-9]{5}$'` |
| Positive money | daily_rate, agreed_daily_rate, amount, purchase_cost | CHECK `> 0` |
| Non-negative money | deposits, charges, maintenance cost | CHECK `>= 0` |
| Valid periods | expected_return_date ≥ start_date ≥ booking_date; scheduled_end ≥ scheduled_start | CHECK |
| Consistent statuses | deposit status vs amounts; maintenance status vs actual dates; cancellation needs date and reason; RETIRED needs retired_date | CHECK |
| Fixed value lists | customer_type, staff_role, statuses, payment methods | ENUM |
| Sensible defaults | registration_date = today, is_active = TRUE, booking_status = 'RESERVED', deposit_status = 'PENDING', maintenance_status = 'SCHEDULED', amounts = 0.00, condition = 'GOOD' | DEFAULT |
| Multi-table rules | BR3, BR5, BR6, BR11, BR13 | TRIGGERS |

<div class="pagebreak"></div>

# 5. ER Model and Relational Schema

## 5.1 Entities and attributes

PK = primary key (underlined in the ER diagram). FK columns are listed under 5.2 because, in the ER model, they are relationships rather than attributes.

| Entity | Attributes | Primary key |
|---|---|---|
| CUSTOMER | customer_type, full_name, organisation_name, phone, email, **address** (composite: address_line, city, state, pincode), registration_date, is_active | customer_id |
| STAFF | full_name, staff_role, phone, email, hire_date, is_active | staff_id |
| DEPOT | depot_name, city, state, phone | depot_id |
| EQUIPMENT_CATEGORY | category_name, description | category_id |
| EQUIPMENT_MODEL | manufacturer, model_name, capacity_spec, engine_power_hp, fuel_type, daily_rate, deposit_per_unit, service_interval_rental_days | model_id |
| EQUIPMENT_UNIT | asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost, condition_rating, lifecycle_status, retired_date, *current_state (derived)* | equipment_id |
| BOOKING | booking_date, start_date, expected_return_date, booking_status, site_address, cancelled_date, cancellation_reason, *rental_days (derived)* | booking_id |
| BOOKING_ITEM (associative) | agreed_daily_rate | booking_item_id |
| SECURITY_DEPOSIT | required_amount, collected_amount, collected_date, refunded_amount, retained_amount, settled_date, retention_reason, deposit_status | deposit_id |
| PAYMENT | amount, payment_date, payment_method, payment_type, payment_status, reference_no | payment_id |
| EQUIPMENT_RETURN | return_date, return_condition, late_charge, damage_charge, damage_description, return_notes | return_id |
| MAINTENANCE_RECORD | maintenance_type, maintenance_status, scheduled_start, scheduled_end, actual_start, actual_end, maintenance_cost, description | maintenance_id |
| BOOKING_STATUS_LOG | old_status, new_status, changed_at, changed_by | log_id |
| SYSTEM_SETTINGS | business_date, late_fee_multiplier, max_rental_days | settings_id |

**Candidate keys** (besides the PK): customers.phone, customers.email; staff.phone, staff.email; equipment_units.asset_tag, equipment_units.serial_number; (equipment_models.manufacturer, model_name); (booking_items.booking_id, equipment_id); security_deposits.booking_id; equipment_returns.booking_item_id.

## 5.2 Primary keys and foreign keys

| Table | Foreign key | References | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| staff | manager_id | staff (self) | SET NULL | CASCADE |
| equipment_models | category_id | equipment_categories | RESTRICT | CASCADE |
| equipment_units | model_id | equipment_models | RESTRICT | CASCADE |
| equipment_units | depot_id | depots | RESTRICT | CASCADE |
| bookings | customer_id | customers | RESTRICT | CASCADE |
| bookings | created_by_staff_id | staff | RESTRICT | CASCADE |
| booking_items | booking_id | bookings | RESTRICT | CASCADE |
| booking_items | equipment_id | equipment_units | RESTRICT | CASCADE |
| security_deposits | booking_id (UNIQUE) | bookings | RESTRICT | CASCADE |
| payments | booking_id | bookings | RESTRICT | CASCADE |
| equipment_returns | booking_item_id (UNIQUE) | booking_items | RESTRICT | CASCADE |
| equipment_returns | received_by_staff_id | staff | RESTRICT | CASCADE |
| maintenance_records | equipment_id | equipment_units | RESTRICT | CASCADE |
| maintenance_records | technician_staff_id | staff | SET NULL | CASCADE |
| maintenance_records | related_return_id (UNIQUE) | equipment_returns | RESTRICT | CASCADE |
| booking_status_log | booking_id | bookings | RESTRICT | CASCADE |

**Why these actions?** RESTRICT protects history: a customer or machine with bookings cannot be deleted. SET NULL is used only for optional "who did it" links. CASCADE on update keeps references correct if a key value changes (demonstrated in test T31).

## 5.3 Relationships and cardinalities

| # | Relationship | Type | Participation |
|---|---|---|---|
| R1 | EQUIPMENT_CATEGORY *classifies* EQUIPMENT_MODEL | **1 : M** | model total, category partial (Tower Cranes has none) |
| R2 | EQUIPMENT_MODEL *is type of* EQUIPMENT_UNIT | **1 : M** | unit total |
| R3 | DEPOT *parks* EQUIPMENT_UNIT | **1 : M** | unit total |
| R4 | CUSTOMER *places* BOOKING | **1 : M** | booking total |
| R5 | STAFF *creates* BOOKING | **1 : M** | booking total |
| R6 | BOOKING *rents* EQUIPMENT_UNIT | **M : N**, resolved by associative entity **BOOKING_ITEM** | booking total (≥ 1 machine) |
| R7 | BOOKING *secured by* SECURITY_DEPOSIT | **1 : 1** (0..1: government bookings have none) | deposit total |
| R8 | BOOKING *paid by* PAYMENT | **1 : M** | payment total |
| R9 | BOOKING *audited in* BOOKING_STATUS_LOG | **1 : M** | both total |
| R10 | BOOKING_ITEM *returned via* EQUIPMENT_RETURN | **1 : 1** (0..1: not yet returned) | return total |
| R11 | STAFF *receives* EQUIPMENT_RETURN | **1 : M** | return total |
| R12 | EQUIPMENT_UNIT *undergoes* MAINTENANCE_RECORD | **1 : M** | maintenance total |
| R13 | STAFF *services* MAINTENANCE_RECORD | **1 : M** (optional: NULL = external workshop) | partial |
| R14 | EQUIPMENT_RETURN *repaired by* MAINTENANCE_RECORD | **1 : 1** (both optional) | partial |
| R15 | STAFF *manages* STAFF | **1 : M recursive** | partial |

## 5.4 ER diagram

The conceptual ER diagram below uses **Chen notation**: rectangles for entities, diamonds for relationships, ovals for attributes (key attributes underlined, derived attributes dashed, *address* composite), double lines for total participation, and 1 / M / N for cardinality.

![Figure 5.1 Conceptual ER diagram (Chen notation)](../diagrams/ER_Diagram_Conceptual_Chen.png)

<p class="caption">Figure 5.1 Conceptual ER diagram (Chen notation). Full-size file: <code>diagrams/ER_Diagram_Conceptual_Chen.pdf</code></p>

## 5.5 Relational schema (ER diagram converted to tables)

**Mapping rules applied**

| ER construct | Mapped to |
|---|---|
| Strong entity | table with its own primary key |
| 1 : M relationship | foreign key on the "many" side (e.g. `bookings.customer_id`) |
| 1 : 1 relationship | foreign key + UNIQUE on the optional side (`security_deposits.booking_id`, `equipment_returns.booking_item_id`, `maintenance_records.related_return_id`) |
| M : N relationship | new table `booking_items` with foreign keys to both sides and a composite UNIQUE key |
| Recursive relationship | self-referencing foreign key `staff.manager_id` |
| Composite attribute (address) | separate atomic columns address_line, city, state, pincode |
| Derived attributes | not stored; computed in views (`rental_days`, `current_state`, `balance_due`) |

**Relational schema** (PK underlined, FK in italics)

- SYSTEM_SETTINGS(<u>settings_id</u>, business_date, late_fee_multiplier, max_rental_days)
- DEPOTS(<u>depot_id</u>, depot_name, city, state, phone)
- STAFF(<u>staff_id</u>, full_name, staff_role, phone, email, hire_date, *manager_id*, is_active)
- CUSTOMERS(<u>customer_id</u>, customer_type, full_name, organisation_name, phone, email, address_line, city, state, pincode, registration_date, is_active)
- EQUIPMENT_CATEGORIES(<u>category_id</u>, category_name, description)
- EQUIPMENT_MODELS(<u>model_id</u>, *category_id*, manufacturer, model_name, capacity_spec, engine_power_hp, fuel_type, daily_rate, deposit_per_unit, service_interval_rental_days)
- EQUIPMENT_UNITS(<u>equipment_id</u>, *model_id*, *depot_id*, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost, condition_rating, lifecycle_status, retired_date)
- BOOKINGS(<u>booking_id</u>, *customer_id*, *created_by_staff_id*, booking_date, start_date, expected_return_date, booking_status, site_address, cancelled_date, cancellation_reason)
- BOOKING_ITEMS(<u>booking_item_id</u>, *booking_id*, *equipment_id*, agreed_daily_rate)
- SECURITY_DEPOSITS(<u>deposit_id</u>, *booking_id*, required_amount, collected_amount, collected_date, refunded_amount, retained_amount, settled_date, retention_reason, deposit_status)
- PAYMENTS(<u>payment_id</u>, *booking_id*, amount, payment_date, payment_method, payment_type, payment_status, reference_no)
- EQUIPMENT_RETURNS(<u>return_id</u>, *booking_item_id*, return_date, *received_by_staff_id*, return_condition, late_charge, damage_charge, damage_description, return_notes)
- MAINTENANCE_RECORDS(<u>maintenance_id</u>, *equipment_id*, *technician_staff_id*, *related_return_id*, maintenance_type, maintenance_status, scheduled_start, scheduled_end, actual_start, actual_end, maintenance_cost, description)
- BOOKING_STATUS_LOG(<u>log_id</u>, *booking_id*, old_status, new_status, changed_at, changed_by)

The relational schema diagram (Crow's Foot notation) shows every table, column, key and relationship exactly as implemented in MySQL:

![Figure 5.2 Relational schema diagram](../diagrams/Relational_Schema_Diagram.png)

<p class="caption">Figure 5.2 Relational schema diagram (Crow's Foot notation). Full-size file: <code>diagrams/Relational_Schema_Diagram.pdf</code></p>

**Consistency check.** The ER diagram, relational schema, data dictionary (Section 6) and the actual database all describe the same 14 tables, 112 columns and 16 foreign keys. The data dictionary was generated from the database itself (`information_schema`), and Figure 7.4 shows the constraint counts read from the live database.

<div class="pagebreak"></div>

# 6. Data Dictionary


One data dictionary per table, generated from `information_schema` of the installed `construction_rental_db` database, so data types and constraints match the real database exactly. The descriptions were written by the team.

**Abbreviations.** PK = primary key; FK = foreign key; UQ = unique; NN = NOT NULL; AI = AUTO_INCREMENT; CHK = CHECK constraint; DEF = DEFAULT value.

Every table uses the InnoDB engine and the utf8mb4 character set. All money columns are `DECIMAL`. MySQL stores `BOOLEAN` as `TINYINT(1)` (1 = TRUE, 0 = FALSE).

| # | Table | Purpose | Columns |
|---|---|---|---|
| 1 | `system_settings` | Single-row configuration: the business date used as 'today' by every view and procedure, the late-fee multiplier and the maximum rental length. | 4 |
| 2 | `depots` | Company yards where machines are parked when they are not on rent. | 5 |
| 3 | `staff` | Employees. `manager_id` points to another staff row (recursive relationship, used for the SELF JOIN demo). | 8 |
| 4 | `customers` | Individuals, companies and government bodies that rent machines. | 12 |
| 5 | `equipment_categories` | Broad machine families (Excavators, Cranes, ...). | 3 |
| 6 | `equipment_models` | A type of machine from one manufacturer (e.g. JCB 3DX Super) with its current list price, deposit and service interval. | 10 |
| 7 | `equipment_units` | One physical machine with its own asset tag and serial number. Availability is derived, not stored here. | 11 |
| 8 | `bookings` | Rental agreement header: who rents, for which inclusive period, and the lifecycle status. | 10 |
| 9 | `booking_items` | Junction table resolving BOOKING M:N EQUIPMENT_UNIT; stores the agreed price snapshot. | 4 |
| 10 | `security_deposits` | Refundable deposit for a booking (0 or 1 per booking) and how it was settled. | 10 |
| 11 | `payments` | Money received from customers against rental, late and damage charges. | 8 |
| 12 | `equipment_returns` | Return of one booking item (0 or 1 per item), which supports partial returns. Late and damage charges are fixed here. | 9 |
| 13 | `maintenance_records` | Planned and actual maintenance jobs; SCHEDULED and IN_PROGRESS jobs block bookings. | 12 |
| 14 | `booking_status_log` | Audit trail of booking status changes, written automatically by triggers. | 6 |

## 6.1 Data Dictionary: `system_settings`

**Table name:** `system_settings`  
**Description:** Single-row configuration: the business date used as 'today' by every view and procedure, the late-fee multiplier and the maximum rental length.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `settings_id` | `TINYINT` | NOT NULL; DEFAULT 1; CHECK chk_settings_single_row | **PK** | Always 1 (CHECK) - guarantees a single configuration row |
| `business_date` | `DATE` | NULL allowed | — | Business 'today' (2026-11-20 in the demo); NULL = use the real CURDATE() |
| `late_fee_multiplier` | `DECIMAL(4,2)` | NOT NULL; DEFAULT 1.50; CHECK chk_settings_multiplier | — | Late fee per late day = agreed daily rate x this multiplier (1.50) |
| `max_rental_days` | `SMALLINT` | NOT NULL; DEFAULT 180; CHECK chk_settings_max_days | — | Longest booking allowed, in days (180) |

*CHECK constraints:*

- `chk_settings_max_days`: `(max_rental_days between 1 and 730)`
- `chk_settings_multiplier`: `((late_fee_multiplier >= 1.00) and (late_fee_multiplier <= 5.00))`
- `chk_settings_single_row`: `(settings_id = 1)`

## 6.2 Data Dictionary: `depots`

**Table name:** `depots`  
**Description:** Company yards where machines are parked when they are not on rent.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `depot_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the yard |
| `depot_name` | `VARCHAR(60)` | NOT NULL; UNIQUE (uq_depots_name) | — | Unique yard name |
| `city` | `VARCHAR(60)` | NOT NULL | — | City of the yard |
| `state` | `VARCHAR(60)` | NOT NULL | — | State of the yard |
| `phone` | `VARCHAR(13)` | NOT NULL; CHECK chk_depots_phone | — | Yard contact number, format +91XXXXXXXXXX |

*CHECK constraints:*

- `chk_depots_phone`: `regexp_like(phone,'^\+91[6-9][0-9]{9}$')`

## 6.3 Data Dictionary: `staff`

**Table name:** `staff`  
**Description:** Employees. `manager_id` points to another staff row (recursive relationship, used for the SELF JOIN demo).

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `staff_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the employee |
| `full_name` | `VARCHAR(100)` | NOT NULL | — | Employee name |
| `staff_role` | `ENUM('MANAGER','RENTAL_AGENT','TECHNICIAN','ACCOUNTANT')` | NOT NULL | — | MANAGER, RENTAL_AGENT, TECHNICIAN or ACCOUNTANT - drives business permissions |
| `phone` | `VARCHAR(13)` | NOT NULL; UNIQUE (uq_staff_phone); CHECK chk_staff_phone | — | Unique mobile number |
| `email` | `VARCHAR(100)` | NOT NULL; UNIQUE (uq_staff_email); CHECK chk_staff_email | — | Unique work e-mail |
| `hire_date` | `DATE` | NOT NULL | — | Date of joining |
| `manager_id` | `INT` | NULL allowed | FK → `staff.staff_id` | Staff member this person reports to (NULL for the top manager); SET NULL if the manager row is deleted |
| `is_active` | `TINYINT(1)` | NOT NULL; DEFAULT 1 | — | FALSE = left the company; kept for history instead of deleting |

*Foreign keys:*

- `fk_staff_manager`: `manager_id` → `staff` (ON DELETE SET NULL, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_staff_email`: `(email like '%_@_%._%')`
- `chk_staff_phone`: `regexp_like(phone,'^\+91[6-9][0-9]{9}$')`

## 6.4 Data Dictionary: `customers`

**Table name:** `customers`  
**Description:** Individuals, companies and government bodies that rent machines.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `customer_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the customer |
| `customer_type` | `ENUM('INDIVIDUAL','COMPANY','GOVERNMENT')` | NOT NULL; CHECK chk_customers_org | — | INDIVIDUAL, COMPANY or GOVERNMENT (government customers pay no deposit) |
| `full_name` | `VARCHAR(100)` | NOT NULL | — | Person's name, or contact person for an organisation |
| `organisation_name` | `VARCHAR(150)` | NULL allowed; CHECK chk_customers_org | — | Company / department name; mandatory unless INDIVIDUAL (CHECK) |
| `phone` | `VARCHAR(13)` | NOT NULL; UNIQUE (uq_customers_phone); CHECK chk_customers_phone | — | Unique mobile number +91XXXXXXXXXX (CHECK with REGEXP) |
| `email` | `VARCHAR(100)` | NULL allowed; UNIQUE (uq_customers_email); CHECK chk_customers_email | — | Unique e-mail (optional) |
| `address_line` | `VARCHAR(200)` | NOT NULL | — | Street address (atomic address parts = 1NF) |
| `city` | `VARCHAR(60)` | NOT NULL | — | City |
| `state` | `VARCHAR(60)` | NOT NULL | — | State / UT |
| `pincode` | `CHAR(6)` | NOT NULL; CHECK chk_customers_pincode | — | 6-digit Indian PIN code, cannot start with 0 |
| `registration_date` | `DATE` | NOT NULL; DEFAULT (curdate()) | — | Date the customer was registered |
| `is_active` | `TINYINT(1)` | NOT NULL; DEFAULT 1 | — | FALSE = blocked/deactivated; inactive customers cannot book |

*CHECK constraints:*

- `chk_customers_email`: `((email is null) or (email like '%_@_%._%'))`
- `chk_customers_org`: `((customer_type = 'INDIVIDUAL') or (organisation_name is not null))`
- `chk_customers_phone`: `regexp_like(phone,'^\+91[6-9][0-9]{9}$')`
- `chk_customers_pincode`: `regexp_like(pincode,'^[1-9][0-9]{5}$')`

## 6.5 Data Dictionary: `equipment_categories`

**Table name:** `equipment_categories`  
**Description:** Broad machine families (Excavators, Cranes, ...).

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `category_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the category |
| `category_name` | `VARCHAR(60)` | NOT NULL; UNIQUE (uq_categories_name) | — | Unique category name |
| `description` | `VARCHAR(255)` | NULL allowed | — | What the category is used for |

## 6.6 Data Dictionary: `equipment_models`

**Table name:** `equipment_models`  
**Description:** A type of machine from one manufacturer (e.g. JCB 3DX Super) with its current list price, deposit and service interval.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `model_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the model |
| `category_id` | `INT` | NOT NULL | FK → `equipment_categories.category_id` | Category the model belongs to |
| `manufacturer` | `VARCHAR(60)` | NOT NULL; UNIQUE (uq_models_make_name: manufacturer, model_name) | — | Maker (Caterpillar, JCB, ...); unique together with model_name |
| `model_name` | `VARCHAR(60)` | NOT NULL; UNIQUE (uq_models_make_name: manufacturer, model_name) | — | Model designation |
| `capacity_spec` | `VARCHAR(80)` | NULL allowed | — | Key specification in words (weight, bucket size, kVA ...) |
| `engine_power_hp` | `SMALLINT` | NULL allowed; CHECK chk_models_hp | — | Engine power in horsepower |
| `fuel_type` | `ENUM('DIESEL','PETROL','ELECTRIC')` | NOT NULL; DEFAULT DIESEL | — | DIESEL, PETROL or ELECTRIC |
| `daily_rate` | `DECIMAL(10,2)` | NOT NULL; CHECK chk_models_rate | — | CURRENT list price per day in INR (> 0) |
| `deposit_per_unit` | `DECIMAL(10,2)` | NOT NULL; CHECK chk_models_deposit | — | Security deposit required per unit in INR |
| `service_interval_rental_days` | `SMALLINT` | NOT NULL; DEFAULT 30; CHECK chk_models_interval | — | Preventive service due after this many rental days |

*Foreign keys:*

- `fk_models_category`: `category_id` → `equipment_categories` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_models_deposit`: `(deposit_per_unit >= 0)`
- `chk_models_hp`: `((engine_power_hp is null) or (engine_power_hp > 0))`
- `chk_models_interval`: `(service_interval_rental_days > 0)`
- `chk_models_rate`: `(daily_rate > 0)`

*Composite UNIQUE keys:*

- `uq_models_make_name` (manufacturer, model_name)

## 6.7 Data Dictionary: `equipment_units`

**Table name:** `equipment_units`  
**Description:** One physical machine with its own asset tag and serial number. Availability is derived, not stored here.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `equipment_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the physical machine |
| `model_id` | `INT` | NOT NULL | FK → `equipment_models.model_id` | Which model this machine is |
| `depot_id` | `INT` | NOT NULL | FK → `depots.depot_id` | Home yard of the machine |
| `asset_tag` | `VARCHAR(20)` | NOT NULL; UNIQUE (uq_units_asset_tag) | — | Company asset label, e.g. CER-EXC-001 (unique) |
| `serial_number` | `VARCHAR(40)` | NOT NULL; UNIQUE (uq_units_serial) | — | Manufacturer chassis/serial number (unique) |
| `manufacture_year` | `SMALLINT` | NOT NULL; CHECK chk_units_year | — | Year of manufacture |
| `purchase_date` | `DATE` | NOT NULL; CHECK chk_units_retired | — | Date bought; machine cannot be booked before it |
| `purchase_cost` | `DECIMAL(12,2)` | NOT NULL; CHECK chk_units_cost | — | Purchase price in INR |
| `condition_rating` | `ENUM('EXCELLENT','GOOD','FAIR','POOR')` | NOT NULL; DEFAULT GOOD | — | EXCELLENT, GOOD, FAIR or POOR |
| `lifecycle_status` | `ENUM('ACTIVE','RETIRED')` | NOT NULL; DEFAULT ACTIVE; CHECK chk_units_retired | — | ACTIVE or RETIRED; daily availability is derived, not stored |
| `retired_date` | `DATE` | NULL allowed; CHECK chk_units_retired | — | Required when RETIRED, NULL when ACTIVE (CHECK) |

*Foreign keys:*

- `fk_units_depot`: `depot_id` → `depots` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- `fk_units_model`: `model_id` → `equipment_models` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_units_cost`: `(purchase_cost > 0)`
- `chk_units_retired`: `(((lifecycle_status = 'ACTIVE') and (retired_date is null)) or ((lifecycle_status = 'RETIRED') and (retired_date is not null) and (retired_date >= purchase_date)))`
- `chk_units_year`: `(manufacture_year between 1990 and 2100)`

## 6.8 Data Dictionary: `bookings`

**Table name:** `bookings`  
**Description:** Rental agreement header: who rents, for which inclusive period, and the lifecycle status.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `booking_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the booking |
| `customer_id` | `INT` | NOT NULL | FK → `customers.customer_id` | Customer who rents |
| `created_by_staff_id` | `INT` | NOT NULL | FK → `staff.staff_id` | Agent/manager who made the booking |
| `booking_date` | `DATE` | NOT NULL; CHECK chk_bookings_advance | — | Date the booking was made (start_date >= booking_date) |
| `start_date` | `DATE` | NOT NULL; CHECK chk_bookings_advance; CHECK chk_bookings_period | — | First rental day (inclusive) |
| `expected_return_date` | `DATE` | NOT NULL; CHECK chk_bookings_period | — | Last rental day (inclusive); days = DATEDIFF + 1 |
| `booking_status` | `ENUM('RESERVED','ACTIVE','COMPLETED','CANCELLED')` | NOT NULL; DEFAULT RESERVED; CHECK chk_bookings_cancel | — | RESERVED -> ACTIVE -> COMPLETED, or RESERVED -> CANCELLED |
| `site_address` | `VARCHAR(200)` | NOT NULL | — | Construction site the machines go to |
| `cancelled_date` | `DATE` | NULL allowed; CHECK chk_bookings_cancel | — | Set only for CANCELLED bookings (CHECK) |
| `cancellation_reason` | `VARCHAR(200)` | NULL allowed; CHECK chk_bookings_cancel | — | Mandatory when CANCELLED |

*Foreign keys:*

- `fk_bookings_customer`: `customer_id` → `customers` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- `fk_bookings_staff`: `created_by_staff_id` → `staff` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_bookings_advance`: `(start_date >= booking_date)`
- `chk_bookings_cancel`: `(((booking_status = 'CANCELLED') and (cancelled_date is not null) and (cancellation_reason is not null)) or ((booking_status <> 'CANCELLED') and (cancelled_date is null)))`
- `chk_bookings_period`: `(expected_return_date >= start_date)`

## 6.9 Data Dictionary: `booking_items`

**Table name:** `booking_items`  
**Description:** Junction table resolving BOOKING M:N EQUIPMENT_UNIT; stores the agreed price snapshot.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `booking_item_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the booking line |
| `booking_id` | `INT` | NOT NULL; UNIQUE (uq_booking_items_unit: booking_id, equipment_id) | FK → `bookings.booking_id` | Booking this line belongs to |
| `equipment_id` | `INT` | NOT NULL; UNIQUE (uq_booking_items_unit: booking_id, equipment_id) | FK → `equipment_units.equipment_id` | Physical machine rented; (booking_id, equipment_id) is unique |
| `agreed_daily_rate` | `DECIMAL(10,2)` | NOT NULL; CHECK chk_items_rate | — | Price per day agreed at booking time (historical snapshot) |

*Foreign keys:*

- `fk_items_booking`: `booking_id` → `bookings` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- `fk_items_equipment`: `equipment_id` → `equipment_units` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_items_rate`: `(agreed_daily_rate > 0)`

*Composite UNIQUE keys:*

- `uq_booking_items_unit` (booking_id, equipment_id)

## 6.10 Data Dictionary: `security_deposits`

**Table name:** `security_deposits`  
**Description:** Refundable deposit for a booking (0 or 1 per booking) and how it was settled.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `deposit_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the deposit |
| `booking_id` | `INT` | NOT NULL; UNIQUE (uq_deposits_booking) | FK → `bookings.booking_id` | Booking secured (UNIQUE -> at most one deposit per booking) |
| `required_amount` | `DECIMAL(12,2)` | NOT NULL; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg | — | Sum of model deposits at booking time |
| `collected_amount` | `DECIMAL(12,2)` | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_status | — | Money actually received (0 until collected) |
| `collected_date` | `DATE` | NULL allowed; CHECK chk_deposits_dates; CHECK chk_deposits_status | — | When it was collected |
| `refunded_amount` | `DECIMAL(12,2)` | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_status | — | Returned to the customer |
| `retained_amount` | `DECIMAL(12,2)` | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_retention; CHECK chk_deposits_status | — | Kept to cover late/damage/unpaid charges |
| `settled_date` | `DATE` | NULL allowed; CHECK chk_deposits_dates; CHECK chk_deposits_status | — | When the deposit was refunded/retained |
| `retention_reason` | `VARCHAR(200)` | NULL allowed; CHECK chk_deposits_retention | — | Why money was retained (mandatory if retained > 0) |
| `deposit_status` | `ENUM('PENDING','HELD','REFUNDED','PARTIALLY_REFUNDED','FORFEITED','CANCELLED')` | NOT NULL; DEFAULT PENDING; CHECK chk_deposits_status | — | PENDING, HELD, REFUNDED, PARTIALLY_REFUNDED, FORFEITED or CANCELLED - must match the amounts (CHECK) |

*Foreign keys:*

- `fk_deposits_booking`: `booking_id` → `bookings` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_deposits_balance`: `((collected_amount <= required_amount) and ((refunded_amount + retained_amount) <= collected_amount))`
- `chk_deposits_dates`: `((settled_date is null) or (collected_date is null) or (settled_date >= collected_date))`
- `chk_deposits_nonneg`: `((required_amount > 0) and (collected_amount >= 0) and (refunded_amount >= 0) and (retained_amount >= 0))`
- `chk_deposits_retention`: `((retained_amount = 0) or (retention_reason is not null))`
- `chk_deposits_status`: `(((deposit_status = 'PENDING') and (collected_amount = 0) and (refunded_amount = 0) and (retained_amount = 0) and (settled_date is null)) or ((deposit_status = 'CANCELLED') and (collected_amount = 0) and (refunded_amount = 0) and (retained_amount = 0)) or ((deposit_status = 'HELD') and (collected_amount > 0) and (collected_date is not null) and (refunded_amount = 0) and (retained_amount = 0) and (settled_date is null)) or ((deposit_status = 'REFUNDED') and (collected_amount > 0) and (refunded_amount = collected_amount) and (retained_amount = 0) and (settled_date is not null)) or ((deposit_status = 'PARTIALLY_REFUNDED') and (refunded_amount > 0) and (retained_amount > 0) and ((refunded_amount + retained_amount) = collected_amount) and (settled_date is not null)) or ((deposit_status = 'FORFEITED') and (collected_amount > 0) and (retained_amount = collected_amount) and (refunded_amount = 0) and (settled_date is not null)))`

## 6.11 Data Dictionary: `payments`

**Table name:** `payments`  
**Description:** Money received from customers against rental, late and damage charges.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `payment_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the payment |
| `booking_id` | `INT` | NOT NULL | FK → `bookings.booking_id` | Booking being paid for |
| `amount` | `DECIMAL(12,2)` | NOT NULL; CHECK chk_payments_amount | — | Amount in INR (> 0) |
| `payment_date` | `DATE` | NOT NULL | — | Date received |
| `payment_method` | `ENUM('CASH','UPI','CARD','BANK_TRANSFER','CHEQUE')` | NOT NULL; CHECK chk_payments_reference | — | CASH, UPI, CARD, BANK_TRANSFER or CHEQUE |
| `payment_type` | `ENUM('ADVANCE','BALANCE','LATE_FEE','DAMAGE')` | NOT NULL | — | ADVANCE, BALANCE, LATE_FEE or DAMAGE (purpose) |
| `payment_status` | `ENUM('PENDING','COMPLETED','FAILED','REFUNDED')` | NOT NULL; DEFAULT COMPLETED | — | PENDING, COMPLETED, FAILED or REFUNDED - only COMPLETED counts as received |
| `reference_no` | `VARCHAR(40)` | NULL allowed; UNIQUE (uq_payments_reference); CHECK chk_payments_reference | — | UPI/NEFT/cheque reference; unique; required unless CASH |

*Foreign keys:*

- `fk_payments_booking`: `booking_id` → `bookings` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_payments_amount`: `(amount > 0)`
- `chk_payments_reference`: `((payment_method = 'CASH') or (reference_no is not null))`

## 6.12 Data Dictionary: `equipment_returns`

**Table name:** `equipment_returns`  
**Description:** Return of one booking item (0 or 1 per item), which supports partial returns. Late and damage charges are fixed here.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `return_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the return |
| `booking_item_id` | `INT` | NOT NULL; UNIQUE (uq_returns_item) | FK → `booking_items.booking_item_id` | Line returned (UNIQUE -> a machine is returned once per booking) |
| `return_date` | `DATE` | NOT NULL | — | Actual return date |
| `received_by_staff_id` | `INT` | NOT NULL | FK → `staff.staff_id` | Staff member who inspected the machine |
| `return_condition` | `ENUM('GOOD','MINOR_DAMAGE','MAJOR_DAMAGE')` | NOT NULL; DEFAULT GOOD; CHECK chk_returns_damage | — | GOOD, MINOR_DAMAGE or MAJOR_DAMAGE |
| `late_charge` | `DECIMAL(12,2)` | NOT NULL; DEFAULT 0.00; CHECK chk_returns_charges | — | late days x agreed rate x multiplier, fixed at return time |
| `damage_charge` | `DECIMAL(12,2)` | NOT NULL; DEFAULT 0.00; CHECK chk_returns_charges; CHECK chk_returns_damage | — | Repair cost charged to the customer (0 if GOOD) |
| `damage_description` | `VARCHAR(255)` | NULL allowed; CHECK chk_returns_damage | — | What was damaged (required if not GOOD) |
| `return_notes` | `VARCHAR(255)` | NULL allowed | — | Free-text remarks |

*Foreign keys:*

- `fk_returns_item`: `booking_item_id` → `booking_items` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- `fk_returns_staff`: `received_by_staff_id` → `staff` (ON DELETE RESTRICT, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_returns_charges`: `((late_charge >= 0) and (damage_charge >= 0))`
- `chk_returns_damage`: `(((return_condition = 'GOOD') and (damage_charge = 0)) or ((return_condition <> 'GOOD') and (damage_description is not null)))`

## 6.13 Data Dictionary: `maintenance_records`

**Table name:** `maintenance_records`  
**Description:** Planned and actual maintenance jobs; SCHEDULED and IN_PROGRESS jobs block bookings.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `maintenance_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the job |
| `equipment_id` | `INT` | NOT NULL | FK → `equipment_units.equipment_id` | Machine being maintained |
| `technician_staff_id` | `INT` | NULL allowed | FK → `staff.staff_id` | In-house technician; NULL = external workshop |
| `related_return_id` | `INT` | NULL allowed; UNIQUE (uq_maintenance_return) | FK → `equipment_returns.return_id` | Return whose damage this job repairs (optional, unique) |
| `maintenance_type` | `ENUM('PREVENTIVE','CORRECTIVE','INSPECTION')` | NOT NULL | — | PREVENTIVE, CORRECTIVE or INSPECTION |
| `maintenance_status` | `ENUM('SCHEDULED','IN_PROGRESS','COMPLETED','CANCELLED')` | NOT NULL; DEFAULT SCHEDULED; CHECK chk_maint_status_dates | — | SCHEDULED, IN_PROGRESS, COMPLETED or CANCELLED |
| `scheduled_start` | `DATE` | NOT NULL; CHECK chk_maint_sched_period | — | Planned first day |
| `scheduled_end` | `DATE` | NOT NULL; CHECK chk_maint_sched_period | — | Planned last day |
| `actual_start` | `DATE` | NULL allowed; CHECK chk_maint_actual_period; CHECK chk_maint_status_dates | — | Real start (set when IN_PROGRESS) |
| `actual_end` | `DATE` | NULL allowed; CHECK chk_maint_actual_period; CHECK chk_maint_status_dates | — | Real finish (set when COMPLETED) |
| `maintenance_cost` | `DECIMAL(10,2)` | NOT NULL; DEFAULT 0.00; CHECK chk_maint_cost | — | Cost to the company in INR |
| `description` | `VARCHAR(255)` | NOT NULL | — | Work done / planned |

*Foreign keys:*

- `fk_maint_equipment`: `equipment_id` → `equipment_units` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- `fk_maint_return`: `related_return_id` → `equipment_returns` (ON DELETE RESTRICT, ON UPDATE CASCADE)
- `fk_maint_technician`: `technician_staff_id` → `staff` (ON DELETE SET NULL, ON UPDATE CASCADE)

*CHECK constraints:*

- `chk_maint_actual_period`: `((actual_end is null) or (actual_end >= actual_start))`
- `chk_maint_cost`: `(maintenance_cost >= 0)`
- `chk_maint_sched_period`: `(scheduled_end >= scheduled_start)`
- `chk_maint_status_dates`: `(((maintenance_status in ('SCHEDULED','CANCELLED')) and (actual_start is null) and (actual_end is null)) or ((maintenance_status = 'IN_PROGRESS') and (actual_start is not null) and (actual_end is null)) or ((maintenance_status = 'COMPLETED') and (actual_start is not null) and (actual_end is not null)))`

## 6.14 Data Dictionary: `booking_status_log`

**Table name:** `booking_status_log`  
**Description:** Audit trail of booking status changes, written automatically by triggers.

| Column Name | Data Type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| `log_id` | `INT` | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the log entry |
| `booking_id` | `INT` | NOT NULL | FK → `bookings.booking_id` | Booking whose status changed |
| `old_status` | `VARCHAR(20)` | NULL allowed | — | Previous status (NULL for the first entry) |
| `new_status` | `VARCHAR(20)` | NOT NULL | — | New status |
| `changed_at` | `DATETIME` | NOT NULL; DEFAULT (CURRENT_TIMESTAMP) | — | Timestamp of the change |
| `changed_by` | `VARCHAR(100)` | NOT NULL | — | MySQL account that made the change (CURRENT_USER()) |

*Foreign keys:*

- `fk_log_booking`: `booking_id` → `bookings` (ON DELETE RESTRICT, ON UPDATE CASCADE)

<div class="pagebreak"></div>

# 7. Database Implementation

The database is implemented with SQL scripts executed in MySQL Workbench. `sql/00_master_setup.sql` builds everything in one run: it is the concatenation of the scripts below, in dependency order.

| Script | Content |
|---|---|
| `01_create_database.sql` | CREATE DATABASE, 14 × CREATE TABLE with all constraints, CREATE INDEX, ALTER TABLE (two foreign keys) |
| `02_seed_data.sql` | INSERT of 284 realistic sample rows (Indian customers, INR prices, real machine models) |
| `03_basic_queries.sql` | SELECT, WHERE, ORDER BY, DISTINCT, LIMIT, LIKE, IN, BETWEEN, IS NULL, aggregates, GROUP BY, HAVING, INSERT, UPDATE, DELETE |
| `04_joins_and_subqueries.sql` | INNER, LEFT, RIGHT, FULL OUTER (equivalent), SELF and CROSS joins; nested, correlated, EXISTS, ANY/ALL subqueries; UNION, INTERSECT and MINUS equivalents |
| `05_advanced_queries.sql` | 25 business reports |
| `06_views.sql` | 8 views |
| `07_procedures_functions.sql` | 7 functions, 14 stored procedures (incl. cursors and error handlers) |
| `08_triggers.sql` | 12 triggers |
| `09_transactions.sql` | transactions, COMMIT, ROLLBACK, SAVEPOINT (ACID) |
| `13_ddl_alter_drop_and_views.sql` | ALTER, RENAME, TRUNCATE, DROP; operations on views |
| `14_integrity_validation_tests.sql` | 39 integrity tests with valid and invalid inputs |
| `15_normalization_demo.sql` | FD checks, lossless and lossy decomposition on the real data |

## 7.1 Creating the database

```sql
DROP DATABASE IF EXISTS construction_rental_db;      -- DROP: clean re-install
CREATE DATABASE construction_rental_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE construction_rental_db;
```

![Figure 7.1](../submission/07_Screenshots/s00_master_setup.jpg)

<p class="caption">Figure 7.1 Executing <code>00_master_setup.sql</code> in MySQL Workbench. 131 statements succeed (green ticks); the final result confirms 14 tables, 8 views, 21 stored routines and 12 triggers.</p>

![Figure 7.2](../submission/07_Screenshots/s01_show_tables.jpg)

<p class="caption">Figure 7.2 <code>SHOW FULL TABLES</code>: the 14 base tables and 8 views of <code>construction_rental_db</code>.</p>

## 7.2 Creating tables (CREATE TABLE)

Every table is created with its primary key, foreign keys, data types and constraints. Example, the `bookings` table:

```sql
CREATE TABLE bookings (
    booking_id            INT           NOT NULL AUTO_INCREMENT,
    customer_id           INT           NOT NULL,
    created_by_staff_id   INT           NOT NULL,
    booking_date          DATE          NOT NULL,
    start_date            DATE          NOT NULL,
    expected_return_date  DATE          NOT NULL,
    booking_status        ENUM('RESERVED','ACTIVE','COMPLETED','CANCELLED') NOT NULL DEFAULT 'RESERVED',
    site_address          VARCHAR(200)  NOT NULL,
    cancelled_date        DATE          NULL,
    cancellation_reason   VARCHAR(200)  NULL,
    CONSTRAINT pk_bookings PRIMARY KEY (booking_id),
    CONSTRAINT chk_bookings_period  CHECK (expected_return_date >= start_date),
    CONSTRAINT chk_bookings_advance CHECK (start_date >= booking_date),
    CONSTRAINT chk_bookings_cancel  CHECK (
        (booking_status =  'CANCELLED' AND cancelled_date IS NOT NULL AND cancellation_reason IS NOT NULL) OR
        (booking_status <> 'CANCELLED' AND cancelled_date IS NULL)),
    CONSTRAINT fk_bookings_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bookings_staff FOREIGN KEY (created_by_staff_id)
        REFERENCES staff (staff_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;
```

![Figure 7.3](../submission/07_Screenshots/s02_describe_table.jpg)

<p class="caption">Figure 7.3 <code>DESCRIBE bookings</code> shows the created structure: PRI and MUL keys, NOT NULL columns, the ENUM status with DEFAULT 'RESERVED' and AUTO_INCREMENT.</p>

## 7.3 Primary keys, foreign keys and the UNIQUE, NOT NULL, CHECK and DEFAULT constraints

| Constraint | Example from the schema |
|---|---|
| PRIMARY KEY | `CONSTRAINT pk_customers PRIMARY KEY (customer_id)` |
| FOREIGN KEY | `CONSTRAINT fk_units_model FOREIGN KEY (model_id) REFERENCES equipment_models (model_id) ON DELETE RESTRICT ON UPDATE CASCADE` |
| UNIQUE | `CONSTRAINT uq_units_serial UNIQUE (serial_number)`; composite `UNIQUE (booking_id, equipment_id)` |
| NOT NULL | `full_name VARCHAR(100) NOT NULL` |
| CHECK | `CHECK (phone REGEXP '^\\+91[6-9][0-9]{9}$')`, `CHECK (daily_rate > 0)`, `CHECK (refunded_amount + retained_amount <= collected_amount)` |
| DEFAULT | `registration_date DATE NOT NULL DEFAULT (CURRENT_DATE)`, `is_active BOOLEAN NOT NULL DEFAULT TRUE`, `deposit_status … DEFAULT 'PENDING'` |

![Figure 7.4](../submission/07_Screenshots/s03_constraints.jpg)

<p class="caption">Figure 7.4 Constraints read from the live database: 14 PRIMARY KEY, 16 FOREIGN KEY, 14 UNIQUE and 34 CHECK constraints.</p>

## 7.4 Modifying table structure (ALTER TABLE)

ALTER TABLE is used in the creation script itself, to add the two foreign keys that are easiest to define once the tables exist:

```sql
ALTER TABLE staff
    ADD CONSTRAINT fk_staff_manager FOREIGN KEY (manager_id)
        REFERENCES staff (staff_id) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE maintenance_records
    ADD CONSTRAINT fk_maint_return FOREIGN KEY (related_return_id)
        REFERENCES equipment_returns (return_id) ON DELETE RESTRICT ON UPDATE CASCADE;
```

All other forms of ALTER TABLE are demonstrated on the `depots` table (script `13_ddl_alter_drop_and_views.sql`). The structure is restored at the end.

![Figure 7.5](../submission/07_Screenshots/s04_alter_table.jpg)

<p class="caption">Figure 7.5 ALTER TABLE … ADD COLUMN (existing rows get NULL or the DEFAULT 5000), MODIFY COLUMN (new data type), RENAME COLUMN, ALTER COLUMN … SET DEFAULT, ADD CONSTRAINT … CHECK and ADD INDEX, followed by an UPDATE that uses the new columns.</p>

![Figure 7.6](../submission/07_Screenshots/s05_alter_describe.jpg)

<p class="caption">Figure 7.6 Structure after ALTER: the two new columns with their defaults and the new index on <code>city</code> (MUL).</p>

![Figure 7.7](../submission/07_Screenshots/s06_alter_check_error.jpg)

<p class="caption">Figure 7.7 The CHECK constraint added by ALTER TABLE works immediately: a yard of 10 m² is rejected with Error 3819.</p>

![Figure 7.8](../submission/07_Screenshots/s07_alter_revert.jpg)

<p class="caption">Figure 7.8 ALTER TABLE … DROP CHECK, DROP INDEX, DROP COLUMN (several changes in one statement) restore the original five columns.</p>

## 7.5 DROP, TRUNCATE and RENAME

```sql
DROP DATABASE IF EXISTS construction_rental_db;   -- in 01_create_database.sql
DROP TABLE price_revisions_2027;                  -- drop a table
DROP TABLE IF EXISTS price_revisions_2027;        -- no error if already gone
TRUNCATE TABLE price_revisions_2027;              -- remove all rows, keep structure
ALTER TABLE price_revision_staging RENAME TO price_revisions_2027;
ALTER TABLE price_revisions_2027 DROP FOREIGN KEY fk_price_revision_model;
DROP VIEW vw_active_customers;                    -- section 7.14
```

![Figure 7.9](../submission/07_Screenshots/s08_create_truncate_drop.jpg)

<p class="caption">Figure 7.9 A staging table is created (with PK, FK, CHECK, DEFAULT), filled, renamed, truncated, its foreign key dropped and the table dropped. DROP TABLE IF EXISTS then gives only a warning (yellow), and <code>SHOW TABLES LIKE 'price%'</code> returns nothing.</p>

## 7.6 Inserting meaningful sample records (INSERT)

The seed script inserts realistic, fictional Indian data: 18 customers (individuals, companies, government departments) with +91 phone numbers and real PIN codes; 17 real machine models (JCB 3DX Super, CAT 320, Komatsu PC200-8, Tata Hitachi EX 200LC, ACE 14XW, Volvo SD110, Kirloskar and Cummins generators …) with INR prices; 32 physical machines; and 26 bookings that cover 15 business scenarios, including completed, active, overdue, partially returned, future, cancelled, late return, damaged return, and deposits refunded, retained and forfeited.

```sql
INSERT INTO equipment_models (model_id, category_id, manufacturer, model_name, capacity_spec,
                              engine_power_hp, fuel_type, daily_rate, deposit_per_unit, service_interval_rental_days)
VALUES (1, 1, 'Caterpillar', 'CAT 320', '20 t operating weight, 1.0 m3 bucket', 160, 'DIESEL', 15000.00, 75000.00, 30),
       (4, 2, 'JCB', '3DX Super', '1.1 m3 loader, 0.26 m3 backhoe', 76, 'DIESEL', 5500.00, 30000.00, 30);
```

![Figure 7.10](../submission/07_Screenshots/s09_row_counts.jpg)

<p class="caption">Figure 7.10 Number of sample records in each table after loading the seed data.</p>

![Figure 7.11](../submission/07_Screenshots/s10_insert.jpg)

<p class="caption">Figure 7.11 INSERT of a new customer inside a transaction: the row receives its AUTO_INCREMENT id and the DEFAULT values (registration_date = today, is_active = 1), then ROLLBACK undoes it.</p>

## 7.7 UPDATE and DELETE

![Figure 7.12](../submission/07_Screenshots/s11_update.jpg)

<p class="caption">Figure 7.12 UPDATE of a customer's e-mail and city (1 row affected, visible in the SELECT), then ROLLBACK.</p>

![Figure 7.13](../submission/07_Screenshots/s12_delete.jpg)

<p class="caption">Figure 7.13 DELETE of a customer who has no bookings: 18 customers before, 17 after, then ROLLBACK. A customer WITH bookings cannot be deleted (Figure 9.5).</p>

## 7.8 SELECT with WHERE and ORDER BY

```sql
SELECT customer_id, organisation_name, full_name AS contact_person, city
FROM customers
WHERE customer_type = 'COMPANY' AND state = 'Punjab' AND is_active = TRUE
ORDER BY organisation_name;
```
Relational algebra: π<sub>id, org, name, city</sub>(σ<sub>type='COMPANY' ∧ state='Punjab' ∧ active</sub>(customers))

![Figure 7.14](../submission/07_Screenshots/s13_select_where_order.jpg)

<p class="caption">Figure 7.14 Active company customers in Punjab, sorted by name: 7 rows.</p>

## 7.9 Aggregate functions: COUNT, SUM, AVG, MIN, MAX

![Figure 7.15](../submission/07_Screenshots/s14_aggregates.jpg)

<p class="caption">Figure 7.15 Statistics of completed payments: 25 payments, ₹33,85,300 received, average ₹1,35,412, smallest ₹7,800, largest ₹4,00,000.</p>

## 7.10 GROUP BY and HAVING

![Figure 7.16](../submission/07_Screenshots/s15_group_by_having.jpg)

<p class="caption">Figure 7.16 Models in which the company has invested more than ₹1 crore. GROUP BY forms one group per model, and HAVING filters the groups (WHERE would filter rows before grouping).</p>

## 7.11 Joins

**INNER JOIN** returns only matching rows.

![Figure 7.17](../submission/07_Screenshots/s16_inner_join.jpg)

<p class="caption">Figure 7.17 INNER JOIN of bookings with customers and staff: 26 bookings, each with its customer and the agent who made it.</p>

**LEFT JOIN** keeps every row of the left table; unmatched columns become NULL.

![Figure 7.18](../submission/07_Screenshots/s17_left_join.jpg)

<p class="caption">Figure 7.18 LEFT JOIN: all 12 categories, including <i>Tower Cranes</i> with 0 models, which an INNER JOIN would drop.</p>

**RIGHT JOIN** keeps every row of the right table.

![Figure 7.19](../submission/07_Screenshots/s18_right_join.jpg)

<p class="caption">Figure 7.19 RIGHT JOIN: all 32 machines with how many times each was booked; never-booked machines show 0.</p>

**FULL OUTER JOIN equivalent.** MySQL has no FULL OUTER JOIN, so it is written as LEFT JOIN UNION RIGHT JOIN:

```sql
SELECT t.full_name AS technician, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
LEFT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id
UNION
SELECT t.full_name, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
RIGHT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id;
```

![Figure 7.20](../submission/07_Screenshots/s19_full_outer_join.jpg)

<p class="caption">Figure 7.20 FULL OUTER JOIN equivalent: technician Harish Kumar with no jobs (right side NULL) AND job 4, done by an external workshop (technician NULL), both appear.</p>

**SELF JOIN** joins a table to itself (recursive relationship).

![Figure 7.21](../submission/07_Screenshots/s20_self_join.jpg)

<p class="caption">Figure 7.21 SELF JOIN of <code>staff</code>: each employee with the manager they report to.</p>

## 7.12 Nested queries and subqueries

![Figure 7.22](../submission/07_Screenshots/s21_nested_subquery.jpg)

<p class="caption">Figure 7.22 Three levels of nested subqueries (IN): customers who rented an excavator. 6 customers.</p>

![Figure 7.23](../submission/07_Screenshots/s22_correlated_subquery.jpg)

<p class="caption">Figure 7.23 Correlated subquery: the inner query uses <code>b1.customer_id</code> of the outer row, so each booking is compared with its own customer's average.</p>

![Figure 7.24](../submission/07_Screenshots/s23_exists_not_exists.jpg)

<p class="caption">Figure 7.24 NOT EXISTS: the two registered customers who have never made a booking.</p>

## 7.13 Set operations: UNION, INTERSECT and MINUS

MySQL supports UNION and UNION ALL directly. The course's INTERSECT and MINUS are implemented with their standard MySQL equivalents:

| Operation | Relational algebra | MySQL implementation used |
|---|---|---|
| UNION | R ∪ S | `UNION` (removes duplicates), `UNION ALL` (keeps them) |
| INTERSECT | R ∩ S | `… WHERE x IN (SELECT x FROM S)`, or INNER JOIN of the two results |
| MINUS | R − S | `… WHERE x NOT IN (SELECT x FROM S)`, `NOT EXISTS`, or `LEFT JOIN … IS NULL` |

![Figure 7.25](../submission/07_Screenshots/s24_union.jpg)

<p class="caption">Figure 7.25 UNION: one phone directory of customers and staff (26 rows).</p>

![Figure 7.26](../submission/07_Screenshots/s25_intersect_equivalent.jpg)

<p class="caption">Figure 7.26 INTERSECT equivalent: machines that were both rented and maintained in 2026 (ids 3, 6, 11, 12, 16, 18, 19, 24, 25).</p>

![Figure 7.27](../submission/07_Screenshots/s26_minus_equivalent.jpg)

<p class="caption">Figure 7.27 MINUS equivalent: active machines minus machines ever booked = 5 never-booked machines (5, 13, 21, 28, 32).</p>

## 7.14 Views and operations on views

A view is a stored SELECT that behaves like a virtual table. The project has 8 permanent views (inventory, active and overdue rentals, customer history, booking finances, maintenance summary, revenue, pending refunds). Operations on views are shown with a simple **updatable** view:

```sql
CREATE VIEW vw_active_customers AS
SELECT customer_id, customer_type, full_name, organisation_name, phone, email,
       address_line, city, state, pincode, is_active
FROM customers
WHERE is_active = TRUE
WITH CHECK OPTION;
```

![Figure 7.28](../submission/07_Screenshots/s27_create_view.jpg)

<p class="caption">Figure 7.28 CREATE VIEW and SELECT from the view: 17 active customers (the inactive Bhatia Contractors is hidden).</p>

![Figure 7.29](../submission/07_Screenshots/s28_view_insert_update.jpg)

<p class="caption">Figure 7.29 INSERT and UPDATE <i>through the view</i>: the row is stored in the base table <code>customers</code>, with registration_date filled by its DEFAULT. Then ROLLBACK.</p>

![Figure 7.30](../submission/07_Screenshots/s29_view_check_option_error.jpg)

<p class="caption">Figure 7.30 WITH CHECK OPTION: making a customer inactive through the view would make the row disappear from the view, so MySQL rejects it (Error 1369).</p>

![Figure 7.31](../submission/07_Screenshots/s30_view_delete.jpg)

<p class="caption">Figure 7.31 DELETE through the view removes the row from the base table (then ROLLBACK).</p>

![Figure 7.32](../submission/07_Screenshots/s31_view_alter_drop.jpg)

<p class="caption">Figure 7.32 ALTER VIEW changes the definition (companies only), <code>information_schema.views</code> shows which views are updatable, and DROP VIEW removes the view.</p>

![Figure 7.33](../submission/07_Screenshots/s32_view_not_updatable.jpg)

<p class="caption">Figure 7.33 A view built with GROUP BY and aggregate functions cannot be updated (Error 1288).</p>

![Figure 7.34](../submission/07_Screenshots/s33_business_view.jpg)

<p class="caption">Figure 7.34 Business view <code>vw_booking_financial_summary</code>: rental, late and damage charges, amount received and balance of every booking.</p>

![Figure 7.35](../submission/07_Screenshots/s34_view_inventory.jpg)

<p class="caption">Figure 7.35 View <code>vw_equipment_inventory</code>: the current state of each machine is derived from bookings and maintenance, not stored.</p>

## 7.15 Stored procedures, functions and triggers

These are part of the MySQL stored-programs unit of the syllabus (lectures 36–42). They automate the business operations and enforce rules that span several tables.

![Figure 7.36](../submission/07_Screenshots/s35_proc_availability.jpg)

<p class="caption">Figure 7.36 <code>CALL sp_check_availability('2026-11-23','2026-11-27', 2)</code>: backhoe loaders free on every day of the period, with the estimated rent.</p>

![Figure 7.37](../submission/07_Screenshots/s36_proc_create_booking.jpg)

<p class="caption">Figure 7.37 <code>sp_create_booking</code> books two machines in one transaction and returns the new booking id through an OUT parameter.</p>

![Figure 7.38](../submission/07_Screenshots/s37_double_booking_error.jpg)

<p class="caption">Figure 7.38 Trying to book the same JCB for overlapping dates is refused (Error 1644, BOOKING_CONFLICT). The trigger and the procedure check every new booking item.</p>

![Figure 7.39](../submission/07_Screenshots/s38_trigger_audit_log.jpg)

<p class="caption">Figure 7.39 The AFTER INSERT trigger on <code>bookings</code> wrote the new booking's status to the audit log automatically.</p>

## 7.16 Transactions

![Figure 7.40](../submission/07_Screenshots/s39_transaction_rollback.jpg)

<p class="caption">Figure 7.40 Atomicity: a wrong UPDATE (all prices doubled) is visible inside the transaction (30000, 11000). ROLLBACK restores the original prices (15000, 5500).</p>

## 7.17 Summary of SQL operations demonstrated

| Required by the assignment | Where |
|---|---|
| Create the database | 7.1, Fig. 7.1–7.2 |
| CREATE TABLE | 7.2, Fig. 7.3 |
| ALTER | 7.4, Fig. 7.5–7.8 |
| DROP | 7.5, Fig. 7.9 |
| Primary and foreign keys | 7.3, Section 5.2 |
| UNIQUE, NOT NULL, CHECK, DEFAULT | 7.3, Fig. 7.4, Section 9 |
| Meaningful sample records | 7.6, Fig. 7.10–7.11 |
| UPDATE and DELETE | 7.7, Fig. 7.12–7.13 |
| SELECT with WHERE and ORDER BY | 7.8, Fig. 7.14 |
| COUNT, SUM, AVG, MIN, MAX | 7.9, Fig. 7.15 |
| GROUP BY and HAVING | 7.10, Fig. 7.16 |
| INNER, LEFT, RIGHT, FULL OUTER (equivalent) joins | 7.11, Fig. 7.17–7.21 |
| Nested queries and subqueries | 7.12, Fig. 7.22–7.24 |
| UNION, INTERSECT and MINUS equivalents | 7.13, Fig. 7.25–7.27 |
| Views and operations on views | 7.14, Fig. 7.28–7.35 |

The complete query collections (over 70 queries with expected results) are in `sql/03_basic_queries.sql`, `sql/04_joins_and_subqueries.sql` and `sql/05_advanced_queries.sql`.


<div class="pagebreak"></div>

# 8. Functional Dependencies and Normalization

This section starts from the paper rental slip the company used before the database (an unnormalised relation). It identifies the functional dependencies, computes attribute closures to find the keys, and decomposes the relation step by step into 1NF, 2NF, 3NF and BCNF. Every decomposition is checked for **lossless join** and **dependency preservation**. The SQL evidence on the real data is in `sql/15_normalization_demo.sql`.

---

## 8.1 The starting relation: the old rental slip (UNF)

One row per rental agreement, with a **repeating group** of machines (and of payments):

| slip_no | booking_date | customer | cust_phone | cust_city | agent | start | end | machines (repeating group) |
|---|---|---|---|---|---|---|---|---|
| 17 | 2026-11-08 | Gill Infrastructure | +919876501001 | Mohali | Neha Sharma (Rental agent) | 2026-11-10 | 2026-11-29 | CER-EXC-001 Caterpillar CAT 320, Excavators, list ₹15,000, agreed ₹14,000; CER-BHL-001 JCB 3DX Super, Backhoe Loaders, ₹5,500; CER-DMP-001 Tata Signa tipper, Dump Trucks, ₹7,500 |
| 18 | 2026-11-01 | Shivalik Constructions | +919876501005 | Zirakpur | Gurpreet Kaur (Rental agent) | 2026-11-03 | 2026-11-16 | CER-EXC-003 Komatsu PC200-8, Excavators, ₹13,000; CER-FRK-001 Godrej GX 300, Forklifts, ₹2,500 (returned 16-11, GOOD) |

**Normalization issues in this form**
- The `machines` cell holds a *list*, so its values are not atomic. "How many times was CER-EXC-001 rented?" cannot be answered with SQL.
- The address is one composite text (street, city, pincode mixed together).
- Customer, agent and model details are copied onto every slip.

## 8.2 First Normal Form (1NF)

**Rule:** every attribute is atomic (one value per cell), there are no repeating groups, and every row is identified by a key.

The repeating group is flattened into **one row per (slip, machine)**, and composite attributes are split. Payments get their own relation, because a slip has many payments independently of its machines.

**RENTAL** (abbreviations in brackets are used in the closures below)

| Attribute | Meaning |
|---|---|
| slip_no (**S**) | rental agreement number |
| booking_date (**BD**), start_date (**SD**), end_date (**ED**), site_address (**SA**) | facts of the agreement |
| cust_phone (**CP**), cust_name (**CN**), cust_city (**CC**) | customer facts |
| agent_id (**AG**), agent_name (**AN**), agent_role (**AR**) | employee facts |
| machine_tag (**T**), serial_no (**SN**), depot (**DP**) | physical machine facts |
| manufacturer (**MF**), model_name (**MN**), category (**CT**), category_desc (**CD**), list_rate (**LR**), deposit_per_unit (**DU**) | model and category facts |
| agreed_rate (**AR2**), return_date (**RD**), return_condition (**RC**), late_charge (**LC**) | facts of *this machine in this rental* |

Sample 1NF rows (real values from the seed data):

| slip_no | machine_tag | cust_phone | cust_city | start_date | manufacturer | model_name | category | list_rate | agreed_rate | return_date |
|---|---|---|---|---|---|---|---|---|---|---|
| 17 | CER-EXC-001 | +919876501001 | Mohali | 2026-11-10 | Caterpillar | CAT 320 | Excavators | 15000 | 14000 | NULL |
| 17 | CER-BHL-001 | +919876501001 | Mohali | 2026-11-10 | JCB | 3DX Super | Backhoe Loaders | 5500 | 5500 | NULL |
| 17 | CER-DMP-001 | +919876501001 | Mohali | 2026-11-10 | Tata Motors | Signa 2823.K | Dump Trucks | 7500 | 7500 | NULL |
| 18 | CER-EXC-003 | +919876501005 | Zirakpur | 2026-11-03 | Komatsu | PC200-8 | Excavators | 13000 | 13000 | NULL |
| 18 | CER-FRK-001 | +919876501005 | Zirakpur | 2026-11-03 | Godrej | GX 300 Diesel | Forklifts | 2500 | 2500 | 2026-11-16 |

Query N2a in `15_normalization_demo.sql` rebuilds this flat relation from the database: 47 rows.

## 8.3 Functional dependencies of RENTAL

A functional dependency **X → Y** means: any two rows that agree on X must agree on Y.

The business rules of the rental company give this set **F**:

| FD | Dependency | Reason |
|---|---|---|
| F1 | S → BD, SD, ED, SA, CP, AG | one slip has one date, period, site, customer and agent |
| F2 | CP → CN, CC | a phone number belongs to one customer (phone is unique) |
| F3 | AG → AN, AR | one employee record per agent id |
| F4 | T → SN, DP, MF, MN | one physical machine has one serial no, yard and model |
| F5 | SN → T | a serial number identifies one machine |
| F6 | MF, MN → CT, LR, DU | a model has one category, list price and deposit |
| F7 | CT → CD | a category has one description |
| F8 | S, T → AR2, RD, RC, LC | the agreed price and the return belong to *this machine in this rental* |

These FDs were also **checked on the stored data** (query N1): `booking_id → customer_id`, `equipment_id → model_id`, `(manufacturer, model_name) → daily_rate` and `(booking_id, equipment_id) → agreed_daily_rate` all hold. **`model_id → agreed_daily_rate` does NOT hold**: CAT 320 was rented at both ₹14,000 and ₹15,000, and the BD80 dozer at ₹16,000 and ₹15,000 (N1e). That is why the agreed price is stored per booking item (see 8.10).

![Figure 8.1](../submission/07_Screenshots/s50_fd_check.jpg)

<p class="caption">Figure 8.1 Testing an FD on the data in MySQL Workbench: <code>model_id → agreed_daily_rate</code> does not hold (two models were rented at two different prices), so the agreed rate must be stored per booking item.</p>


### 8.3.1 Types of functional dependencies (with project examples)

| Type | Definition | Example from RENTAL |
|---|---|---|
| **Trivial** | Y ⊆ X; always true | {S, T} → S |
| **Non-trivial** | Y ⊄ X | S → SD |
| **Completely non-trivial** | X ∩ Y = ∅ | T → MN |
| **Full** functional dependency | Y depends on the whole of X, not on any proper subset | {S, T} → AR2 (neither S nor T alone fixes the agreed price) |
| **Partial** dependency | a non-prime attribute depends on **part** of a candidate key | {S, T} → SD, because S → SD already holds. This violates 2NF |
| **Transitive** dependency | X → Y and Y → Z with Y not a key, so X → Z indirectly | S → CP → CC; T → (MF, MN) → LR; (MF, MN) → CT → CD. This violates 3NF |

### 8.3.2 Armstrong's axioms (inference rules) applied to F

| Rule | Statement | Derived from F |
|---|---|---|
| Reflexivity | if Y ⊆ X then X → Y | {MF, MN} → MF |
| Augmentation | if X → Y then XZ → YZ | from F7: {CT, MN} → {CD, MN} |
| Transitivity | if X → Y and Y → Z then X → Z | F4 gives T → {MF, MN}; with F6: **T → LR** (a machine determines its list price) |
| Union | if X → Y and X → Z then X → YZ | S → SD and S → ED give S → {SD, ED} |
| Decomposition | if X → YZ then X → Y | from F4: T → DP |
| Pseudo-transitivity | if X → Y and WY → Z then WX → Z | F5 SN → T and F8 {S, T} → AR2 give {S, SN} → AR2 |

## 8.4 Attribute closure and candidate keys

The **closure X⁺** is the set of all attributes that X determines under F.

**Algorithm:** start with result = X. Repeat: for every FD A → B in F, if A ⊆ result then add B to result. Stop when nothing changes. X is a **superkey** if X⁺ contains every attribute of the relation.

### Closure of {S, T}

| Step | FD used | result |
|---|---|---|
| 0 | start | S, T |
| 1 | F1 (S ⊆ result) | S, T, BD, SD, ED, SA, CP, AG |
| 2 | F2 (CP) | + CN, CC |
| 3 | F3 (AG) | + AN, AR |
| 4 | F4 (T) | + SN, DP, MF, MN |
| 5 | F6 (MF, MN) | + CT, LR, DU |
| 6 | F7 (CT) | + CD |
| 7 | F8 (S, T) | + AR2, RD, RC, LC |
| 8 | F5 adds nothing new; no change | **all 24 attributes** |

So **{S, T}⁺ = RENTAL**, and {S, T} is a **superkey**.

### Is it minimal? Closures of the parts

- **S⁺** = {S, BD, SD, ED, SA, CP, AG, CN, CC, AN, AR}. There are no machine or return attributes, so S is **not** a key.
- **T⁺** = {T, SN, DP, MF, MN, CT, LR, DU, CD}. There are no slip or customer attributes, so T is **not** a key.

Neither part alone is a superkey, so **{S, T} is a candidate key**.

**Second candidate key.** {S, SN}⁺: F5 gives T, and from then on the same steps as above apply, so it reaches everything. Because SN alone is not a key, **{S, SN}** is also a candidate key.

**Shortcut used to find keys:** S does not appear on the right side of any FD, so it must be in every key. T and SN determine each other, so exactly one of them is needed.

- **Prime attributes** (members of some candidate key): S, T, SN.
- **Non-prime attributes:** all the others.

## 8.5 Anomalies in the 1NF relation

| Anomaly | Example from our data |
|---|---|
| **Insertion** | The new generator CER-GEN-005 (bought 01-Oct-2026) cannot be recorded until someone rents it, because S is part of the key and cannot be NULL. The empty category *Tower Cranes* cannot be stored at all. |
| **Update** | When the CAT 320 list price rose to ₹15,000, every row of every slip that used a CAT 320 had to change. The flat relation stores that price **7 times** (query N2b). Missing one row leaves two "current prices". Gill Infrastructure's phone is stored 7 times. |
| **Deletion** | Deleting slip 18 (say it was entered by mistake) also deletes the only rows saying CER-FRK-001 is a Godrej GX 300 Diesel kept at the Mohali yard. |
| **Redundancy** | The description of category *Excavators* would be stored 10 times instead of once. |

## 8.6 Second Normal Form (2NF)

**Rule:** 1NF **and** no non-prime attribute is *partially* dependent on a candidate key.

**Violations found** (candidate key {S, T}):
- BD, SD, ED, SA, CP, CN, CC, AG, AN, AR depend on **S alone** (F1 with F2, F3).
- SN, DP, MF, MN, CT, CD, LR, DU depend on **T alone** (F4 with F6, F7).

**Decomposition D1:** RENTAL → R1, R2, R3

| Relation | Attributes | Key | FDs that hold in it |
|---|---|---|---|
| R1 BOOKING | S, BD, SD, ED, SA, CP, CN, CC, AG, AN, AR | S | F1, F2, F3 |
| R2 UNIT | T, SN, DP, MF, MN, CT, CD, LR, DU | T (also SN) | F4, F5, F6, F7 |
| R3 BOOKING_ITEM | S, T, AR2, RD, RC, LC | {S, T} | F8 only, which is a **full** dependency |

All three are now in 2NF: in R1 and R2 the key is a single attribute, so a partial dependency is impossible. In R3 every non-prime attribute depends on the whole key.

## 8.7 Third Normal Form (3NF)

**Rule:** 2NF **and** no transitive dependency. Formally, for every non-trivial X → A, either X is a superkey or A is a prime attribute.

**Violations found:**

| Relation | Transitive chain | Problem |
|---|---|---|
| R1 | S → CP → CN, CC | CP is not a key of R1 |
| R1 | S → AG → AN, AR | AG is not a key of R1 |
| R2 | T → (MF, MN) → CT, LR, DU | (MF, MN) is not a key of R2 |
| R2 | (MF, MN) → CT → CD | CT is not a key of R2 |

**Decomposition D2:**

| From | New relations | Key |
|---|---|---|
| R1 | **BOOKINGS**(S, BD, SD, ED, SA, CP, AG); **CUSTOMERS**(CP, CN, CC); **STAFF**(AG, AN, AR) | S; CP; AG |
| R2 | **UNITS**(T, SN, DP, MF, MN); **MODELS**(MF, MN, CT, LR, DU); **CATEGORIES**(CT, CD) | T; (MF, MN); CT |
| R3 | **BOOKING_ITEMS**(S, T, AR2); **RETURNS**(S, T, RD, RC, LC) | {S, T}; {S, T} |

R3 is already in 3NF. It is still split so that a booking item that has not yet come back does not carry NULL return columns. The UNIQUE key on the return also prevents a machine from being returned twice.

Now no non-key attribute determines another non-key attribute, so every relation is in **3NF**.

## 8.8 Boyce–Codd Normal Form (BCNF)

**Rule:** for **every** non-trivial FD X → Y, X must be a superkey. This is stricter than 3NF, which allows the exception "A is prime".

Check of the decomposed relations (all determinants listed):

| Relation | FDs (determinant → …) | Determinant is a superkey? |
|---|---|---|
| BOOKINGS | S → … | ✔ S is the key |
| CUSTOMERS | CP → CN, CC | ✔ |
| STAFF | AG → AN, AR | ✔ |
| UNITS | T → SN, DP, MF, MN and SN → T | ✔ both T and SN are candidate keys |
| MODELS | (MF, MN) → CT, LR, DU | ✔ |
| CATEGORIES | CT → CD | ✔ |
| BOOKING_ITEMS | (S, T) → AR2 | ✔ |
| RETURNS | (S, T) → RD, RC, LC | ✔ |

All relations are in **BCNF**.

### 8.8.1 A relation that is in 3NF but not in BCNF (and what it costs)

Suppose the company adopted this rule: *"each rental agent works at exactly one depot, and a customer is always served by the same agent at a given depot."* That gives

**SERVICE**(customer, depot, agent) with **G** = { customer, depot → agent ; agent → depot }

- Closures: {customer, depot}⁺ = {customer, depot, agent} and {customer, agent}⁺ = {customer, agent, depot}. So the candidate keys are **{customer, depot}** and **{customer, agent}**, and all three attributes are prime.
- **3NF?** Yes. In agent → depot, the right side (depot) is prime.
- **BCNF?** No. agent → depot, but agent is **not** a superkey (agent⁺ = {agent, depot}).

BCNF decomposition on the violating FD: **SA1(agent, depot)** and **SA2(customer, agent)**.
- **Lossless?** SA1 ∩ SA2 = {agent}, and agent → depot means agent is the key of SA1. ✔ (See 8.9.)
- **Dependency preserving?** No. F(SA1) = {agent → depot} and F(SA2) has only trivial FDs. Under their union, {customer, depot}⁺ = {customer, depot}, which does **not** contain agent. So **customer, depot → agent is lost**: it can no longer be enforced inside one table, and two rows of SA2 could give a customer two agents at the same depot.

This is the classic trade-off. BCNF can always be reached losslessly, but sometimes only by giving up dependency preservation, while 3NF can always keep both. **Our final schema does not include this rule** (staff are not tied to depots), so the trade-off does not arise: the design is in BCNF *and* dependency-preserving (8.9.2).

## 8.9 Decomposition: lossless join and dependency preservation

### 8.9.1 Lossless-join decomposition

A decomposition of R into R1 and R2 is **lossless** if joining them always gives back exactly R: no rows lost and **no spurious rows added**.

**Test (binary decomposition):** the decomposition is lossless if the common attributes form a key of at least one side:
**(R1 ∩ R2) → R1** or **(R1 ∩ R2) → R2**.

Applying the test to every split we made:

| Split | Common attributes | Key of | Lossless? |
|---|---|---|---|
| RENTAL → R1 + (S, T, rest) | S | R1 BOOKING (S → R1) | ✔ |
| (S, T, rest) → R2 + R3 | T | R2 UNIT (T → R2) | ✔ |
| R1 → BOOKINGS + CUSTOMERS | CP | CUSTOMERS | ✔ |
| BOOKINGS → BOOKINGS + STAFF | AG | STAFF | ✔ |
| R2 → UNITS + MODELS | MF, MN | MODELS | ✔ |
| MODELS → MODELS + CATEGORIES | CT | CATEGORIES | ✔ |
| R3 → BOOKING_ITEMS + RETURNS | S, T | both | ✔ |

Every split is lossless, so the whole chain is lossless.

**Proof on the real data (query N3).** The flat relation (booking, machine, customer, start date, model, agreed rate) has **47 rows**. It was projected into R1(booking_id, customer_id, start_date), R2(equipment_id, model_id) and R3(booking_id, equipment_id, agreed_daily_rate), then joined back:

| Measure | Result |
|---|---|
| rows in original | 47 |
| rows after the join of the projections | 47 |
| original rows missing after the join | 0 |
| extra (spurious) rows after the join | 0 |

![Figure 8.2](../submission/07_Screenshots/s51_lossless_join.jpg)

<p class="caption">Figure 8.2 Lossless join verified in MySQL Workbench: 47 original rows, 47 rows after joining the decomposed tables, but 96 rows after the lossy split.</p>


**Counter-example: a lossy decomposition (query N4).** Split `booking_items(booking_id, equipment_id, agreed_daily_rate)` into L1(booking_id, agreed_daily_rate) and L2(equipment_id, agreed_daily_rate). The common attribute `agreed_daily_rate` is **not a key** of either part. Joining them back gives **96 rows instead of 47: 49 spurious tuples.** Example: booking 4 rented only unit 8 (a JCB at ₹5,500), but the join also pairs it with units 6, 7 and 30, which were rented at ₹5,500 in *other* bookings. The information "which machine went with which booking" is lost.

![Figure 8.3](../submission/07_Screenshots/s52_lossy_spurious.jpg)

<p class="caption">Figure 8.3 Spurious tuples of the lossy decomposition for booking 4: 1 real row and 3 SPURIOUS rows.</p>


### 8.9.2 Dependency preservation

A decomposition of R (with FD set F) into R1 … Rn **preserves dependencies** if (F1 ∪ F2 ∪ … ∪ Fn)⁺ = F⁺, where Fi are the FDs of F⁺ that use only attributes of Ri. In practice, every FD of F can be checked inside **one** table, without joins.

| FD | Checked inside | Preserved |
|---|---|---|
| F1 S → BD, SD, ED, SA, CP, AG | BOOKINGS | ✔ |
| F2 CP → CN, CC | CUSTOMERS | ✔ |
| F3 AG → AN, AR | STAFF | ✔ |
| F4 T → SN, DP, MF, MN | UNITS | ✔ |
| F5 SN → T | UNITS | ✔ |
| F6 MF, MN → CT, LR, DU | MODELS | ✔ |
| F7 CT → CD | CATEGORIES | ✔ |
| F8 S, T → AR2, RD, RC, LC | BOOKING_ITEMS (AR2) and RETURNS (RD, RC, LC) | ✔ by decomposition: (S, T) → AR2 and (S, T) → RD, RC, LC are each inside one table |

Every FD is preserved, so the decomposition is **lossless and dependency-preserving**. In MySQL each one is enforced by a PRIMARY KEY or UNIQUE constraint on its determinant, e.g. `uq_models_make_name (manufacturer, model_name)`, `uq_units_serial`, `uq_booking_items_unit (booking_id, equipment_id)`.

## 8.10 From the normalised relations to the implemented tables

| Normalised relation | MySQL table | Notes |
|---|---|---|
| BOOKINGS | `bookings` | surrogate key `booking_id`; customer by `customer_id`, agent by `created_by_staff_id` |
| CUSTOMERS | `customers` | surrogate `customer_id`; natural key `phone` kept as UNIQUE; address split into address_line, city, state, pincode |
| STAFF | `staff` | `staff_id`; plus recursive `manager_id` |
| UNITS | `equipment_units` | `equipment_id`; T = `asset_tag` UNIQUE, SN = `serial_number` UNIQUE; depot becomes FK to `depots` |
| MODELS | `equipment_models` | `model_id`; (manufacturer, model_name) UNIQUE |
| CATEGORIES | `equipment_categories` | `category_id`; `category_name` UNIQUE |
| BOOKING_ITEMS | `booking_items` | `booking_item_id`; (booking_id, equipment_id) UNIQUE |
| RETURNS | `equipment_returns` | 1 : 0..1 with booking_items (`booking_item_id` UNIQUE) |
| PAYMENTS (from 1NF) | `payments` | many per booking |
| — | `security_deposits`, `maintenance_records`, `depots`, `booking_status_log`, `system_settings` | entities from the requirements that were not on the paper slip; each is in BCNF (every determinant is its PK or a UNIQUE key) |

Replacing a natural key with a surrogate key does not change any normal form. The natural key stays as a UNIQUE candidate key, so its FDs are still enforced.

### Values that look repeated but are NOT normalization errors

| Stored value | Why it is correct to store it |
|---|---|
| `booking_items.agreed_daily_rate` | Its FD is (booking_id, equipment_id) → agreed rate, **not** model_id → rate (that FD does not hold, query N1e). It is the price agreed on the booking date. Without it, a list-price change would rewrite old bills. |
| `security_deposits.required_amount` | the deposit agreed at booking time; models' deposits may change later |
| `equipment_returns.late_charge` | a financial fact fixed at return time; the late-fee multiplier can change later |
| "JCB" or "Mohali" appearing in several rows | repetition of a *value* is not redundancy of a *fact*: there is no FD manufacturer → X or city → X in our design |

### Values deliberately NOT stored (derived)

Rental days, line totals, booking totals, amount paid, balance due, current machine state and days overdue are **computed** in views and functions. Storing them would create update anomalies.

## 8.11 Summary

| Stage | Relations | Problem removed | Decomposition check |
|---|---|---|---|
| UNF | slip with repeating groups | — | — |
| 1NF | RENTAL (+ PAYMENT) | repeating groups, composite attributes | — |
| 2NF | BOOKING, UNIT, BOOKING_ITEM | partial dependencies on {S, T} | lossless ✔, dependency-preserving ✔ |
| 3NF | BOOKINGS, CUSTOMERS, STAFF, UNITS, MODELS, CATEGORIES, BOOKING_ITEMS, RETURNS | transitive dependencies | lossless ✔, dependency-preserving ✔ |
| BCNF | same (every determinant is a candidate key) | — | lossless ✔, dependency-preserving ✔ |

The implemented 14-table schema is in **BCNF**. It was obtained by lossless, dependency-preserving decompositions, proven on the real data (47 → 47 rows, 0 lost, 0 spurious) and contrasted with a lossy split (47 → 96 rows).

<div class="pagebreak"></div>

# 9. Data Integrity and Validation Testing

Script: `sql/14_integrity_validation_tests.sql`. Each test was run against the installed `construction_rental_db` on the team's MySQL server (9.7.1, safe-update mode on, as in Workbench). The **Actual** column is copied from MySQL's real output; nothing in it was typed by hand.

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


## 9.1 Primary Key

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T01 | duplicate primary key depot_id = 1 (depots.PRIMARY) | `INSERT INTO depots (depot_id, depot_name, city, state, phone) VALUES (1, 'Second Mohali Yard', 'Mohali', 'Punjab', '+917087099999')` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '1' for key 'depots.PRIMARY' | ✅ PASS |
| T02 | duplicate primary key category_id = 1 (equipment_categories.PRIMARY) | `INSERT INTO equipment_categories (category_id, category_name) VALUES (1, 'Trenchers')` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '1' for key 'equipment_categories.PRIMARY' | ✅ PASS |

## 9.2 Unique

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T03 | duplicate customer phone (uq_customers_phone) | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', 'Copy Of Gill', '+919876501001', 'Se…` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '+919876501001' for key 'customers.uq_customers_phone' | ✅ PASS |
| T04 | duplicate equipment serial number (uq_units_serial) | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (1, 1, 'CER-EXC-099'…` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry 'CAT0320GKTW10231' for key 'equipment_units.uq_units_serial' | ✅ PASS |
| T05 | duplicate composite key (manufacturer, model_name) (uq_models_make_name) | `INSERT INTO equipment_models (category_id, manufacturer, model_name, daily_rate, deposit_per_unit) VALUES (2, 'JCB', '3DX Super', 6000, 30000)` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry 'JCB-3DX Super' for key 'equipment_models.uq_models_make_name' | ✅ PASS |
| T06 | a second return record for booking item 32 (uq_returns_item) | `INSERT INTO equipment_returns (booking_item_id, return_date, received_by_staff_id, return_condition, late_charge, damage_charge) VALUES (32, '2026-11-…` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '32' for key 'equipment_returns.uq_returns_item' | ✅ PASS |

## 9.3 Not Null

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T07 | NULL inserted into NOT NULL column customers.full_name | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', NULL, '+919000011111', 'Sector 5', '…` | Rejected, ERROR 1048 | ERROR 1048: Column 'full_name' cannot be null | ✅ PASS |
| T08 | NULL inserted into NOT NULL column equipment_units.serial_number | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (1, 1, 'CER-EXC-098'…` | Rejected, ERROR 1048 | ERROR 1048: Column 'serial_number' cannot be null | ✅ PASS |
| T09 | NOT NULL column depots.phone (no DEFAULT) left out of the INSERT | `INSERT INTO depots (depot_name, city, state) VALUES ('Patiala Yard', 'Patiala', 'Punjab')` | Rejected, ERROR 1364 | ERROR 1364: Field 'phone' doesn't have a default value | ✅ PASS |

## 9.4 Foreign Key (Referential Integrity)

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T10 | unit with a model that does not exist (fk_units_model) | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (999, 1, 'CER-XXX-00…` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_units`, CONSTRAINT `fk_units_model` FOREIGN KEY  | ✅ PASS |
| T11 | booking for customer 9999 that does not exist (fk_bookings_customer) | `INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date, expected_return_date, site_address) VALUES (9999, 2, '2026-11-20', '…` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`bookings`, CONSTRAINT `fk_bookings_customer` FOREIGN KEY ( | ✅ PASS |
| T12 | model in category 99 that does not exist (fk_models_category) | `INSERT INTO equipment_models (category_id, manufacturer, model_name, daily_rate, deposit_per_unit) VALUES (99, 'Liebherr', 'LTM 1050', 25000, 100000)` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_models`, CONSTRAINT `fk_models_category` FOREIGN | ✅ PASS |
| T13 | UPDATE a unit to a depot that does not exist (fk_units_depot) | `UPDATE equipment_units SET depot_id = 99 WHERE equipment_id = 1` | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_units`, CONSTRAINT `fk_units_depot` FOREIGN KEY  | ✅ PASS |
| T14 | delete a retired unit that still has rental history (ON DELETE RESTRICT) | `DELETE FROM equipment_units WHERE equipment_id = 30` | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`booking_items`, CONSTRAINT `fk_items_equipment` FOREIG | ✅ PASS |
| T15 | delete a category that still has models (ON DELETE RESTRICT) | `DELETE FROM equipment_categories WHERE category_id = 1` | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`equipment_models`, CONSTRAINT `fk_models_category` FOR | ✅ PASS |

## 9.5 Check Constraints, Enum And Date Domains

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

## 9.6 Default Values (Valid Inserts, Rolled Back)

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T24 | customers: registration_date and is_active are left out | `INSERT INTO customers (customer_type, full_name, phone, address_line, city, state, pincode) VALUES ('INDIVIDUAL', 'Default Check', '+919000055555', 'S…` | Accepted: registration_date = today's date (DEFAULT (CURRENT_DATE)), is_active = 1 (DEFAULT TRUE) | 1 row affected → customer_id=20, full_name=Default Check, registration_date=2026-12-09, is_active=1 | ✅ PASS |
| T25 | equipment_units: condition_rating, lifecycle_status, retired_date are left out | `INSERT INTO equipment_units (model_id, depot_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost) VALUES (17, 1, 'CER-CMP-004…` | Accepted: condition_rating = 'GOOD', lifecycle_status = 'ACTIVE', retired_date = NULL | 1 row affected → asset_tag=CER-CMP-004, condition_rating=GOOD, lifecycle_status=ACTIVE, retired_date=NULL | ✅ PASS |
| T26 | security_deposits: only booking and required amount given (booking 3 has no deposit) | `INSERT INTO security_deposits (booking_id, required_amount) VALUES (3, 10000) …` | Accepted: collected/refunded/retained = 0.00, deposit_status = 'PENDING' | 1 row affected → booking_id=3, required_amount=10000.00, collected_amount=0.00, refunded_amount=0.00, retained_amount=0.00, deposit_status=PENDING | ✅ PASS |
| T27 | maintenance_records: status and cost left out | `INSERT INTO maintenance_records (equipment_id, maintenance_type, scheduled_start, scheduled_end, description) VALUES (32, 'INSPECTION', '2027-05-01', …` | Accepted: maintenance_status = 'SCHEDULED', maintenance_cost = 0.00 | 1 row affected → maintenance_id=16, maintenance_status=SCHEDULED, maintenance_cost=0.00 | ✅ PASS |

## 9.7 Update And Delete Operations (Valid And Invalid), Rolled Back

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T28 | Valid UPDATE | `UPDATE customers SET email = 'arjun.verma@outlook.com' WHERE customer_id = 17 …` | Accepted: 1 row affected, new e-mail visible | 1 row affected → customer_id=17, full_name=Arjun Verma, email=arjun.verma@outlook.com | ✅ PASS |
| T29 | e-mail without '@' and '.' (chk_customers_email) | `UPDATE customers SET email = 'arjun-at-gmail' WHERE customer_id = 17` | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_email' is violated. | ✅ PASS |
| T30 | UPDATE to a phone that belongs to another customer (UNIQUE) | `UPDATE customers SET phone = '+919876501001' WHERE customer_id = 17` | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '+919876501001' for key 'customers.uq_customers_phone' | ✅ PASS |
| T31 | ON UPDATE CASCADE: change the key of the Gurugram depot from 3 to 30 | `UPDATE depots SET depot_id = 30 WHERE depot_id = 3 …` | Accepted: the 10 Gurugram units automatically point to depot 30 | 1 row affected → depot_id=1, units=13; depot_id=2, units=9; depot_id=30, units=10 | ✅ PASS |
| T32 | Valid DELETE of a customer with no bookings | `DELETE FROM customers WHERE customer_id = 14 …` | Accepted: 1 row deleted | 1 row affected → bajwa_rows=0 | ✅ PASS |
| T33 | DELETE a customer who has bookings (ON DELETE RESTRICT) | `DELETE FROM customers WHERE customer_id = 1` | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`bookings`, CONSTRAINT `fk_bookings_customer` FOREIGN K | ✅ PASS |
| T34 | ON DELETE SET NULL: a technician who manages someone and is assigned to a job is deleted | `INSERT INTO staff (staff_id, full_name, staff_role, phone, email, hire_date, manager_id) VALUES (90, 'Temp Technician', 'TECHNICIAN', '+919000066666',…` | Accepted: the job's technician and the employee's manager become NULL; nothing else is deleted | 1 row affected → 1 row affected → 1 row affected → 1 row affected → helper_manager_now=NULL, job_13_technician_now=NULL | ✅ PASS |

## 9.8 Business Rules Enforced By Triggers And Procedures (Multi-Table Rules)

| Test | What is tried | SQL (abridged) | Expected | Actual result in MySQL | Status |
|---|---|---|---|---|---|
| T35 | double booking - CER-EXC-006 is already booked 1-15 Dec (booking 22) | `CALL sp_create_booking(4, 2, '2026-12-02', '2026-12-03', '29', 'Panchkula', @t35)` | Rejected, ERROR 1644 | ERROR 1644: Equipment CER-EXC-006 is not available for the requested period (BOOKING_CONFLICT) | ✅ PASS |
| T36 | booking a machine that is in the workshop (MAINTENANCE_CONFLICT) | `CALL sp_create_booking(4, 2, '2026-11-21', '2026-11-22', '13', 'Panchkula', @t36)` | Rejected, ERROR 1644 | ERROR 1644: Equipment CER-CRN-003 is not available for the requested period (MAINTENANCE_CONFLICT) | ✅ PASS |
| T37 | overpayment - booking 21 is already fully paid | `INSERT INTO payments (booking_id, amount, payment_date, payment_method, payment_type) VALUES (21, 100, '2026-11-20', 'CASH', 'BALANCE')` | Rejected, ERROR 1644 | ERROR 1644: Overpayment: amount exceeds the balance due on this booking | ✅ PASS |
| T38 | invalid status change COMPLETED -> RESERVED | `UPDATE bookings SET booking_status = 'RESERVED' WHERE booking_id = 1` | Rejected, ERROR 1644 | ERROR 1644: Invalid booking status transition | ✅ PASS |
| T39 | the same machine cannot be returned twice | `CALL sp_return_equipment(32, NULL, 'GOOD', 0, NULL, 4, @t39)` | Rejected, ERROR 1644 | ERROR 1644: This machine has already been returned (duplicate return refused) | ✅ PASS |

### Summary of the 39 tests

**39 of 39 tests behaved exactly as expected** (31 invalid inputs rejected with the expected error code, 8 valid operations accepted with the expected result).

Further automated evidence: `tests/integrity_tests.sql` (31 tests), `tests/business_rule_tests.sql` (68), `tests/financial_tests.sql` (44) and `tests/verify_database.sql` (41 checks) all pass. See `tests/TEST_RESULTS.md`.

## 9.9 Screenshots of selected tests in MySQL Workbench

![Figure 9.1](../submission/07_Screenshots/s40_t01_duplicate_pk.jpg)

<p class="caption">Figure 9.1 T01: duplicate PRIMARY KEY. Error 1062 <i>Duplicate entry '1' for key 'depots.PRIMARY'</i>.</p>

![Figure 9.2](../submission/07_Screenshots/s41_t03_duplicate_unique.jpg)

<p class="caption">Figure 9.2 T03: duplicate value in a UNIQUE column (customer phone). Error 1062 on <code>uq_customers_phone</code>.</p>

![Figure 9.3](../submission/07_Screenshots/s42_t07_not_null.jpg)

<p class="caption">Figure 9.3 T07: NULL in a NOT NULL column. Error 1048 <i>Column 'full_name' cannot be null</i>.</p>

![Figure 9.4](../submission/07_Screenshots/s43_t10_invalid_fk.jpg)

<p class="caption">Figure 9.4 T10: invalid FOREIGN KEY value (model 999 does not exist). Error 1452.</p>

![Figure 9.5](../submission/07_Screenshots/s44_t33_delete_restrict.jpg)

<p class="caption">Figure 9.5 T33: deleting a customer who has bookings is blocked by ON DELETE RESTRICT. Error 1451.</p>

![Figure 9.6](../submission/07_Screenshots/s45_t16_check.jpg)

<p class="caption">Figure 9.6 T16: CHECK constraint with an invalid phone number. Error 3819 <i>Check constraint 'chk_customers_phone' is violated</i>.</p>

![Figure 9.7](../submission/07_Screenshots/s46_t22_enum.jpg)

<p class="caption">Figure 9.7 T22: a value outside the ENUM list. Error 1265 <i>Data truncated for column 'customer_type'</i>.</p>

![Figure 9.8](../submission/07_Screenshots/s47_t24_defaults.jpg)

<p class="caption">Figure 9.8 T24–T25: DEFAULT values. The columns left out of the INSERT received registration_date = today, is_active = 1, condition_rating = GOOD, lifecycle_status = ACTIVE, retired_date = NULL.</p>

![Figure 9.9](../submission/07_Screenshots/s48_t31_on_update_cascade.jpg)

<p class="caption">Figure 9.9 T31: ON UPDATE CASCADE. Changing depot 3's key to 30 automatically moved its 10 machines to depot 30 (then ROLLBACK).</p>

![Figure 9.10](../submission/07_Screenshots/s49_t34_on_delete_set_null.jpg)

<p class="caption">Figure 9.10 T34: ON DELETE SET NULL. After the technician is deleted, both the employee's manager and the job's technician are NULL (then ROLLBACK).</p>

## 9.10 Automated test suites

Besides the 39 tests above, three automated test files were run in MySQL. Each test statement runs inside a small helper procedure that records PASS or FAIL instead of stopping at the first expected error.

| Suite | What it covers | Result |
|---|---|---|
| `tests/integrity_tests.sql` | PK, FK, UNIQUE, CHECK, NOT NULL, ENUM, DATE | 31 / 31 passed |
| `tests/business_rule_tests.sql` | double booking, cancellation, handover, partial / duplicate returns, maintenance conflicts, audit log | 68 / 68 passed |
| `tests/financial_tests.sql` | charges, price snapshot, overpayment, late fees, damage, deposit refund / retain / forfeit, reconciliation | 44 / 44 passed |
| `tests/verify_database.sql` | schema objects, row counts, orphan rows, overlaps, lifecycle and financial invariants | 41 / 41 checks passed |

<div class="pagebreak"></div>

# 10. Submission Checklist

| # | Required item | Provided as |
|---|---|---|
| 1 | Complete project documentation (PDF) | `submission/01_Project_Documentation.pdf` (this document) |
| 2 | ER diagram | `submission/02_ER_Diagram.pdf` and Figure 5.1 |
| 3 | Relational schema | `submission/03_Relational_Schema.pdf`, Section 5.5 and Figure 5.2 |
| 4 | Separate data dictionary for every table | `submission/04_Data_Dictionary.pdf` and Section 6 (14 tables) |
| 5 | Complete MySQL database creation script | `submission/05_Database_Creation_Script.sql` (= `sql/00_master_setup.sql`: tables, data, views, procedures, triggers) |
| 6 | SQL script with all table definitions and sample data | `submission/06_Table_Definitions_and_Sample_Data.sql` (= `sql/01_create_database.sql` + `sql/02_seed_data.sql`) |
| 7 | Screenshots of executed SQL queries and outputs | `submission/07_Screenshots/` (53 MySQL Workbench screenshots) and Sections 7–9 |
| 8 | Data integrity and validation testing evidence | `submission/08_Data_Integrity_Testing.pdf` and Section 9 |
| 9 | Functional dependencies and normalization (1NF, 2NF, 3NF, BCNF) | `submission/09_Normalization_and_Decomposition.pdf` and Section 8 |
| 10 | Decomposition examples: lossless join and dependency preservation | Sections 8.8–8.9 and Figures 8.2–8.3 (part of `09_Normalization_and_Decomposition.pdf`) |

**How to run.** In MySQL Workbench choose File → Open SQL Script → `sql/00_master_setup.sql` → Execute (⚡). The database is created with all data in a few seconds. Running the file again resets the database. All other scripts (`03` … `15`) can then be opened and executed. Statements marked *EXPECTED ERROR* are meant to fail.

# 11. Conclusion and References

## 11.1 Conclusion

The Construction Equipment & Machinery Rental Management System replaces paper rental slips with a normalised MySQL database of 14 tables in BCNF. The design started from an ER model and was converted into a relational schema, and normalization was carried out from UNF to BCNF with lossless, dependency-preserving decompositions, proven on the real data. Primary keys, foreign keys with meaningful referential actions, UNIQUE, NOT NULL, CHECK and DEFAULT constraints, together with triggers for multi-table rules, make the typical errors of the old process impossible:

- double booking,
- booking a machine that is in the workshop,
- over-refunding deposits,
- overpayment,
- losing history.

All DDL and DML operations required by the assignment were executed in MySQL Workbench and documented with screenshots. These cover CREATE, ALTER, DROP, INSERT, UPDATE, DELETE, SELECT with all join types, subqueries, set operations and their equivalents, aggregates, GROUP BY / HAVING, and views with operations on them. The database was tested with valid and invalid inputs: 39 documented integrity tests and 143 automated tests all behaved as expected.

## 11.2 References

1. A. Silberschatz, H. F. Korth, S. Sudarshan, *Database System Concepts*, 7th ed., McGraw-Hill.
2. R. Elmasri, S. B. Navathe, *Fundamentals of Database Systems*, 7th ed., Pearson.
3. C. J. Date, *An Introduction to Database Systems*, 8th ed.
4. Parteek Bhatia, *DBMS: A Simplified Approach*, 1st ed.
5. Ashwin Pajankar, *Learn SQL with MySQL*, 1st ed.
6. Chitkara University, *Course Handout: Database Management System (24CSE0209)*, July–Dec 2026.
7. Oracle, *MySQL 8.0 Reference Manual*: CREATE TABLE, ALTER TABLE, CHECK constraints, FOREIGN KEY constraints, views (updatable views, WITH CHECK OPTION), stored programs and triggers. https://dev.mysql.com/doc/refman/8.0/en/
8. Oracle, *MySQL Workbench Manual*. https://dev.mysql.com/doc/workbench/en/

*All customer and staff records in the sample data are fictional. Machine manufacturer and model names are real products, used only as realistic catalogue entries.*
