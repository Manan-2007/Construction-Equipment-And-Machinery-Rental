# Construction Equipment & Machinery Rental Management System

Database Management System (24CSE0209), Semester-III (Batch-2025), Chitkara University

Submitted by: Arshpreet Kaur (2510992817), Manan Kochhar (2510993803), Atharv Bains (2510993832)

This Markdown file is the source text of `submission/01_Project_Documentation.pdf`.

# 1. Project Overview

## 1.1 Introduction

This project designs and implements the database of a **Construction Equipment & Machinery Rental Management System** using MySQL and MySQL Workbench only, without any front-end. The database, named construction_rental_db, manages the company's yards and staff, the equipment catalogue (categories, models and every physical machine), machinery availability, rental bookings, customers, rental periods, rental charges, security deposits, payments, maintenance schedules and equipment return records, together with an automatic audit trail of every booking status change.

The data is stored in 14 related tables that are normalised up to Boyce-Codd Normal Form (BCNF). Data rules are enforced inside MySQL by PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK and DEFAULT constraints and by triggers; process rules (booking, hand-over, payment, return, deposit settlement, cancellation and maintenance) are implemented as stored procedures that run as transactions (Section 4.3 states which rule is enforced at which level). The project is delivered as SQL scripts (00_master_setup.sql to 15_normalization_demo.sql) together with the ER diagram and the relational schema diagram. All scripts were run on MySQL Server 9.7.1 with MySQL Workbench 8.0.47 CE on macOS in December 2026, and every output figure in Sections 7 to 10 is a screenshot of that run.

## 1.2 Business Scenario and Problem Statement

A (fictional) company, CER Rentals, rents heavy machinery to the construction industry from three yards: Mohali Main Yard, Ludhiana Yard and Gurugram Yard. It owns 32 machines of 17 models in 12 categories (excavators, backhoe loaders, mobile cranes, road rollers, dump trucks, diesel generators and others). Its customers are individuals building homes, construction companies and government departments. A typical rental runs as follows: a customer asks for one or more machines for a period; a rental agent checks which machines are free on every day of that period and creates a booking at today's price; the customer pays a refundable security deposit (government departments are exempt) and the machines are handed over; machines come back, possibly on different days, late or damaged, and late fees and damage charges are calculated; finally the deposit is settled, keeping what is needed for unpaid charges and refunding the rest. Technicians service the machines regularly, and a machine in the workshop cannot be rented.

**Problem statement.** When this information is kept on paper rental slips and spreadsheets, the same excavator can be promised to two customers for overlapping dates, a machine can be booked while it is in the workshop, deposits are forgotten or refunded twice, late fees are calculated differently by different clerks, old bills change when the price list is updated, and simple questions such as "which machines are free next week?" or "which rentals are overdue?" need manual work. The company needs a relational database that stores every fact once, rejects invalid data, never rents the same machine twice for the same day, records every booking, payment and return completely or not at all, and answers its questions with SQL.

## 1.3 Project Objectives

- Identify the entities, attributes, keys and relationships of the rental business and draw a complete ER diagram.
- Convert the ER diagram into a relational schema and prepare a data dictionary for every table.
- Create the database in MySQL Workbench with appropriate data types and constraints, and load meaningful sample data.
- Demonstrate DDL, DML, SELECT with WHERE and ORDER BY, aggregate functions, GROUP BY and HAVING, joins, subqueries, set operations, views, relational algebra and indexes.
- Implement the main use cases with procedural SQL: stored procedures, functions, cursors, triggers, exception handling, control structures and transactions, and demonstrate concurrency control.
- Identify the functional dependencies, normalise the design up to BCNF and show lossless, dependency-preserving decomposition.
- Test data integrity with valid and invalid inputs and record the expected and actual behaviour.

## 1.4 Project Scope and Limitations

**Scope.** The database covers customer management, staff and depots, the equipment catalogue and inventory, availability checks and bookings, hand-over and returns (including partial, late and damaged returns), payments and security deposits, maintenance, reports and an audit trail. The sample data contains 3 depots, 8 staff, 18 customers (5 individuals, 11 companies and 2 government departments), 12 categories, 17 models, 32 machines, 26 bookings with 47 booking items, 23 security deposits, 28 payments, 28 returns, 15 maintenance jobs and 26 audit-log rows: 284 rows in all, covering 15 business scenarios (completed, active, overdue, future, cancelled, partially returned, late and damaged rentals; deposits refunded, retained and forfeited).

**Limitations.** There is no front-end; all operations are performed with SQL in MySQL Workbench, as the assignment requires. Prices are daily only (no weekly tariffs, GST, transport or operator charges), and an early return is still billed for the booked period. All machines of one booking share the same rental period, although they can be returned on different days. Payments are recorded but no real payment gateway is used. The business "today" is fixed at 20 November 2026 in the table system_settings, so that scenarios such as "overdue" stay correct whenever the scripts are run. A user with full table privileges can still edit tables directly; the core rules are nevertheless protected by constraints and triggers.

## 1.5 Team and Contribution

The work was divided by module (the nine modules of Section 3.1), so each member contributed about one third of the project. Requirement analysis, ER design, normalisation, testing, the report and the presentation were carried out jointly.

| Member | Roll number | Modules owned | Tables and programs of those modules |
|---|---|---|---|
| Arshpreet Kaur | 2510992817 | M1 Customer Management; M2 Staff and Depot Management; M8 Reports and Views | customers, staff, depots; the 8 views; sp_customer_statement |
| Manan Kochhar | 2510993803 | M4 Availability and Booking; M5 Rental Operations; M9 Audit and Configuration | bookings, booking_items, equipment_returns, booking_status_log, system_settings; sp_check_availability, sp_create_booking, sp_cancel_booking, sp_start_rental, sp_return_equipment; booking and return triggers |
| Atharv Bains | 2510993832 | M3 Equipment Catalogue and Inventory; M6 Payments and Deposits; M7 Maintenance | equipment_categories, equipment_models, equipment_units, payments, security_deposits, maintenance_records; sp_record_payment, sp_collect_deposit, sp_settle_deposit, maintenance procedures, sp_overdue_report |

*Table 1: Team members and the modules each member was responsible for.*

# 2. Learning Outcomes

The project gave the team hands-on practice with the complete life cycle of a database, from requirement analysis to testing:

- **Database design:** identifying entities, attributes, keys, relationships and cardinalities; an associative entity, a recursive relationship, composite and derived attributes; drawing the ER diagram and converting it into a relational schema (Section 5).
- **Documentation:** preparing a data dictionary with data types, constraints and keys for every table (Section 6).
- **SQL:** CREATE, ALTER and DROP; INSERT, UPDATE and DELETE; SELECT with WHERE and ORDER BY; aggregate functions with GROUP BY and HAVING; all join types; nested and correlated subqueries; UNION, INTERSECT and MINUS equivalents; views and operations on views; relational algebra written as SQL; primary, unique and secondary indexes (Section 7).
- **Procedural SQL:** stored procedures and functions, variables, IF, CASE and loops, cursors, exception handlers with SIGNAL and RESIGNAL, triggers, and transactions with COMMIT, ROLLBACK and SAVEPOINT (Section 8).
- **Concurrency control:** row locks with SELECT ... FOR UPDATE and FOR SHARE, isolation levels and deadlock-safe lock ordering (Section 8.13).
- **Data integrity:** testing PRIMARY KEY, UNIQUE, NOT NULL, FOREIGN KEY, CHECK and DEFAULT constraints with valid and invalid inputs (Section 9).
- **Normalisation:** functional dependencies, attribute closure, 1NF to BCNF, lossless join and dependency preservation (Section 10).

# 3. Scope and Functional Requirements

## 3.1 Major Modules

The database is organised into nine modules. Each module groups the tables and database programs that serve one area of the company's work.

| Module | Functionality | Tables and programs |
|---|---|---|
| M1 Customer Management | Registers individuals, companies and government departments; validates phone, PIN code and e-mail; deactivates customers instead of deleting them | customers |
| M2 Staff and Depot Management | Keeps employees with their role (manager, rental agent, technician, accountant) and reporting hierarchy, and the three yards | staff, depots |
| M3 Equipment Catalogue and Inventory | Categories, models with list prices and deposits, and every physical machine with asset tag, serial number, yard and condition; derives the current state of each machine | equipment_categories, equipment_models, equipment_units; vw_equipment_inventory |
| M4 Availability and Booking | Finds machines free for a period; books one or more machines in one all-or-nothing operation; prevents double booking; cancels bookings | bookings, booking_items; sp_check_availability, sp_create_booking, sp_cancel_booking; trg_booking_items_bi |
| M5 Rental Operations | Hands machines over after the deposit is paid; records returns (on time, early, late, damaged, partial); calculates late fees; completes the booking automatically | equipment_returns; sp_start_rental, sp_return_equipment; return triggers |
| M6 Payments and Deposits | Records payments by method; blocks overpayment; collects, refunds, retains or forfeits deposits | payments, security_deposits; sp_record_payment, sp_collect_deposit, sp_settle_deposit |
| M7 Maintenance | Schedules, starts and completes preventive, corrective and inspection jobs; blocks bookings during maintenance | maintenance_records; sp_schedule_maintenance, sp_start_maintenance, sp_complete_maintenance |
| M8 Reports and Views | Inventory, active and overdue rentals, booking finances, customer history, revenue per machine, pending refunds | 8 views; sp_overdue_report (cursor), sp_customer_statement |
| M9 Audit and Configuration | Logs every booking status change; keeps the business date and the late-fee policy | booking_status_log, system_settings; audit triggers |

*Table 2: Major modules of the rental database.*

## 3.2 Functional Requirement Tables

| ID | Functional requirement | Implemented by |
|---|---|---|
| FR-1.1 | Store each customer's type, name, organisation, phone, e-mail, address (street, city, state, PIN) and registration date | customers table |
| FR-1.2 | Phone must be +91 followed by 10 digits; PIN must be 6 digits not starting with 0; e-mail must look valid | CHECK constraints with REGEXP |
| FR-1.3 | Phone and e-mail must be unique | UNIQUE (phone), UNIQUE (email) |
| FR-1.4 | A company or government customer must have an organisation name | CHECK chk_customers_org |
| FR-1.5 | Registration date defaults to today; new customers are active | DEFAULT (CURRENT_DATE), DEFAULT TRUE |
| FR-1.6 | A customer with bookings cannot be deleted (only deactivated) | FOREIGN KEY ... ON DELETE RESTRICT |
| FR-2.1 | Store staff with role, contact details, hire date and manager | staff table, self FOREIGN KEY manager_id |
| FR-2.2 | If a manager or technician is removed, references to them become NULL | ON DELETE SET NULL |
| FR-2.3 | Store depots with unique names | depots table, UNIQUE (depot_name) |
| FR-3.1 | Categories contain models; models contain physical machines | FOREIGN KEYs category → model → unit |
| FR-3.2 | Asset tag and serial number unique; (manufacturer, model name) unique | UNIQUE constraints |
| FR-3.3 | Daily rate > 0; deposit >= 0; a RETIRED machine must have a retired date | CHECK constraints |
| FR-3.4 | Show the current state of every machine (available, reserved, on rent, in maintenance, retired), derived and not stored | vw_equipment_inventory |
| FR-4.1 | List machines that are free on every day of a requested period | sp_check_availability, fn_unit_conflict |
| FR-4.2 | Book several machines in one transaction; if any machine is busy, nothing is booked | sp_create_booking (START TRANSACTION, EXIT HANDLER, ROLLBACK) |
| FR-4.3 | Never rent a machine for overlapping periods, also when two agents book at the same moment | trg_booking_items_bi with SELECT ... FOR UPDATE |
| FR-4.4 | A machine in maintenance or retired cannot be booked | fn_unit_conflict |
| FR-4.5 | The return date cannot be before the start date; a rental lasts at most 180 days | CHECK, trg_bookings_bi |
| FR-4.6 | The price agreed on the booking date is frozen | booking_items.agreed_daily_rate |
| FR-4.7 | Only RESERVED bookings can be cancelled; cancelled bookings block nothing | sp_cancel_booking |
| FR-5.1 | Machines are handed over only after the deposit is collected | trg_bookings_bu, sp_start_rental |
| FR-5.2 | Each machine is returned once; machines can come back on different days | UNIQUE (booking_item_id) in equipment_returns |
| FR-5.3 | Late fee = late days × agreed daily rate × 1.5 | fn_late_charge, trg_equipment_returns_bi |
| FR-5.4 | The booking becomes COMPLETED automatically when the last machine returns | trg_equipment_returns_ai |
| FR-5.5 | A machine returned with major damage is scheduled for repair | sp_return_equipment |
| FR-6.1 | Payment amount > 0; non-cash payments need a unique reference | CHECK, UNIQUE (reference_no) |
| FR-6.2 | Total received can never exceed the total charges | trg_payments_bi, trg_payments_bu, sp_record_payment |
| FR-6.3 | Deposit: refunded + retained <= collected <= required; the status must match the amounts | CHECK constraints on security_deposits |
| FR-6.4 | Settle the deposit after completion: retain unpaid charges, refund the rest | sp_settle_deposit |
| FR-7.1 | Maintenance cannot end before it starts | CHECK chk_maint_sched_period |
| FR-7.2 | Maintenance cannot overlap a booking or another job of the same machine | sp_schedule_maintenance, trg_maintenance_bi |
| FR-7.3 | New jobs default to SCHEDULED with cost 0 | DEFAULT values |
| FR-8.1 | Financial summary of every booking (charges, received, balance) | vw_booking_financial_summary |
| FR-8.2 | Overdue rentals with the accrued late fee | vw_overdue_rentals, sp_overdue_report |
| FR-9.1 | Every booking status change is logged automatically | trg_bookings_ai, trg_bookings_au |
| FR-9.2 | Only one configuration row may exist | CHECK (settings_id = 1) |

*Table 3: Functional requirements of modules M1 to M9 (FR-1.x = M1, FR-2.x = M2, and so on).*

# 4. Business Rules

## 4.1 Business Rules of the Rental Company

1. A category contains many models, and a model has many physical machines; every machine belongs to exactly one model and is parked at exactly one depot.
2. Rental periods are inclusive: 10 to 12 November is 3 rental days (DATEDIFF(end, start) + 1).
3. Two periods overlap if start1 <= end2 and start2 <= end1. A machine returned on day d can be rented again from day d + 1.
4. A machine cannot be part of two overlapping live bookings, and it cannot be booked while it is in maintenance or retired.
5. A booking with several machines is all or nothing: if one machine is not free, no part of the booking is saved.
6. A booking moves RESERVED → ACTIVE → COMPLETED, or RESERVED → CANCELLED; no other change is allowed, and the customer and dates of a booking cannot be changed afterwards.
7. Machines are handed over (ACTIVE) only during the booked period and only after the security deposit has been collected. Government customers pay no deposit.
8. The rental charge is the sum of the agreed daily rates × rental days; an early return is still billed for the booked period. The late fee is late days × agreed daily rate × 1.5.
9. Payments can never exceed the total charges of a booking.
10. A deposit can be settled only after all machines are back; the part needed for unpaid charges is retained and the rest is refunded.
11. Only a technician can be assigned to a maintenance job, and maintenance blocks bookings for its whole window.
12. History is never deleted: customers, machines, bookings and payments that have history cannot be deleted (customers are deactivated and machines retired instead).
13. Every change of a booking's status is recorded with the time and the database user who made it.

## 4.2 Data Validation and Integrity Requirements

| Requirement | Rule | Constraint used |
|---|---|---|
| Entity integrity | Every table has a primary key that is never NULL or duplicated | PRIMARY KEY on all 14 tables (AUTO_INCREMENT) |
| Referential integrity | Every foreign key value must exist in the parent table; parents with history cannot be deleted | 16 FOREIGN KEYs (RESTRICT; SET NULL for optional staff links; CASCADE on update) |
| Uniqueness | No duplicate phone, e-mail, asset tag, serial number, depot or category name, payment reference, model (manufacturer, model_name) or machine within a booking | 14 UNIQUE constraints |
| Mandatory values | Names, phones, dates, amounts and statuses cannot be empty | NOT NULL |
| Valid domains | customer_type, staff_role, all statuses, payment methods and conditions take only listed values | ENUM |
| Formats | Indian mobile numbers (+91 and 10 digits), 6-digit PIN codes, e-mail addresses | CHECK with REGEXP |
| Valid ranges | daily_rate, amount, purchase_cost > 0; deposits, charges and costs >= 0 | CHECK |
| Valid periods | expected_return_date >= start_date >= booking_date; scheduled_end >= scheduled_start | CHECK |
| Consistent states | deposit status matches the amounts; maintenance status matches the actual dates; a cancellation needs a date and a reason; RETIRED needs retired_date | CHECK (34 in total) |
| Default values | registration_date = today, is_active = TRUE, booking_status = 'RESERVED', deposit_status = 'PENDING', maintenance_status = 'SCHEDULED', amounts = 0.00, condition = 'GOOD' | DEFAULT |
| Business validation | No overlapping bookings, deposit before hand-over, no overpayment, valid status changes, technician only | Triggers and procedures with SIGNAL |

*Table 4: Data validation and integrity requirements.*

## 4.3 Where Each Business Rule Is Enforced

Rules enforced by constraints and triggers hold for every statement, whether it comes from a procedure or is typed directly in Workbench. Rules that describe a whole process (for example "book several machines together") are enforced by stored procedures that run as one transaction.

| Rule | Enforced by | Level |
|---|---|---|
| 1 | FOREIGN KEY, NOT NULL (model_id, depot_id, category_id) | Database (constraints) |
| 2, 8 | fn_rental_days, fn_booking_rental_charge, fn_late_charge; trg_equipment_returns_bi checks every late charge against fn_late_charge | Database (functions + trigger) |
| 3, 4 | fn_unit_conflict; trg_booking_items_bi locks the machine row (SELECT ... FOR UPDATE) and refuses overlaps, maintenance and retired machines | Database (trigger) |
| 5 | START TRANSACTION, EXIT HANDLER and ROLLBACK in sp_create_booking | Procedure |
| 6 | trg_bookings_bu (state machine), CHECK chk_bookings_cancel | Database (trigger + constraint) |
| 7 | trg_bookings_bu (deposit HELD and date inside the period); sp_create_booking creates no deposit for government customers | Database (trigger) + procedure |
| 9 | trg_payments_bi, trg_payments_bu; sp_record_payment | Database (triggers) + procedure |
| 10 | sp_settle_deposit; CHECK constraints on security_deposits; trg_security_deposits_bu (a settled deposit is final) | Procedure + database |
| 11 | trg_maintenance_bi, trg_maintenance_bu; sp_schedule_maintenance | Database (triggers) + procedure |
| 12 | FOREIGN KEY ... ON DELETE RESTRICT on all history tables | Database (constraints) |
| 13 | trg_bookings_ai, trg_bookings_au | Database (triggers) |

*Table 5: Enforcement level of the business rules of Section 4.1.*

# 5. ER Model and Relational Schema

## 5.1 Entities and Attributes

| Entity | Attributes (key underlined in the diagram) | Type |
|---|---|---|
| **CUSTOMER** | customer_id, customer_type, full_name, organisation_name, phone, email, address (composite: address_line, city, state, pincode), registration_date, is_active | Strong |
| **STAFF** | staff_id, full_name, staff_role, phone, email, hire_date, is_active | Strong |
| **DEPOT** | depot_id, depot_name, city, state, phone | Strong |
| **EQUIPMENT_CATEGORY** | category_id, category_name, description | Strong |
| **EQUIPMENT_MODEL** | model_id, manufacturer, model_name, capacity_spec, engine_power_hp, fuel_type, daily_rate, deposit_per_unit, service_interval_rental_days | Strong |
| **EQUIPMENT_UNIT** | equipment_id, asset_tag, serial_number, manufacture_year, purchase_date, purchase_cost, condition_rating, lifecycle_status, retired_date; current_state (derived) | Strong |
| **BOOKING** | booking_id, booking_date, start_date, expected_return_date, booking_status, site_address, cancelled_date, cancellation_reason; rental_days (derived) | Strong |
| **BOOKING_ITEM** | booking_item_id, agreed_daily_rate | Associative (resolves BOOKING M:N EQUIPMENT_UNIT) |
| **SECURITY_DEPOSIT** | deposit_id, required_amount, collected_amount, collected_date, refunded_amount, retained_amount, settled_date, retention_reason, deposit_status | Strong |
| **PAYMENT** | payment_id, amount, payment_date, payment_method, payment_type, payment_status, reference_no | Strong |
| **EQUIPMENT_RETURN** | return_id, return_date, return_condition, late_charge, damage_charge, damage_description, return_notes | Strong |
| **MAINTENANCE_RECORD** | maintenance_id, maintenance_type, maintenance_status, scheduled_start, scheduled_end, actual_start, actual_end, maintenance_cost, description | Strong |
| **BOOKING_STATUS_LOG** | log_id, old_status, new_status, changed_at, changed_by | Strong |
| **SYSTEM_SETTINGS** | settings_id, business_date, late_fee_multiplier, max_rental_days | Strong (single row) |

*Table 6: Entities and their attributes.*

Attribute types used: simple attributes (daily_rate, phone); a **composite** attribute, the customer address, made of address_line, city, state and pincode; **derived** attributes (rental_days of a booking and current_state of a machine), drawn with dashed ellipses and calculated by functions and views instead of being stored; and **key** attributes, underlined. The design has no multivalued attribute: the machines of a booking, which would be multivalued on a paper slip, are modelled by the M:N relationship *rents* and the associative entity BOOKING_ITEM, which carries the attribute agreed_daily_rate.

## 5.2 Primary Keys and Foreign Keys

Every table uses a short integer surrogate primary key generated by AUTO_INCREMENT (system_settings uses the fixed key 1). Natural candidate keys are kept as UNIQUE constraints, for example phone and email in customers, asset_tag and serial_number in equipment_units, (manufacturer, model_name) in equipment_models and (booking_id, equipment_id) in booking_items. The 16 foreign keys are listed below; their referential actions protect history (RESTRICT), clear optional "who did it" links (SET NULL) and keep references correct if a key value ever changes (CASCADE on update).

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

*Table 7: The 16 foreign keys and their referential actions.*

## 5.3 Relationships and Cardinalities

| Relationship | Entities | Cardinality | Participation | Implemented by |
|---|---|---|---|---|
| classifies | EQUIPMENT_CATEGORY - EQUIPMENT_MODEL | 1 : N | Model total, category partial | equipment_models.category_id |
| is type of | EQUIPMENT_MODEL - EQUIPMENT_UNIT | 1 : N | Unit total | equipment_units.model_id |
| parks | DEPOT - EQUIPMENT_UNIT | 1 : N | Unit total | equipment_units.depot_id |
| places | CUSTOMER - BOOKING | 1 : N | Booking total | bookings.customer_id |
| creates | STAFF - BOOKING | 1 : N | Booking total | bookings.created_by_staff_id |
| rents (agreed_daily_rate) | BOOKING - EQUIPMENT_UNIT | M : N | Booking total | booking_items |
| secured by | BOOKING - SECURITY_DEPOSIT | 1 : 1 | Deposit total (0..1 per booking) | security_deposits.booking_id UNIQUE |
| paid by | BOOKING - PAYMENT | 1 : N | Payment total | payments.booking_id |
| audited in | BOOKING - BOOKING_STATUS_LOG | 1 : N | Log total | booking_status_log.booking_id |
| returned via | BOOKING_ITEM - EQUIPMENT_RETURN | 1 : 1 | Return total (0..1 per item) | equipment_returns.booking_item_id UNIQUE |
| receives | STAFF - EQUIPMENT_RETURN | 1 : N | Return total | equipment_returns.received_by_staff_id |
| undergoes | EQUIPMENT_UNIT - MAINTENANCE_RECORD | 1 : N | Job total | maintenance_records.equipment_id |
| services | STAFF - MAINTENANCE_RECORD | 1 : N | Partial (NULL = outside workshop) | maintenance_records.technician_staff_id |
| repaired by | EQUIPMENT_RETURN - MAINTENANCE_RECORD | 1 : 1 | Partial on both sides | maintenance_records.related_return_id UNIQUE |
| manages (recursive) | STAFF - STAFF | 1 : N | Partial | staff.manager_id |

*Table 8: Relationships with their cardinality and participation (as drawn in Figure 1).*

All three kinds of cardinality occur: 1:1 (secured by, returned via, repaired by), 1:N (eleven relationships, one of them the recursive *manages*) and M:N (rents). The total participation of BOOKING in *rents* (every booking has at least one machine) is guaranteed by sp_create_booking and by the trigger trg_bookings_bu, which refuses to start a rental with no machines; it is not a declarative constraint.

## 5.4 ER Diagram

Figure 1 is the conceptual ER diagram in Chen notation with every attribute of every entity. Rectangles are entities, diamonds are relationships and ellipses are attributes; key attributes are underlined, derived attributes (rental_days, current_state) have dashed ellipses, and the composite attribute address branches into its four parts. BOOKING_ITEM is drawn as an associative entity (a rectangle around a diamond) because it turns the M:N relationship *rents* into a table and carries the attribute agreed_daily_rate. Double lines show total participation, and 1 / N / M mark the cardinality ratios. Figure 2 shows the same design at table level in Crow's Foot notation with every primary key, foreign key and unique key. Both diagrams are printed in landscape after Section 5.6.

## 5.5 Conversion of the ER Diagram into Tables

The ER diagram was converted into tables with the standard mapping rules. Each strong entity became a table, with the composite attribute address split into its simple components; derived attributes were not stored. Each 1:N relationship became a foreign key on the N side, the recursive relationship *manages* became the self-referencing foreign key staff.manager_id, and each 1:1 relationship became a foreign key with a UNIQUE constraint on the optional side. The M:N relationship *rents* became the table booking_items, whose foreign keys point to both sides and which stores the relationship attribute agreed_daily_rate.

| ER construct | Mapping rule | Result in this project |
|---|---|---|
| Strong entity | One table; key attribute becomes the primary key | 13 tables, e.g. customers, equipment_units, bookings |
| Composite attribute | Store only its simple components | address → address_line, city, state, pincode |
| Derived attribute | Not stored; computed in a view or function | rental_days (fn_rental_days), current_state (vw_equipment_inventory), balance_due (vw_booking_financial_summary) |
| 1:N relationship | Foreign key on the N side | equipment_models.category_id, equipment_units.model_id, bookings.customer_id, payments.booking_id, ... |
| Recursive 1:N | Self-referencing foreign key | staff.manager_id → staff.staff_id |
| 1:1 relationship | Foreign key with UNIQUE on the optional side | security_deposits.booking_id, equipment_returns.booking_item_id, maintenance_records.related_return_id |
| M:N relationship | New table whose foreign keys point to both sides; the relationship attribute moves into it | booking_items (booking_id, equipment_id, agreed_daily_rate) with UNIQUE (booking_id, equipment_id) |

*Table 9: ER-to-relational mapping rules applied to the rental model.*

The mapping gives 14 tables: 13 from the entities and booking_items from the M:N relationship (BOOKING_ITEM). system_settings has no relationship; it holds the single configuration row used by every view and procedure.

## 5.6 Relational Schema

Primary keys are underlined in the diagrams and marked PK here; foreign keys are marked FK with the table they reference.

```sql
SYSTEM_SETTINGS      (settings_id PK, business_date, late_fee_multiplier, max_rental_days)
DEPOTS               (depot_id PK, depot_name UQ, city, state, phone)
STAFF                (staff_id PK, full_name, staff_role, phone UQ, email UQ, hire_date,
                      manager_id FK->STAFF, is_active)
CUSTOMERS            (customer_id PK, customer_type, full_name, organisation_name, phone UQ, email UQ,
                      address_line, city, state, pincode, registration_date, is_active)
EQUIPMENT_CATEGORIES (category_id PK, category_name UQ, description)
EQUIPMENT_MODELS     (model_id PK, category_id FK->EQUIPMENT_CATEGORIES, manufacturer, model_name,
                      capacity_spec, engine_power_hp, fuel_type, daily_rate, deposit_per_unit,
                      service_interval_rental_days)                    UQ (manufacturer, model_name)
EQUIPMENT_UNITS      (equipment_id PK, model_id FK->EQUIPMENT_MODELS, depot_id FK->DEPOTS, asset_tag UQ,
                      serial_number UQ, manufacture_year, purchase_date, purchase_cost,
                      condition_rating, lifecycle_status, retired_date)
BOOKINGS             (booking_id PK, customer_id FK->CUSTOMERS, created_by_staff_id FK->STAFF,
                      booking_date, start_date, expected_return_date, booking_status, site_address,
                      cancelled_date, cancellation_reason)
BOOKING_ITEMS        (booking_item_id PK, booking_id FK->BOOKINGS, equipment_id FK->EQUIPMENT_UNITS,
                      agreed_daily_rate)                               UQ (booking_id, equipment_id)
SECURITY_DEPOSITS    (deposit_id PK, booking_id FK->BOOKINGS UQ, required_amount, collected_amount,
                      collected_date, refunded_amount, retained_amount, settled_date,
                      retention_reason, deposit_status)
PAYMENTS             (payment_id PK, booking_id FK->BOOKINGS, amount, payment_date, payment_method,
                      payment_type, payment_status, reference_no UQ)
EQUIPMENT_RETURNS    (return_id PK, booking_item_id FK->BOOKING_ITEMS UQ, return_date,
                      received_by_staff_id FK->STAFF, return_condition, late_charge, damage_charge,
                      damage_description, return_notes)
MAINTENANCE_RECORDS  (maintenance_id PK, equipment_id FK->EQUIPMENT_UNITS, technician_staff_id FK->STAFF,
                      related_return_id FK->EQUIPMENT_RETURNS UQ, maintenance_type, maintenance_status,
                      scheduled_start, scheduled_end, actual_start, actual_end, maintenance_cost,
                      description)
BOOKING_STATUS_LOG   (log_id PK, booking_id FK->BOOKINGS, old_status, new_status, changed_at, changed_by)
```

**Consistency check.** The ER diagram, the relational schema, the data dictionary (Section 6) and the database itself describe the same 14 tables, 112 columns and 16 foreign keys. The data dictionary was generated from the installed database (information_schema), and Section 7.1 shows the constraint counts read from the live database.

![Figure 1](../diagrams/ER_Diagram_Conceptual_Chen.png)

*Figure 1: ER diagram of the rental database (Chen notation, all attributes).*

![Figure 2](../diagrams/Relational_Schema_Diagram.png)

*Figure 2: Relational schema diagram of all 14 tables (Crow's Foot notation with PK, FK and UQ keys).*

# 6. Data Dictionary

This section gives a separate data dictionary for each of the 14 tables of construction_rental_db. The data types and constraints were read from information_schema of the installed database, so they match the real tables exactly (Section 7.1 shows the constraint counts read from the live database); the descriptions were written by the team. The PK / FK column shows PK for a primary key and FK for a foreign key with the referenced table and column. Every table uses the InnoDB engine and the utf8mb4 character set; money columns are DECIMAL, and MySQL stores BOOLEAN as TINYINT(1) (1 = TRUE, 0 = FALSE).

| # | Table | Purpose | Columns |
|---|---|---|---|
| 1 | system_settings | Single-row configuration: the business date used as "today" by every view and procedure, the late-fee multiplier and the maximum rental length | 4 |
| 2 | depots | Company yards where machines are parked when they are not on rent | 5 |
| 3 | staff | Employees; manager_id points to another staff row (recursive relationship) | 8 |
| 4 | customers | Individuals, companies and government bodies that rent machines | 12 |
| 5 | equipment_categories | Broad machine families (Excavators, Mobile Cranes, ...) | 3 |
| 6 | equipment_models | A type of machine from one manufacturer (e.g. JCB 3DX Super) with its list price, deposit and service interval | 10 |
| 7 | equipment_units | One physical machine with its own asset tag and serial number; availability is derived, not stored | 11 |
| 8 | bookings | Rental agreement header: who rents, for which inclusive period, and the lifecycle status | 10 |
| 9 | booking_items | Junction table resolving BOOKING M:N EQUIPMENT_UNIT; stores the agreed price | 4 |
| 10 | security_deposits | Refundable deposit of a booking (0 or 1 per booking) and how it was settled | 10 |
| 11 | payments | Money received from customers against rental, late and damage charges | 8 |
| 12 | equipment_returns | Return of one booking item (0 or 1 per item), which supports partial returns | 9 |
| 13 | maintenance_records | Planned and actual maintenance jobs; SCHEDULED and IN_PROGRESS jobs block bookings | 12 |
| 14 | booking_status_log | Audit trail of booking status changes, written automatically by triggers | 6 |

*Table 10: The 14 tables of construction_rental_db (112 columns in total).*

## 6.1 system_settings
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| settings_id | TINYINT | NOT NULL; DEFAULT 1; CHECK chk_settings_single_row | **PK** | Always 1 (CHECK) - guarantees a single configuration row |
| business_date | DATE | NULL allowed | — | Business 'today' (2026-11-20 in the demo); NULL = use the real CURDATE() |
| late_fee_multiplier | DECIMAL(4,2) | NOT NULL; DEFAULT 1.50; CHECK chk_settings_multiplier | — | Late fee per late day = agreed daily rate x this multiplier (1.50) |
| max_rental_days | SMALLINT | NOT NULL; DEFAULT 180; CHECK chk_settings_max_days | — | Longest booking allowed, in days (180) |

*Table 11: Data dictionary of the system_settings table: single-row configuration: the business date used as 'today' by every view and procedure, the late-fee multiplier and the maximum rental length.*
<div class="ddnotes">
<p><b>CHECK constraints:</b> <code>chk_settings_max_days</code>: <code>(max_rental_days between 1 and 730)</code>; <code>chk_settings_multiplier</code>: <code>((late_fee_multiplier &gt;= 1.00) and (late_fee_multiplier &lt;= 5.00))</code>; <code>chk_settings_single_row</code>: <code>(settings_id = 1)</code></p>

## 6.2 depots
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| depot_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the yard |
| depot_name | VARCHAR(60) | NOT NULL; UNIQUE (uq_depots_name) | — | Unique yard name |
| city | VARCHAR(60) | NOT NULL | — | City of the yard |
| state | VARCHAR(60) | NOT NULL | — | State of the yard |
| phone | VARCHAR(13) | NOT NULL; CHECK chk_depots_phone | — | Yard contact number, format +91XXXXXXXXXX |

*Table 12: Data dictionary of the depots table: company yards where machines are parked when they are not on rent.*
<div class="ddnotes">
<p><b>CHECK constraints:</b> <code>chk_depots_phone</code>: <code>regexp_like(phone,'^\+91[6-9][0-9]{9}$')</code></p>

## 6.3 staff
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| staff_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the employee |
| full_name | VARCHAR(100) | NOT NULL | — | Employee name |
| staff_role | ENUM('MANAGER','RENTAL_AGENT','TECHNICIAN','ACCOUNTANT') | NOT NULL | — | MANAGER, RENTAL_AGENT, TECHNICIAN or ACCOUNTANT - drives business permissions |
| phone | VARCHAR(13) | NOT NULL; UNIQUE (uq_staff_phone); CHECK chk_staff_phone | — | Unique mobile number |
| email | VARCHAR(100) | NOT NULL; UNIQUE (uq_staff_email); CHECK chk_staff_email | — | Unique work e-mail |
| hire_date | DATE | NOT NULL | — | Date of joining |
| manager_id | INT | NULL allowed | FK → staff.staff_id | Staff member this person reports to (NULL for the top manager); SET NULL if the manager row is deleted |
| is_active | TINYINT(1) | NOT NULL; DEFAULT 1 | — | FALSE = left the company; kept for history instead of deleting |

*Table 13: Data dictionary of the staff table: employees. `manager_id` points to another staff row (recursive relationship, used for the SELF JOIN demo).*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_staff_manager</code>: <code>manager_id</code> → <code>staff</code> (ON DELETE SET NULL, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_staff_email</code>: <code>(email like '%_@_%._%')</code>; <code>chk_staff_phone</code>: <code>regexp_like(phone,'^\+91[6-9][0-9]{9}$')</code></p>

## 6.4 customers
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| customer_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the customer |
| customer_type | ENUM('INDIVIDUAL','COMPANY','GOVERNMENT') | NOT NULL; CHECK chk_customers_org | — | INDIVIDUAL, COMPANY or GOVERNMENT (government customers pay no deposit) |
| full_name | VARCHAR(100) | NOT NULL | — | Person's name, or contact person for an organisation |
| organisation_name | VARCHAR(150) | NULL allowed; CHECK chk_customers_org | — | Company / department name; mandatory unless INDIVIDUAL (CHECK) |
| phone | VARCHAR(13) | NOT NULL; UNIQUE (uq_customers_phone); CHECK chk_customers_phone | — | Unique mobile number +91XXXXXXXXXX (CHECK with REGEXP) |
| email | VARCHAR(100) | NULL allowed; UNIQUE (uq_customers_email); CHECK chk_customers_email | — | Unique e-mail (optional) |
| address_line | VARCHAR(200) | NOT NULL | — | Street address (atomic address parts = 1NF) |
| city | VARCHAR(60) | NOT NULL | — | City |
| state | VARCHAR(60) | NOT NULL | — | State / UT |
| pincode | CHAR(6) | NOT NULL; CHECK chk_customers_pincode | — | 6-digit Indian PIN code, cannot start with 0 |
| registration_date | DATE | NOT NULL; DEFAULT (curdate()) | — | Date the customer was registered |
| is_active | TINYINT(1) | NOT NULL; DEFAULT 1 | — | FALSE = blocked/deactivated; inactive customers cannot book |

*Table 14: Data dictionary of the customers table: individuals, companies and government bodies that rent machines.*
<div class="ddnotes">
<p><b>CHECK constraints:</b> <code>chk_customers_email</code>: <code>((email is null) or (email like '%_@_%._%'))</code>; <code>chk_customers_org</code>: <code>((customer_type = 'INDIVIDUAL') or (organisation_name is not null))</code>; <code>chk_customers_phone</code>: <code>regexp_like(phone,'^\+91[6-9][0-9]{9}$')</code>; <code>chk_customers_pincode</code>: <code>regexp_like(pincode,'^[1-9][0-9]{5}$')</code></p>

## 6.5 equipment_categories
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| category_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the category |
| category_name | VARCHAR(60) | NOT NULL; UNIQUE (uq_categories_name) | — | Unique category name |
| description | VARCHAR(255) | NULL allowed | — | What the category is used for |

*Table 15: Data dictionary of the equipment_categories table: broad machine families (Excavators, Cranes, ...).*

## 6.6 equipment_models
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| model_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the model |
| category_id | INT | NOT NULL | FK → equipment_categories.category_id | Category the model belongs to |
| manufacturer | VARCHAR(60) | NOT NULL; UNIQUE (uq_models_make_name: manufacturer, model_name) | — | Maker (Caterpillar, JCB, ...); unique together with model_name |
| model_name | VARCHAR(60) | NOT NULL; UNIQUE (uq_models_make_name: manufacturer, model_name) | — | Model designation |
| capacity_spec | VARCHAR(80) | NULL allowed | — | Key specification in words (weight, bucket size, kVA ...) |
| engine_power_hp | SMALLINT | NULL allowed; CHECK chk_models_hp | — | Engine power in horsepower |
| fuel_type | ENUM('DIESEL','PETROL','ELECTRIC') | NOT NULL; DEFAULT DIESEL | — | DIESEL, PETROL or ELECTRIC |
| daily_rate | DECIMAL(10,2) | NOT NULL; CHECK chk_models_rate | — | CURRENT list price per day in INR (> 0) |
| deposit_per_unit | DECIMAL(10,2) | NOT NULL; CHECK chk_models_deposit | — | Security deposit required per unit in INR |
| service_interval_rental_days | SMALLINT | NOT NULL; DEFAULT 30; CHECK chk_models_interval | — | Preventive service due after this many rental days |

*Table 16: Data dictionary of the equipment_models table: a type of machine from one manufacturer (e.g. JCB 3DX Super) with its current list price, deposit and service interval.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_models_category</code>: <code>category_id</code> → <code>equipment_categories</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_models_deposit</code>: <code>(deposit_per_unit &gt;= 0)</code>; <code>chk_models_hp</code>: <code>((engine_power_hp is null) or (engine_power_hp &gt; 0))</code>; <code>chk_models_interval</code>: <code>(service_interval_rental_days &gt; 0)</code>; <code>chk_models_rate</code>: <code>(daily_rate &gt; 0)</code></p>
<p><b>Composite UNIQUE keys:</b> <code>uq_models_make_name</code> (manufacturer, model_<wbr>name)</p>

## 6.7 equipment_units
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| equipment_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the physical machine |
| model_id | INT | NOT NULL | FK → equipment_models.model_id | Which model this machine is |
| depot_id | INT | NOT NULL | FK → depots.depot_id | Home yard of the machine |
| asset_tag | VARCHAR(20) | NOT NULL; UNIQUE (uq_units_asset_tag) | — | Company asset label, e.g. CER-EXC-001 (unique) |
| serial_number | VARCHAR(40) | NOT NULL; UNIQUE (uq_units_serial) | — | Manufacturer chassis/serial number (unique) |
| manufacture_year | SMALLINT | NOT NULL; CHECK chk_units_year | — | Year of manufacture |
| purchase_date | DATE | NOT NULL; CHECK chk_units_retired | — | Date bought; machine cannot be booked before it |
| purchase_cost | DECIMAL(12,2) | NOT NULL; CHECK chk_units_cost | — | Purchase price in INR |
| condition_rating | ENUM('EXCELLENT','GOOD','FAIR','POOR') | NOT NULL; DEFAULT GOOD | — | EXCELLENT, GOOD, FAIR or POOR |
| lifecycle_status | ENUM('ACTIVE','RETIRED') | NOT NULL; DEFAULT ACTIVE; CHECK chk_units_retired | — | ACTIVE or RETIRED; daily availability is derived, not stored |
| retired_date | DATE | NULL allowed; CHECK chk_units_retired | — | Required when RETIRED, NULL when ACTIVE (CHECK) |

*Table 17: Data dictionary of the equipment_units table: one physical machine with its own asset tag and serial number. Availability is derived, not stored here.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_units_depot</code>: <code>depot_id</code> → <code>depots</code> (ON DELETE RESTRICT, ON UPDATE CASCADE); <code>fk_units_model</code>: <code>model_id</code> → <code>equipment_models</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_units_cost</code>: <code>(purchase_cost &gt; 0)</code>; <code>chk_units_retired</code>: <code>(((lifecycle_status = 'ACTIVE') and (retired_date is null)) or ((lifecycle_status = 'RETIRED') and (retired_date is not null) and (retired_date &gt;= purchase_date)))</code>; <code>chk_units_year</code>: <code>(manufacture_year between 1990 and 2100)</code></p>

## 6.8 bookings
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| booking_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the booking |
| customer_id | INT | NOT NULL | FK → customers.customer_id | Customer who rents |
| created_by_staff_id | INT | NOT NULL | FK → staff.staff_id | Agent/manager who made the booking |
| booking_date | DATE | NOT NULL; CHECK chk_bookings_advance | — | Date the booking was made (start_date >= booking_date) |
| start_date | DATE | NOT NULL; CHECK chk_bookings_advance; CHECK chk_bookings_period | — | First rental day (inclusive) |
| expected_return_date | DATE | NOT NULL; CHECK chk_bookings_period | — | Last rental day (inclusive); days = DATEDIFF + 1 |
| booking_status | ENUM('RESERVED','ACTIVE','COMPLETED','CANCELLED') | NOT NULL; DEFAULT RESERVED; CHECK chk_bookings_cancel | — | RESERVED -> ACTIVE -> COMPLETED, or RESERVED -> CANCELLED |
| site_address | VARCHAR(200) | NOT NULL | — | Construction site the machines go to |
| cancelled_date | DATE | NULL allowed; CHECK chk_bookings_cancel | — | Set only for CANCELLED bookings (CHECK) |
| cancellation_reason | VARCHAR(200) | NULL allowed; CHECK chk_bookings_cancel | — | Mandatory when CANCELLED |

*Table 18: Data dictionary of the bookings table: rental agreement header: who rents, for which inclusive period, and the lifecycle status.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_bookings_customer</code>: <code>customer_id</code> → <code>customers</code> (ON DELETE RESTRICT, ON UPDATE CASCADE); <code>fk_bookings_staff</code>: <code>created_by_staff_id</code> → <code>staff</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_bookings_advance</code>: <code>(start_date &gt;= booking_date)</code>; <code>chk_bookings_cancel</code>: <code>(((booking_status = 'CANCELLED') and (cancelled_date is not null) and (cancellation_reason is not null)) or ((booking_status &lt;&gt; 'CANCELLED') and (cancelled_date is null)))</code>; <code>chk_bookings_period</code>: <code>(expected_return_date &gt;= start_date)</code></p>

## 6.9 booking_items
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| booking_item_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the booking line |
| booking_id | INT | NOT NULL; UNIQUE (uq_booking_items_unit: booking_id, equipment_id) | FK → bookings.booking_id | Booking this line belongs to |
| equipment_id | INT | NOT NULL; UNIQUE (uq_booking_items_unit: booking_id, equipment_id) | FK → equipment_units.equipment_id | Physical machine rented; (booking_id, equipment_id) is unique |
| agreed_daily_rate | DECIMAL(10,2) | NOT NULL; CHECK chk_items_rate | — | Price per day agreed at booking time (historical snapshot) |

*Table 19: Data dictionary of the booking_items table: junction table resolving BOOKING M:N EQUIPMENT_UNIT; stores the agreed price snapshot.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_items_booking</code>: <code>booking_id</code> → <code>bookings</code> (ON DELETE RESTRICT, ON UPDATE CASCADE); <code>fk_items_equipment</code>: <code>equipment_id</code> → <code>equipment_units</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_items_rate</code>: <code>(agreed_daily_rate &gt; 0)</code></p>
<p><b>Composite UNIQUE keys:</b> <code>uq_booking_items_unit</code> (booking_<wbr>id, equipment_<wbr>id)</p>

## 6.10 security_deposits
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| deposit_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the deposit |
| booking_id | INT | NOT NULL; UNIQUE (uq_deposits_booking) | FK → bookings.booking_id | Booking secured (UNIQUE -> at most one deposit per booking) |
| required_amount | DECIMAL(12,2) | NOT NULL; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg | — | Sum of model deposits at booking time |
| collected_amount | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_status | — | Money actually received (0 until collected) |
| collected_date | DATE | NULL allowed; CHECK chk_deposits_dates; CHECK chk_deposits_status | — | When it was collected |
| refunded_amount | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_status | — | Returned to the customer |
| retained_amount | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_retention; CHECK chk_deposits_status | — | Kept to cover late/damage/unpaid charges |
| settled_date | DATE | NULL allowed; CHECK chk_deposits_dates; CHECK chk_deposits_status | — | When the deposit was refunded/retained |
| retention_reason | VARCHAR(200) | NULL allowed; CHECK chk_deposits_retention | — | Why money was retained (mandatory if retained > 0) |
| deposit_status | ENUM('PENDING','HELD','REFUNDED','PARTIALLY_REFUNDED','FORFEITED','CANCELLED') | NOT NULL; DEFAULT PENDING; CHECK chk_deposits_status | — | PENDING, HELD, REFUNDED, PARTIALLY_REFUNDED, FORFEITED or CANCELLED - must match the amounts (CHECK) |

*Table 20: Data dictionary of the security_deposits table: refundable deposit for a booking (0 or 1 per booking) and how it was settled.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_deposits_booking</code>: <code>booking_id</code> → <code>bookings</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_deposits_balance</code>: <code>((collected_amount &lt;= required_amount) and ((refunded_amount + retained_amount) &lt;= collected_amount))</code>; <code>chk_deposits_dates</code>: <code>((settled_date is null) or (collected_date is null) or (settled_date &gt;= collected_date))</code>; <code>chk_deposits_nonneg</code>: <code>((required_amount &gt; 0) and (collected_amount &gt;= 0) and (refunded_amount &gt;= 0) and (retained_amount &gt;= 0))</code>; <code>chk_deposits_retention</code>: <code>((retained_amount = 0) or (retention_reason is not null))</code>; <code>chk_deposits_status</code>: <code>(((deposit_status = 'PENDING') and (collected_amount = 0) and (refunded_amount = 0) and (retained_amount = 0) and (settled_date is null)) or ((deposit_status = 'CANCELLED') and (collected_amount = 0) and (refunded_amount = 0) and (retained_amount = 0)) or ((deposit_status = 'HELD') and (collected_amount &gt; 0) and (collected_date is not null) and (refunded_amount = 0) and (retained_amount = 0) and (settled_date is null)) or ((deposit_status = 'REFUNDED') and (collected_amount &gt; 0) and (refunded_amount = collected_amount) and (retained_amount = 0) and (settled_date is not null)) or ((deposit_status = 'PARTIALLY_REFUNDED') and (refunded_amount &gt; 0) and (retained_amount &gt; 0) and ((refunded_amount + retained_amount) = collected_amount) and (settled_date is not null)) or ((deposit_status = 'FORFEITED') and (collected_amount &gt; 0) and (retained_amount = collected_amount) and (refunded_amount = 0) and (settled_date is not null)))</code></p>

## 6.11 payments
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| payment_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the payment |
| booking_id | INT | NOT NULL | FK → bookings.booking_id | Booking being paid for |
| amount | DECIMAL(12,2) | NOT NULL; CHECK chk_payments_amount | — | Amount in INR (> 0) |
| payment_date | DATE | NOT NULL | — | Date received |
| payment_method | ENUM('CASH','UPI','CARD','BANK_TRANSFER','CHEQUE') | NOT NULL; CHECK chk_payments_reference | — | CASH, UPI, CARD, BANK_TRANSFER or CHEQUE |
| payment_type | ENUM('ADVANCE','BALANCE','LATE_FEE','DAMAGE') | NOT NULL | — | ADVANCE, BALANCE, LATE_FEE or DAMAGE (purpose) |
| payment_status | ENUM('PENDING','COMPLETED','FAILED','REFUNDED') | NOT NULL; DEFAULT COMPLETED | — | PENDING, COMPLETED, FAILED or REFUNDED - only COMPLETED counts as received |
| reference_no | VARCHAR(40) | NULL allowed; UNIQUE (uq_payments_reference); CHECK chk_payments_reference | — | UPI/NEFT/cheque reference; unique; required unless CASH |

*Table 21: Data dictionary of the payments table: money received from customers against rental, late and damage charges.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_payments_booking</code>: <code>booking_id</code> → <code>bookings</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_payments_amount</code>: <code>(amount &gt; 0)</code>; <code>chk_payments_reference</code>: <code>((payment_method = 'CASH') or (reference_no is not null))</code></p>

## 6.12 equipment_returns
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| return_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the return |
| booking_item_id | INT | NOT NULL; UNIQUE (uq_returns_item) | FK → booking_items.booking_item_id | Line returned (UNIQUE -> a machine is returned once per booking) |
| return_date | DATE | NOT NULL | — | Actual return date |
| received_by_staff_id | INT | NOT NULL | FK → staff.staff_id | Staff member who inspected the machine |
| return_condition | ENUM('GOOD','MINOR_DAMAGE','MAJOR_DAMAGE') | NOT NULL; DEFAULT GOOD; CHECK chk_returns_damage | — | GOOD, MINOR_DAMAGE or MAJOR_DAMAGE |
| late_charge | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_returns_charges | — | late days x agreed rate x multiplier, fixed at return time |
| damage_charge | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_returns_charges; CHECK chk_returns_damage | — | Repair cost charged to the customer (0 if GOOD) |
| damage_description | VARCHAR(255) | NULL allowed; CHECK chk_returns_damage | — | What was damaged (required if not GOOD) |
| return_notes | VARCHAR(255) | NULL allowed | — | Free-text remarks |

*Table 22: Data dictionary of the equipment_returns table: return of one booking item (0 or 1 per item), which supports partial returns. Late and damage charges are fixed here.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_returns_item</code>: <code>booking_item_id</code> → <code>booking_items</code> (ON DELETE RESTRICT, ON UPDATE CASCADE); <code>fk_returns_staff</code>: <code>received_by_staff_id</code> → <code>staff</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_returns_charges</code>: <code>((late_charge &gt;= 0) and (damage_charge &gt;= 0))</code>; <code>chk_returns_damage</code>: <code>(((return_condition = 'GOOD') and (damage_charge = 0)) or ((return_condition &lt;&gt; 'GOOD') and (damage_description is not null)))</code></p>

## 6.13 maintenance_records
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| maintenance_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the job |
| equipment_id | INT | NOT NULL | FK → equipment_units.equipment_id | Machine being maintained |
| technician_staff_id | INT | NULL allowed | FK → staff.staff_id | In-house technician; NULL = external workshop |
| related_return_id | INT | NULL allowed; UNIQUE (uq_maintenance_return) | FK → equipment_returns.return_id | Return whose damage this job repairs (optional, unique) |
| maintenance_type | ENUM('PREVENTIVE','CORRECTIVE','INSPECTION') | NOT NULL | — | PREVENTIVE, CORRECTIVE or INSPECTION |
| maintenance_status | ENUM('SCHEDULED','IN_PROGRESS','COMPLETED','CANCELLED') | NOT NULL; DEFAULT SCHEDULED; CHECK chk_maint_status_dates | — | SCHEDULED, IN_PROGRESS, COMPLETED or CANCELLED |
| scheduled_start | DATE | NOT NULL; CHECK chk_maint_sched_period | — | Planned first day |
| scheduled_end | DATE | NOT NULL; CHECK chk_maint_sched_period | — | Planned last day |
| actual_start | DATE | NULL allowed; CHECK chk_maint_actual_period; CHECK chk_maint_status_dates | — | Real start (set when IN_PROGRESS) |
| actual_end | DATE | NULL allowed; CHECK chk_maint_actual_period; CHECK chk_maint_status_dates | — | Real finish (set when COMPLETED) |
| maintenance_cost | DECIMAL(10,2) | NOT NULL; DEFAULT 0.00; CHECK chk_maint_cost | — | Cost to the company in INR |
| description | VARCHAR(255) | NOT NULL | — | Work done / planned |

*Table 23: Data dictionary of the maintenance_records table: planned and actual maintenance jobs; SCHEDULED and IN_PROGRESS jobs block bookings.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_maint_equipment</code>: <code>equipment_id</code> → <code>equipment_units</code> (ON DELETE RESTRICT, ON UPDATE CASCADE); <code>fk_maint_return</code>: <code>related_return_id</code> → <code>equipment_returns</code> (ON DELETE RESTRICT, ON UPDATE CASCADE); <code>fk_maint_technician</code>: <code>technician_staff_id</code> → <code>staff</code> (ON DELETE SET NULL, ON UPDATE CASCADE)</p>
<p><b>CHECK constraints:</b> <code>chk_maint_actual_period</code>: <code>((actual_end is null) or (actual_end &gt;= actual_start))</code>; <code>chk_maint_cost</code>: <code>(maintenance_cost &gt;= 0)</code>; <code>chk_maint_sched_period</code>: <code>(scheduled_end &gt;= scheduled_start)</code>; <code>chk_maint_status_dates</code>: <code>(((maintenance_status in ('SCHEDULED','CANCELLED')) and (actual_start is null) and (actual_end is null)) or ((maintenance_status = 'IN_PROGRESS') and (actual_start is not null) and (actual_end is null)) or ((maintenance_status = 'COMPLETED') and (actual_start is not null) and (actual_end is not null)))</code></p>

## 6.14 booking_status_log
| Column name | Data type | Constraints | PK / FK | Description |
|---|---|---|---|---|
| log_id | INT | NOT NULL; AUTO_INCREMENT | **PK** | Surrogate key of the log entry |
| booking_id | INT | NOT NULL | FK → bookings.booking_id | Booking whose status changed |
| old_status | VARCHAR(20) | NULL allowed | — | Previous status (NULL for the first entry) |
| new_status | VARCHAR(20) | NOT NULL | — | New status |
| changed_at | DATETIME | NOT NULL; DEFAULT (CURRENT_TIMESTAMP) | — | Timestamp of the change |
| changed_by | VARCHAR(100) | NOT NULL | — | MySQL account that made the change (CURRENT_USER()) |

*Table 24: Data dictionary of the booking_status_log table: audit trail of booking status changes, written automatically by triggers.*
<div class="ddnotes">
<p><b>Foreign keys:</b> <code>fk_log_booking</code>: <code>booking_id</code> → <code>bookings</code> (ON DELETE RESTRICT, ON UPDATE CASCADE)</p>

# 7. Database Implementation

The database was implemented in MySQL Workbench by running the project scripts. sql/00_master_setup.sql builds everything in one run: it is the concatenation of 01_create_database.sql (CREATE DATABASE, the 14 tables with all constraints, indexes and two ALTER TABLE statements), 02_seed_data.sql (284 sample rows), 06_views.sql, 07_procedures_functions.sql and 08_triggers.sql. The other scripts demonstrate the SQL commands: 03_basic_queries.sql, 04_joins_and_subqueries.sql, 05_advanced_queries.sql (25 business reports), 09_transactions.sql, 11_indexing_and_explain.sql, 13_ddl_alter_drop_and_views.sql, 14_integrity_validation_tests.sql and 15_normalization_demo.sql. Each subsection below gives the SQL followed by its output. Every output figure is a cropped screenshot of the MySQL Workbench window: the query editor with the statements that were executed, the result grid and, where useful, the Action Output panel with the server's response.

## 7.1 Creating the Database and Tables

The database is created with CREATE DATABASE, and the 14 tables are created in dependency order so that every parent table exists before the table that references it. The bookings table below shows a primary key, two foreign keys, NOT NULL, DEFAULT, ENUM and CHECK constraints together; the other 13 tables follow the same pattern and are described in Section 6.

```sql
DROP DATABASE IF EXISTS construction_rental_db;      -- clean re-install
CREATE DATABASE construction_rental_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE construction_rental_db;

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

![Figure 3](../submission/07_Screenshots/s00_master_setup.jpg)

*Figure 3: Executing 00_master_setup.sql in MySQL Workbench: the final status row confirms 14 tables, 8 views, 21 stored routines (7 functions and 14 procedures) and 12 triggers.*

![Figure 4](../submission/07_Screenshots/s01_show_tables.jpg)
![Figure 4](../submission/07_Screenshots/s02_describe_table.jpg)

*Figure 4: SHOW FULL TABLES lists the base tables and views of construction_rental_db; DESCRIBE bookings shows the created structure with PRI and MUL keys, NOT NULL columns, the ENUM status with DEFAULT 'RESERVED' and AUTO_INCREMENT.*

![Figure 5](../submission/07_Screenshots/s03_constraints.jpg)

*Figure 5: Number of declared constraints of each type, read from information_schema: 34 CHECK, 16 FOREIGN KEY, 14 PRIMARY KEY and 14 UNIQUE.*

## 7.2 Modifying and Dropping Tables (ALTER and DROP)

ALTER TABLE is used in the creation script itself, to add the two foreign keys that are easiest to define once all tables exist (the self-reference of staff and the link from maintenance to returns). All other forms of ALTER TABLE were demonstrated on the depots table in 13_ddl_alter_drop_and_views.sql: two columns are added, a data type is changed, a column is renamed, a default and a CHECK constraint and an index are added, and finally everything is dropped again so that the original structure is restored. CREATE, RENAME, TRUNCATE, DROP FOREIGN KEY and DROP TABLE were demonstrated on a separate staging table, so the main schema is not affected.

```sql
ALTER TABLE staff ADD CONSTRAINT fk_staff_manager FOREIGN KEY (manager_id)
    REFERENCES staff (staff_id) ON DELETE SET NULL ON UPDATE CASCADE;              -- in 01_create_database.sql
ALTER TABLE maintenance_records ADD CONSTRAINT fk_maint_return FOREIGN KEY (related_return_id)
    REFERENCES equipment_returns (return_id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE depots ADD COLUMN opening_date DATE NULL AFTER state;                   -- add columns
ALTER TABLE depots ADD COLUMN yard_area_sqm INT NOT NULL DEFAULT 5000;
ALTER TABLE depots MODIFY COLUMN yard_area_sqm MEDIUMINT UNSIGNED NOT NULL DEFAULT 5000;   -- change type
ALTER TABLE depots RENAME COLUMN yard_area_sqm TO yard_area_m2;                     -- rename column
ALTER TABLE depots ADD CONSTRAINT chk_depots_area CHECK (yard_area_m2 BETWEEN 500 AND 200000);
ALTER TABLE depots DROP CHECK chk_depots_area, DROP INDEX idx_depots_city,
                   DROP COLUMN opening_date, DROP COLUMN yard_area_m2;              -- restore
ALTER TABLE price_revision_staging RENAME TO price_revisions_2027;                  -- rename table
TRUNCATE TABLE price_revisions_2027;                                                -- rows removed, table kept
DROP TABLE price_revisions_2027;                                                    -- table removed
```

![Figure 6](../submission/07_Screenshots/s04_alter_table.jpg)
![Figure 6](../submission/07_Screenshots/s05_alter_describe.jpg)

*Figure 6: ALTER TABLE ... ADD COLUMN (existing rows get NULL or the DEFAULT 5000), MODIFY COLUMN, RENAME COLUMN, ALTER COLUMN ... SET DEFAULT, ADD CONSTRAINT ... CHECK and ADD INDEX, then the new structure shown by DESCRIBE depots.*

![Figure 7](../submission/07_Screenshots/s06_alter_check_error.jpg)

*Figure 7: The CHECK constraint added by ALTER TABLE works at once: a yard of 10 m² is rejected with error 3819.*

![Figure 8](../submission/07_Screenshots/s07_alter_revert.jpg)

*Figure 8: ALTER TABLE ... DROP CHECK, DROP INDEX and DROP COLUMN in one statement restore the original five columns of depots.*

![Figure 9](../submission/07_Screenshots/s08_create_truncate_drop.jpg)

*Figure 9: A staging table is created with PK, FK, CHECK and DEFAULT, filled, renamed, truncated, its foreign key dropped and the table dropped; DROP TABLE IF EXISTS then only gives a warning, and SHOW TABLES LIKE 'price%' returns nothing.*

## 7.3 Inserting Sample Records

02_seed_data.sql inserts realistic, fictional Indian data for every table: 18 customers with +91 mobile numbers and real PIN codes; 17 real machine models (Caterpillar CAT 320, JCB 3DX Super, Komatsu PC200-8, Tata Hitachi EX 200LC, ACE 14XW crane, Volvo SD110 roller, Kirloskar and Cummins generators and others) with prices in rupees; 32 physical machines; and 26 bookings that cover 15 business scenarios. Child rows are inserted after their parents because of the foreign keys.

```sql
INSERT INTO equipment_models (model_id, category_id, manufacturer, model_name, capacity_spec,
                              engine_power_hp, fuel_type, daily_rate, deposit_per_unit, service_interval_rental_days)
VALUES (1, 1, 'Caterpillar', 'CAT 320', '20 t operating weight, 1.0 m3 bucket', 160, 'DIESEL', 15000.00, 75000.00, 30),
       (4, 2, 'JCB', '3DX Super', '1.1 m3 loader, 0.26 m3 backhoe', 76, 'DIESEL', 5500.00, 30000.00, 30);
```

![Figure 10](../submission/07_Screenshots/s09_row_counts.jpg)

*Figure 10: Number of sample records in each table after loading 02_seed_data.sql.*

![Figure 11](../submission/07_Screenshots/s10_insert.jpg)

*Figure 11: INSERT of a new customer inside a transaction: the row receives its AUTO_INCREMENT id and the DEFAULT values (registration_date = today, is_active = 1); ROLLBACK then undoes it.*

## 7.4 UPDATE and DELETE Operations

UPDATE and DELETE were run inside transactions that end with ROLLBACK, so the sample data stays unchanged. Further UPDATE and DELETE tests, including blocked deletes and cascading updates, are in Section 9.

![Figure 12](../submission/07_Screenshots/s11_update.jpg)

*Figure 12: UPDATE of a customer's e-mail and city (1 row affected, visible in the SELECT inside the transaction), then ROLLBACK.*

![Figure 13](../submission/07_Screenshots/s12_delete.jpg)

*Figure 13: DELETE of a customer who has no bookings: 18 customers before, 17 after, then ROLLBACK. A customer with bookings cannot be deleted (test T33 in Section 9).*

## 7.5 SELECT with WHERE and ORDER BY

```sql
SELECT customer_id, organisation_name, full_name AS contact_person, city
FROM customers
WHERE customer_type = 'COMPANY' AND state = 'Punjab' AND is_active = TRUE
ORDER BY organisation_name;
-- relational algebra: π customer_id, organisation_name, full_name, city (σ type='COMPANY' ∧ state='Punjab' ∧ is_active (customers))
```

![Figure 14](../submission/07_Screenshots/s13_select_where_order.jpg)

*Figure 14: Active company customers in Punjab, sorted by organisation name: 7 rows.*

## 7.6 Aggregate Functions, GROUP BY and HAVING

COUNT, SUM, AVG, MIN and MAX summarise many rows into one value. GROUP BY forms one group per value and HAVING filters the groups after grouping, while WHERE filters rows before grouping.

![Figure 15](../submission/07_Screenshots/s14_aggregates.jpg)

*Figure 15: Statistics of completed payments: 25 payments, Rs 33,85,300 received, average Rs 1,35,412, smallest Rs 7,800 and largest Rs 4,00,000.*

![Figure 16](../submission/07_Screenshots/s15_group_by_having.jpg)

*Figure 16: Models in which the company has invested more than Rs 1 crore: GROUP BY forms one group per model and HAVING keeps only the groups above the limit.*

## 7.7 Joins

MySQL supports INNER, LEFT, RIGHT, CROSS and SELF joins but has no FULL OUTER JOIN keyword, so the full outer join is written as a LEFT JOIN combined with a RIGHT JOIN through UNION. A CROSS JOIN (Cartesian product) is used in query J7 of 04_joins_and_subqueries.sql to build the stock matrix of every category at every yard.

![Figure 17](../submission/07_Screenshots/s16_inner_join.jpg)

*Figure 17: INNER JOIN of bookings with customers and staff: every booking with its customer and the agent who made it.*

![Figure 18](../submission/07_Screenshots/s17_left_join.jpg)

*Figure 18: LEFT JOIN keeps every row of the left table: all 12 categories, including Tower Cranes with 0 models, which an INNER JOIN would drop.*

![Figure 19](../submission/07_Screenshots/s18_right_join.jpg)

*Figure 19: RIGHT JOIN keeps every row of the right table: all 32 machines with the number of times each was booked; never-booked machines show 0.*

```sql
SELECT t.full_name AS technician, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
LEFT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id
UNION
SELECT t.full_name, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
RIGHT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id;
```

![Figure 20](../submission/07_Screenshots/s19_full_outer_join.jpg)

*Figure 20: FULL OUTER JOIN equivalent (LEFT JOIN UNION RIGHT JOIN): technician Harish Kumar with no jobs (right side NULL) and job 4, done by an outside workshop (technician NULL), both appear.*

![Figure 21](../submission/07_Screenshots/s20_self_join.jpg)

*Figure 21: SELF JOIN of staff: each employee with the manager they report to (recursive relationship).*

## 7.8 Nested Queries and Subqueries

![Figure 22](../submission/07_Screenshots/s21_nested_subquery.jpg)

*Figure 22: Three levels of nested IN subqueries: the customers who rented an excavator (6 customers).*

![Figure 23](../submission/07_Screenshots/s22_correlated_subquery.jpg)

*Figure 23: Correlated subquery: the inner query uses the customer of the outer row, so each booking is compared with its own customer's average booking value.*

![Figure 24](../submission/07_Screenshots/s23_exists_not_exists.jpg)

*Figure 24: NOT EXISTS (anti-join): the two registered customers who have never made a booking.*

## 7.9 UNION, INTERSECT and MINUS

UNION and UNION ALL are supported directly. INTERSECT and MINUS are written with their standard MySQL equivalents, which work on every MySQL version; for MINUS the NOT IN, NOT EXISTS and LEFT JOIN ... IS NULL forms were all run and return the same rows.

| Operation | Relational algebra | MySQL implementation used |
|---|---|---|
| UNION | R ∪ S | UNION (removes duplicates), UNION ALL (keeps them) |
| INTERSECT | R ∩ S | ... WHERE x IN (SELECT x FROM S), or an INNER JOIN of the two results |
| MINUS | R − S | ... WHERE x NOT IN (SELECT x FROM S), NOT EXISTS, or LEFT JOIN ... WHERE S.key IS NULL |

*Table 25: Set operations and their MySQL form.*

![Figure 25](../submission/07_Screenshots/s24_union.jpg)

*Figure 25: UNION: one phone directory of customers and staff.*

![Figure 26](../submission/07_Screenshots/s25_intersect_equivalent.jpg)

*Figure 26: INTERSECT equivalent: machines that were both rented and maintained in 2026 (ids 3, 6, 11, 12, 16, 18, 19, 24 and 25).*

![Figure 27](../submission/07_Screenshots/s26_minus_equivalent.jpg)

*Figure 27: MINUS equivalent: active machines minus machines ever booked gives the 5 never-booked machines (5, 13, 21, 28 and 32).*

## 7.10 Views

A view is a stored SELECT that behaves like a virtual table. The project has 8 permanent views: vw_equipment_inventory, vw_active_rentals, vw_overdue_rentals, vw_customer_rental_history, vw_booking_financial_summary, vw_maintenance_summary, vw_equipment_revenue and vw_pending_deposit_refunds. Operations on views were demonstrated with a simple, updatable view on one table (13_ddl_alter_drop_and_views.sql): SELECT, INSERT, UPDATE and DELETE through the view change the base table customers, WITH CHECK OPTION refuses changes that would make a row leave the view, ALTER VIEW changes the definition and DROP VIEW removes only the definition, never the data. A view that uses GROUP BY and aggregate functions is not updatable.

```sql
CREATE VIEW vw_active_customers AS
SELECT customer_id, customer_type, full_name, organisation_name, phone, email,
       address_line, city, state, pincode, is_active
FROM customers
WHERE is_active = TRUE
WITH CHECK OPTION;
```

![Figure 28](../submission/07_Screenshots/s27_create_view.jpg)

*Figure 28: CREATE VIEW and SELECT from the view: 17 active customers (the inactive Bhatia Contractors is hidden).*

![Figure 29](../submission/07_Screenshots/s28_view_insert_update.jpg)

*Figure 29: INSERT and UPDATE through the view: the row is stored in the base table customers, with registration_date filled by its DEFAULT; then ROLLBACK.*

![Figure 30](../submission/07_Screenshots/s29_view_check_option_error.jpg)
![Figure 30](../submission/07_Screenshots/s30_view_delete.jpg)

*Figure 30: WITH CHECK OPTION: making a customer inactive through the view would make the row disappear from the view, so MySQL rejects it (error 1369); DELETE through the view removes the row from the base table (then ROLLBACK).*

![Figure 31](../submission/07_Screenshots/s31_view_alter_drop.jpg)
![Figure 31](../submission/07_Screenshots/s32_view_not_updatable.jpg)

*Figure 31: ALTER VIEW changes the definition, information_schema.views shows which views are updatable and DROP VIEW removes the view; a view built with GROUP BY cannot be updated (error 1288).*

![Figure 32](../submission/07_Screenshots/s33_business_view.jpg)

*Figure 32: Business view vw_booking_financial_summary: rental, late and damage charges, amount received and balance of every booking.*

![Figure 33](../submission/07_Screenshots/s34_view_inventory.jpg)

*Figure 33: View vw_equipment_inventory: the current state of each machine is derived from bookings and maintenance, not stored.*

## 7.11 Relational Algebra Written as SQL

Each operation of relational algebra has a direct SQL form. Union, intersection and difference are the queries of Section 7.9. Division is written with a double NOT EXISTS: a category qualifies if there is no depot at which it has no active machine.

| Operation | Relational algebra | SQL in this project |
|---|---|---|
| Selection | σ customer_type='COMPANY' (customers) | SELECT * ... WHERE customer_type = 'COMPANY' (Section 7.5) |
| Projection | π organisation_name, city (customers) | SELECT DISTINCT organisation_name, city ... |
| Union / Intersection / Difference | R ∪ S, R ∩ S, R − S | UNION; IN; NOT IN / NOT EXISTS (Section 7.9) |
| Cartesian product | depots × equipment_categories | FROM depots CROSS JOIN equipment_categories (query J7) |
| Natural / theta join | bookings ⋈ customers | JOIN ... ON b.customer_id = c.customer_id (Section 7.7) |
| Division | π category_id, depot_id (units ⋈ models) ÷ π depot_id (depots) | double NOT EXISTS (Figure below) |

*Table 26: Relational algebra operations and their SQL form.*

![Figure 34](../submission/07_Screenshots/s71_relational_division.jpg)

*Figure 34: Relational division: the categories that have an active machine at every depot. Excavators, Backhoe Loaders, Mobile Cranes and Diesel Generators are stocked at all three yards; every other category is missing from at least one yard.*

## 7.12 Indexing

InnoDB stores every table as a clustered B+ tree on its primary key, and every PRIMARY KEY, UNIQUE and FOREIGN KEY constraint creates an index automatically. 01_create_database.sql adds 11 secondary indexes for the frequent searches, for example the composite index idx_items_equipment_booking (equipment_id, booking_id), used by the availability check that runs for every booking, and idx_bookings_status_period (booking_status, start_date, expected_return_date). The leftmost-prefix rule applies: a composite index helps a query that filters on its first column. EXPLAIN shows which index the optimiser chooses; 11_indexing_and_explain.sql contains further EXPLAIN examples.

![Figure 35](../submission/07_Screenshots/s69_index_list.jpg)

*Figure 35: Indexes of bookings and booking_items read from information_schema.statistics: the clustered PRIMARY indexes, the UNIQUE index uq_booking_items_unit, the foreign-key index fk_bookings_staff and the composite secondary indexes (seq_in_index gives the column order).*

![Figure 36](../submission/07_Screenshots/s70_explain.jpg)

*Figure 36: EXPLAIN of the query "is machine 7 busy between 23 and 27 November?": booking_items is read with a ref lookup on idx_items_equipment_booking (Using index), and bookings and equipment_returns with eq_ref lookups on their PRIMARY and UNIQUE keys, so no table is scanned.*

# 8. Use Cases (Problem Statements)

Each use case below states a real problem of the rental company, the procedural SQL concepts used to solve it, the SQL code from 07_procedures_functions.sql or 08_triggers.sql, and the output of the test run in MySQL Workbench. The programs are created by 00_master_setup.sql (which uses DELIMITER $$). The use cases UC-2 to UC-12 form one continuous story: a new customer books a backhoe loader and a plate compactor for 23 to 27 November, pays a deposit and an advance, returns the compactor on time and the loader two days late, and settles the account. The business date is moved forward with sp_set_business_date so that each step happens "today". After the run the database was reset with 00_master_setup.sql.

| Use case | Problem statement (short) | Concepts used |
|---|---|---|
| UC-1 | Find the machines that are free on every day of a period | Stored function with IF / ELSEIF and CASE, locking reads; procedure with IN parameters and SIGNAL |
| UC-2 | Book several machines for a customer as one all-or-nothing operation | Procedure with IN / OUT parameters, WHILE loop, cursor with CONTINUE HANDLER, EXIT HANDLER, transaction, row lock |
| UC-3 | Never rent the same machine twice for overlapping dates | BEFORE INSERT trigger, SELECT ... FOR UPDATE, SIGNAL SQLSTATE '45000' |
| UC-4 | Calculate the rental charge of a booking | Deterministic and non-deterministic stored functions, functions in SELECT |
| UC-5 | Hand machines over only after the security deposit is paid | Procedures with transactions; BEFORE UPDATE trigger as a state machine |
| UC-6 | Take payments without ever exceeding the amount due | Procedure with validation, row lock, SIGNAL with a computed message |
| UC-7 | Record returns: partial, late and duplicate returns | Procedure with transaction, IF, function call; BEFORE / AFTER INSERT triggers |
| UC-8 | Settle the deposit: keep what is owed, refund the rest | Procedure, CASE expression, LEAST / GREATEST, transaction |
| UC-9 | Keep an automatic history of every booking status change | AFTER INSERT and AFTER UPDATE triggers, OLD and NEW, CURRENT_USER() |
| UC-10 | Cancel a reserved booking and close its money records | Procedure with several UPDATEs in one transaction |
| UC-11 | Schedule maintenance that never clashes with a rental | Procedure, function call, SIGNAL; BEFORE INSERT trigger |
| UC-12 | Produce a daily overdue report with priorities | Cursor, FETCH in a LOOP with LEAVE, CONTINUE HANDLER FOR NOT FOUND, temporary table |
| UC-13 | Two agents book the same machine at the same moment | Concurrent transactions, row lock (FOR UPDATE), READ COMMITTED |
| UC-14 | Save or undo a group of changes | START TRANSACTION, COMMIT, ROLLBACK, SAVEPOINT, ACID |

*Table 27: Use cases implemented with procedural SQL.*

## 8.1 UC-1: Find Machines Free for a Period

**Problem statement.** A customer asks for a backhoe loader from 23 to 27 November. The agent needs the list of machines that are free on every day of that period, with the estimated rent. A machine is not free if it is booked for an overlapping period, is still out on an overdue rental, is scheduled for maintenance, or is retired.

**Concepts used.** A stored function returning NULL or a reason code, with local variables, IF / ELSEIF and a CASE expression inside the query; locking reads (FOR SHARE) so that the check always sees the latest committed rows; a procedure with IN parameters that validates its input with SIGNAL and calls the function inside a SELECT.

```sql
CREATE FUNCTION fn_unit_conflict(p_equipment_id INT, p_start DATE, p_end DATE,
                                 p_ignore_booking_id INT, p_ignore_maintenance_id INT)
RETURNS VARCHAR(30)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_status   VARCHAR(10);
    DECLARE v_purchase DATE;
    DECLARE v_count    INT DEFAULT 0;
    DECLARE v_today    DATE DEFAULT fn_business_date();

    SELECT lifecycle_status, purchase_date INTO v_status, v_purchase
    FROM equipment_units WHERE equipment_id = p_equipment_id;

    IF v_status IS NULL THEN
        RETURN 'UNIT_NOT_FOUND';
    ELSEIF v_status = 'RETIRED' THEN
        RETURN 'UNIT_RETIRED';
    ELSEIF p_start < v_purchase THEN
        RETURN 'NOT_YET_PURCHASED';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM booking_items bi
    JOIN bookings b ON b.booking_id = bi.booking_id
    LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
    WHERE bi.equipment_id = p_equipment_id
      AND b.booking_status IN ('RESERVED','ACTIVE','COMPLETED')
      AND b.booking_id <> COALESCE(p_ignore_booking_id, 0)
      AND b.start_date <= p_end
      AND (CASE
               WHEN r.return_id IS NOT NULL THEN r.return_date
               WHEN b.booking_status = 'ACTIVE' AND b.expected_return_date < v_today THEN DATE('9999-12-31')
               ELSE b.expected_return_date
           END) >= p_start
    FOR SHARE;

    IF v_count > 0 THEN
        RETURN 'BOOKING_CONFLICT';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM maintenance_records mr
    WHERE mr.equipment_id = p_equipment_id
      AND mr.maintenance_status IN ('SCHEDULED','IN_PROGRESS','COMPLETED')
      AND mr.maintenance_id <> COALESCE(p_ignore_maintenance_id, 0)
      AND COALESCE(mr.actual_start, mr.scheduled_start) <= p_end
      AND (CASE mr.maintenance_status
               WHEN 'COMPLETED' THEN mr.actual_end
               WHEN 'IN_PROGRESS' THEN
                    IF(mr.scheduled_end < v_today, DATE('9999-12-31'), mr.scheduled_end)
               ELSE mr.scheduled_end
           END) >= p_start
    FOR SHARE;

    IF v_count > 0 THEN
        RETURN 'MAINTENANCE_CONFLICT';
    END IF;

    RETURN NULL;
END$$
```

```sql
CREATE PROCEDURE sp_check_availability(IN p_start DATE, IN p_end DATE, IN p_category_id INT)
BEGIN
    IF p_start IS NULL OR p_end IS NULL OR p_end < p_start THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid period: end date must be on or after start date';
    END IF;

    SELECT u.equipment_id,
           u.asset_tag,
           c.category_name,
           CONCAT(m.manufacturer, ' ', m.model_name)           AS machine,
           d.depot_name,
           u.condition_rating,
           m.daily_rate,
           fn_rental_days(p_start, p_end)                      AS rental_days,
           m.daily_rate * fn_rental_days(p_start, p_end)       AS estimated_rental,
           m.deposit_per_unit                                  AS deposit_per_unit
    FROM equipment_units u
    JOIN equipment_models     m ON m.model_id    = u.model_id
    JOIN equipment_categories c ON c.category_id = m.category_id
    JOIN depots               d ON d.depot_id    = u.depot_id
    WHERE u.lifecycle_status = 'ACTIVE'
      AND (p_category_id IS NULL OR c.category_id = p_category_id)
      AND fn_unit_conflict(u.equipment_id, p_start, p_end, NULL, NULL) IS NULL
    ORDER BY c.category_name, m.daily_rate, u.asset_tag;
END$$
```

Test: CALL sp_check_availability('2026-11-23', '2026-11-27', 2) for category 2 (backhoe loaders).

![Figure 37](../submission/07_Screenshots/s35_proc_availability.jpg)

*Figure 37: UC-1 output: only CER-BHL-002 and CER-BHL-003 are free for the whole period (CER-BHL-001 is on rent, CER-BHL-004 is booked from 25 November and CER-BHL-005 is retired), with 5 rental days and the estimated rent.*

## 8.2 UC-2: Book Several Machines as One Transaction

**Problem statement.** A booking consists of a booking row, one booking item per machine at today's price, and a security deposit. If any requested machine is not available, nothing at all may be saved, and two agents booking the same machine at the same moment must not both succeed.

**Concepts used.** A procedure with IN and OUT parameters; a WHILE loop that parses the list of machine ids into a temporary table; a cursor that walks the machines in ascending id order (deadlock-safe locking) with a CONTINUE HANDLER FOR NOT FOUND; SELECT ... FOR UPDATE on each machine row; an EXIT HANDLER that rolls everything back and passes the error on with RESIGNAL.

```sql
CREATE PROCEDURE sp_create_booking(
    IN  p_customer_id INT, IN p_staff_id INT, IN p_start DATE, IN p_end DATE,
    IN  p_equipment_ids VARCHAR(255), IN p_site_address VARCHAR(200), OUT p_booking_id INT)
BEGIN
    DECLARE v_today DATE DEFAULT fn_business_date();
    DECLARE v_list VARCHAR(255);  DECLARE v_token VARCHAR(20);  DECLARE v_unit_count INT DEFAULT 0;
    DECLARE v_cust_active BOOLEAN; DECLARE v_cust_type VARCHAR(12); DECLARE v_eq_id INT; DECLARE v_tag VARCHAR(20);
    DECLARE v_reason VARCHAR(30); DECLARE v_deposit DECIMAL(12,2) DEFAULT 0; DECLARE v_rate DECIMAL(10,2);
    DECLARE v_unit_deposit DECIMAL(10,2); DECLARE v_done INT DEFAULT 0; DECLARE v_msg VARCHAR(255);
    DECLARE cur_units CURSOR FOR SELECT equipment_id FROM tmp_requested_units ORDER BY equipment_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;                                       -- atomicity: undo everything
        DROP TEMPORARY TABLE IF EXISTS tmp_requested_units;
        SET p_booking_id = NULL;
        RESIGNAL;                                       -- pass the original error to the caller
    END;

    -- 1. validate the inputs (period, not in the past, maximum length, active agent or manager):
    --    each failed check is a  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '...'
    -- 2. parse '7,27' into a temporary table (WHILE loop)
    DROP TEMPORARY TABLE IF EXISTS tmp_requested_units;
    CREATE TEMPORARY TABLE tmp_requested_units (equipment_id INT PRIMARY KEY);
    SET v_list = CONCAT(REPLACE(p_equipment_ids, ' ', ''), ',');
    WHILE LOCATE(',', v_list) > 0 DO
        SET v_token = SUBSTRING_INDEX(v_list, ',', 1);
        SET v_list  = SUBSTRING(v_list, LOCATE(',', v_list) + 1);
        IF v_token <> '' THEN
            INSERT INTO tmp_requested_units VALUES (CAST(v_token AS UNSIGNED));
            SET v_unit_count = v_unit_count + 1;
        END IF;
    END WHILE;

    -- 3. the atomic part
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;
    SELECT is_active, customer_type INTO v_cust_active, v_cust_type
    FROM customers WHERE customer_id = p_customer_id FOR SHARE;
    IF v_cust_active IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer does not exist'; END IF;

    INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date,
                          expected_return_date, booking_status, site_address)
    VALUES (p_customer_id, p_staff_id, v_today, p_start, p_end, 'RESERVED', p_site_address);
    SET p_booking_id = LAST_INSERT_ID();

    OPEN cur_units;
    unit_loop: LOOP
        FETCH cur_units INTO v_eq_id;
        IF v_done = 1 THEN LEAVE unit_loop; END IF;
        SELECT u.asset_tag, m.daily_rate, m.deposit_per_unit INTO v_tag, v_rate, v_unit_deposit
        FROM equipment_units u JOIN equipment_models m ON m.model_id = u.model_id
        WHERE u.equipment_id = v_eq_id
        FOR UPDATE;                                     -- isolation: serialises bookings of this machine
        SET v_reason = fn_unit_conflict(v_eq_id, p_start, p_end, NULL, NULL);
        IF v_reason IS NOT NULL THEN
            SET v_msg = CONCAT('Equipment ', v_tag, ' is not available for the requested period (', v_reason, ')');
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;   -- -> EXIT handler -> ROLLBACK
        END IF;
        INSERT INTO booking_items (booking_id, equipment_id, agreed_daily_rate)
        VALUES (p_booking_id, v_eq_id, v_rate);         -- today's list price becomes the agreed price
        SET v_deposit = v_deposit + v_unit_deposit;
    END LOOP;
    CLOSE cur_units;

    IF v_cust_type <> 'GOVERNMENT' AND v_deposit > 0 THEN   -- government customers pay no deposit
        INSERT INTO security_deposits (booking_id, required_amount, deposit_status)
        VALUES (p_booking_id, v_deposit, 'PENDING');
    END IF;
    COMMIT;                                             -- durability: the booking is now permanent
    DROP TEMPORARY TABLE IF EXISTS tmp_requested_units;
    -- final SELECT: booking id, status, rental days, units booked, rental charge, deposit required
END$$
```

The listing omits the input checks of step 1 and two extra checks of step 2 (non-numeric and repeated ids), which are all SIGNAL statements; the complete procedure is in 07_procedures_functions.sql.

Test: a new customer, Brar Constructions, is registered with an INSERT and books CER-BHL-002 (machine 7) and the plate compactor CER-CMP-002 (machine 27) for 23 to 27 November.

![Figure 38](../submission/07_Screenshots/s53_uc2_register_and_book.jpg)

*Figure 38: UC-2 output: booking 27 is created with both machines at the list prices of the booking date (Rs 5,500 and Rs 900 per day) and a PENDING deposit of Rs 35,000.*

## 8.3 UC-3: Prevent Double Booking

**Problem statement.** The same machine must never be rented for overlapping periods, whichever program inserts the booking item, and also when two agents book it at the same moment (UC-13). A machine in the workshop or retired must also be refused.

**Concepts used.** A BEFORE INSERT trigger on booking_items using NEW; SELECT ... FOR UPDATE on the machine row, so that two inserts for the same machine run one after the other; the function fn_unit_conflict; SIGNAL SQLSTATE '45000' with a message that names the machine and the reason.

```sql
CREATE TRIGGER trg_booking_items_bi
BEFORE INSERT ON booking_items
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_start  DATE;
    DECLARE v_end    DATE;
    DECLARE v_tag    VARCHAR(20);
    DECLARE v_reason VARCHAR(30);
    DECLARE v_msg    VARCHAR(255);

    SELECT booking_status, start_date, expected_return_date INTO v_status, v_start, v_end
    FROM bookings WHERE booking_id = NEW.booking_id FOR SHARE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    END IF;
    IF v_status <> 'RESERVED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Machines can be added only to a RESERVED booking';
    END IF;

    SELECT asset_tag INTO v_tag FROM equipment_units WHERE equipment_id = NEW.equipment_id FOR UPDATE;
    IF v_tag IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Equipment does not exist';
    END IF;

    SET v_reason = fn_unit_conflict(NEW.equipment_id, v_start, v_end, NULL, NULL);
    IF v_reason IS NOT NULL THEN
        SET v_msg = CONCAT('Equipment ', v_tag, ' is not available for the requested period (', v_reason, ')');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$
```

Test: a second customer tries to book the same JCB (machine 7) for 25 to 26 November, which overlaps booking 27.

![Figure 39](../submission/07_Screenshots/s37_double_booking_error.jpg)

*Figure 39: UC-3 output: the booking is refused with error 1644 (BOOKING_CONFLICT) and nothing is saved. Tests T35 and T36 in Section 9 show the same refusal for a booked machine and for a machine in maintenance (MAINTENANCE_CONFLICT).*

## 8.4 UC-4: Calculate the Rental Charge

**Problem statement.** The rental charge must be calculated the same way everywhere: the agreed daily rate of every machine times the number of rental days, counting both the first and the last day. A cancelled booking earns nothing.

**Concepts used.** A deterministic function with no SQL access (fn_rental_days); a function that reads data with SELECT ... INTO, CASE and COALESCE (fn_booking_rental_charge); functions called inside a SELECT.

```sql
CREATE FUNCTION fn_rental_days(p_start DATE, p_end DATE)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
    RETURN DATEDIFF(p_end, p_start) + 1;
END$$
```

```sql
CREATE FUNCTION fn_booking_rental_charge(p_booking_id INT)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT 0;
    SELECT CASE WHEN b.booking_status = 'CANCELLED' THEN 0
                ELSE COALESCE(SUM(bi.agreed_daily_rate), 0)
                     * fn_rental_days(b.start_date, b.expected_return_date) END
      INTO v_total
    FROM bookings b
    LEFT JOIN booking_items bi ON bi.booking_id = b.booking_id
    WHERE b.booking_id = p_booking_id
    GROUP BY b.booking_id, b.booking_status, b.start_date, b.expected_return_date;
    RETURN COALESCE(v_total, 0);
END$$
```

![Figure 40](../submission/07_Screenshots/s54_uc4_rental_charge.jpg)

*Figure 40: UC-4 output: 5 rental days (23 to 27 November inclusive); 5,500 × 5 = 27,500 and 900 × 5 = 4,500, so the booking's rental charge is Rs 32,000.*

## 8.5 UC-5: Collect the Deposit Before Hand-over

**Problem statement.** Machines may be handed over only during the booked period and only after the security deposit has been collected. A booking may only move RESERVED → ACTIVE → COMPLETED or RESERVED → CANCELLED, and its customer and dates may not be changed afterwards.

**Concepts used.** Procedures that lock the booking row and run as transactions; a BEFORE UPDATE trigger on bookings that works as a state machine, comparing OLD and NEW values and checking related tables.

```sql
CREATE PROCEDURE sp_collect_deposit(IN p_booking_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_bstatus VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    START TRANSACTION;
    SELECT b.booking_status, sd.deposit_status INTO v_bstatus, v_status
    FROM bookings b LEFT JOIN security_deposits sd ON sd.booking_id = b.booking_id
    WHERE b.booking_id = p_booking_id
    FOR UPDATE;

    IF v_bstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    ELSEIF v_bstatus <> 'RESERVED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deposit can only be collected for a RESERVED booking';
    ELSEIF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This booking does not require a security deposit';
    ELSEIF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deposit has already been collected or closed';
    END IF;

    UPDATE security_deposits
       SET collected_amount = required_amount,
           collected_date   = fn_business_date(),
           deposit_status   = 'HELD'
     WHERE booking_id = p_booking_id;
    COMMIT;

    SELECT * FROM security_deposits WHERE booking_id = p_booking_id;
END$$
```

```sql
CREATE TRIGGER trg_bookings_bu
BEFORE UPDATE ON bookings
FOR EACH ROW
BEGIN
    DECLARE v_today    DATE DEFAULT fn_business_date();
    DECLARE v_items    INT;
    DECLARE v_open     INT;
    DECLARE v_deposit  VARCHAR(20);

    IF NEW.customer_id <> OLD.customer_id
       OR NEW.start_date <> OLD.start_date
       OR NEW.expected_return_date <> OLD.expected_return_date
       OR NEW.booking_date <> OLD.booking_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking customer and dates cannot be changed; cancel and create a new booking';
    END IF;

    IF NEW.booking_status <> OLD.booking_status THEN
        IF NOT ((OLD.booking_status = 'RESERVED' AND NEW.booking_status IN ('ACTIVE','CANCELLED'))
             OR (OLD.booking_status = 'ACTIVE'   AND NEW.booking_status = 'COMPLETED')) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid booking status transition';
        END IF;

        IF NEW.booking_status = 'ACTIVE' THEN
            SELECT COUNT(*) INTO v_items FROM booking_items WHERE booking_id = NEW.booking_id;
            IF v_items = 0 THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot start a rental with no machines';
            END IF;
            IF v_today < NEW.start_date OR v_today > NEW.expected_return_date THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Machines can be handed over only during the booked rental period';
            END IF;
            SET v_deposit = (SELECT deposit_status FROM security_deposits WHERE booking_id = NEW.booking_id);
            IF v_deposit IS NOT NULL AND v_deposit <> 'HELD' THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Security deposit must be collected before handover';
            END IF;
        END IF;

        IF NEW.booking_status = 'COMPLETED' THEN
            SELECT COUNT(*) INTO v_open
            FROM booking_items bi
            LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
            WHERE bi.booking_id = NEW.booking_id AND r.return_id IS NULL;
            IF v_open > 0 THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking cannot be COMPLETED while machines are still out';
            END IF;
        END IF;

        IF NEW.booking_status = 'CANCELLED' THEN
            IF NEW.cancellation_reason IS NULL OR TRIM(NEW.cancellation_reason) = '' THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A cancellation reason is required';
            END IF;
            SET NEW.cancelled_date = COALESCE(NEW.cancelled_date, v_today);
        END IF;
    END IF;
END$$
```

Test: on 23 November the agent first tries to hand the machines over before the deposit is paid, then collects the deposit and starts the rental.

![Figure 41](../submission/07_Screenshots/s55_uc5_handover_refused.jpg)

*Figure 41: UC-5 output (1): sp_start_rental(27) is refused by the trigger with error 1644, "Security deposit must be collected before handover".*

![Figure 42](../submission/07_Screenshots/s56_uc5_deposit_and_handover.jpg)

*Figure 42: UC-5 output (2): after sp_collect_deposit(27) the deposit of Rs 35,000 is HELD and the booking is ACTIVE.*

## 8.6 UC-6: Take Payments Without Overpayment

**Problem statement.** A cashier records payments by UPI, card, bank transfer, cheque or cash. The total received for a booking must never exceed its total charges, even if two cashiers take money for the same booking at the same moment.

**Concepts used.** A procedure with IN and OUT parameters that validates the amount, locks the booking row, computes the balance with two stored functions and raises a SIGNAL with a computed message. The triggers trg_payments_bi and trg_payments_bu apply the same rule to direct INSERT and UPDATE statements.

```sql
CREATE PROCEDURE sp_record_payment(
    IN  p_booking_id INT,
    IN  p_amount     DECIMAL(12,2),
    IN  p_method     VARCHAR(20),
    IN  p_type       VARCHAR(20),
    IN  p_reference  VARCHAR(40),
    OUT p_payment_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_balance DECIMAL(12,2);
    DECLARE v_msg VARCHAR(255);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; SET p_payment_id = NULL; RESIGNAL; END;

    SET p_payment_id = NULL;
    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;

    START TRANSACTION;
    SELECT booking_status INTO v_status FROM bookings WHERE booking_id = p_booking_id FOR UPDATE;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    ELSEIF v_status = 'CANCELLED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot take payment for a cancelled booking';
    END IF;

    SET v_balance = fn_booking_total_charges(p_booking_id) - fn_booking_amount_received(p_booking_id);
    IF p_amount > v_balance THEN
        SET v_msg = CONCAT('Payment of Rs ', p_amount, ' exceeds the balance due of Rs ', v_balance);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    INSERT INTO payments (booking_id, amount, payment_date, payment_method, payment_type, payment_status, reference_no)
    VALUES (p_booking_id, p_amount, fn_business_date(), p_method, p_type, 'COMPLETED', p_reference);
    SET p_payment_id = LAST_INSERT_ID();
    COMMIT;

    SELECT p_payment_id AS payment_id, p_amount AS amount_paid,
           fn_booking_total_charges(p_booking_id) - fn_booking_amount_received(p_booking_id) AS balance_remaining;
END$$
```

![Figure 43](../submission/07_Screenshots/s57_uc6_payment_and_overpayment.jpg)

*Figure 43: UC-6 output: an advance of Rs 10,000 is accepted and leaves a balance of Rs 22,000; a payment of Rs 50,000 is refused with error 1644, "Payment of Rs 50000.00 exceeds the balance due of Rs 22000.00".*

## 8.7 UC-7: Return Machines (Partial and Late Returns)

**Problem statement.** The machines of a booking can come back on different days. Each machine can be returned only once. A late return is charged late days × agreed daily rate × 1.5, and when the last machine comes back the booking must become COMPLETED without anyone having to remember it.

**Concepts used.** A procedure with a transaction, IF statements and a call to fn_late_charge; a BEFORE INSERT trigger that checks every late charge against the same function (single source of truth); an AFTER INSERT trigger that completes the booking.

```sql
CREATE FUNCTION fn_late_charge(p_booking_item_id INT, p_return_date DATE)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_rate DECIMAL(10,2);
    DECLARE v_due  DATE;
    DECLARE v_mult DECIMAL(4,2);

    SELECT bi.agreed_daily_rate, b.expected_return_date INTO v_rate, v_due
    FROM booking_items bi JOIN bookings b ON b.booking_id = bi.booking_id
    WHERE bi.booking_item_id = p_booking_item_id;

    SET v_mult = (SELECT late_fee_multiplier FROM system_settings WHERE settings_id = 1);

    RETURN ROUND(GREATEST(0, DATEDIFF(p_return_date, v_due)) * v_rate * COALESCE(v_mult, 1.50), 2);
END$$
```

```sql
CREATE PROCEDURE sp_return_equipment(
    IN  p_booking_item_id INT,
    IN  p_return_date     DATE,          -- NULL = today
    IN  p_condition       VARCHAR(20),   -- GOOD | MINOR_DAMAGE | MAJOR_DAMAGE
    IN  p_damage_charge   DECIMAL(12,2),
    IN  p_damage_desc     VARCHAR(255),
    IN  p_staff_id        INT,
    OUT p_return_id       INT)
BEGIN
    DECLARE v_booking_id INT;
    DECLARE v_status     VARCHAR(20);
    DECLARE v_start      DATE;
    DECLARE v_due        DATE;
    DECLARE v_eq_id      INT;
    DECLARE v_date       DATE;
    DECLARE v_late       DECIMAL(12,2);
    DECLARE v_repair_note VARCHAR(200) DEFAULT 'No repair needed';
    DECLARE v_maint_id   INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; SET p_return_id = NULL; RESIGNAL; END;

    SET p_return_id = NULL;
    SET v_date = COALESCE(p_return_date, fn_business_date());
    SET p_damage_charge = COALESCE(p_damage_charge, 0);

    IF p_condition NOT IN ('GOOD','MINOR_DAMAGE','MAJOR_DAMAGE') OR p_condition IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Condition must be GOOD, MINOR_DAMAGE or MAJOR_DAMAGE';
    END IF;
    IF p_condition = 'GOOD' AND p_damage_charge <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A unit returned in GOOD condition cannot carry a damage charge';
    END IF;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;

    -- lock the booking so two clerks cannot process the same booking at once
    SELECT b.booking_id, b.booking_status, b.start_date, b.expected_return_date, bi.equipment_id
      INTO v_booking_id, v_status, v_start, v_due, v_eq_id
    FROM booking_items bi JOIN bookings b ON b.booking_id = bi.booking_id
    WHERE bi.booking_item_id = p_booking_item_id
    FOR UPDATE;

    IF v_booking_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking item does not exist';
    END IF;
    IF EXISTS (SELECT 1 FROM equipment_returns WHERE booking_item_id = p_booking_item_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This machine has already been returned (duplicate return refused)';
    END IF;
    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only machines of an ACTIVE booking can be returned';
    END IF;

    SET v_late = fn_late_charge(p_booking_item_id, v_date);

    INSERT INTO equipment_returns (booking_item_id, return_date, received_by_staff_id, return_condition,
                                   late_charge, damage_charge, damage_description)
    VALUES (p_booking_item_id, v_date, p_staff_id, p_condition, v_late, p_damage_charge, p_damage_desc);
    SET p_return_id = LAST_INSERT_ID();

    IF p_condition = 'MAJOR_DAMAGE' THEN
        IF fn_unit_conflict(v_eq_id, DATE_ADD(v_date, INTERVAL 1 DAY), DATE_ADD(v_date, INTERVAL 7 DAY), NULL, NULL) IS NULL THEN
            INSERT INTO maintenance_records (equipment_id, technician_staff_id, related_return_id, maintenance_type,
                                             maintenance_status, scheduled_start, scheduled_end, description)
            VALUES (v_eq_id, NULL, p_return_id, 'CORRECTIVE', 'SCHEDULED',
                    DATE_ADD(v_date, INTERVAL 1 DAY), DATE_ADD(v_date, INTERVAL 7 DAY),
                    CONCAT('Repair after damaged return: ', COALESCE(p_damage_desc, 'see return record')));
            SET v_maint_id = LAST_INSERT_ID();
            SET v_repair_note = CONCAT('Corrective maintenance #', v_maint_id, ' scheduled for the next 7 days');
        ELSE
            SET v_repair_note = 'Unit has an upcoming commitment - schedule the repair manually';
        END IF;
    END IF;

    COMMIT;

    SELECT p_return_id                                   AS return_id,
           v_date                                        AS return_date,
           GREATEST(0, DATEDIFF(v_date, v_due))          AS late_days,
           v_late                                        AS late_charge,
           p_damage_charge                               AS damage_charge,
           (SELECT booking_status FROM bookings WHERE booking_id = v_booking_id) AS booking_status_now,
           (SELECT COUNT(*) FROM booking_items bi
              LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
             WHERE bi.booking_id = v_booking_id AND r.return_id IS NULL) AS machines_still_out,
           v_repair_note                                 AS repair_note;
END$$
```

```sql
CREATE TRIGGER trg_equipment_returns_ai
AFTER INSERT ON equipment_returns
FOR EACH ROW
BEGIN
    DECLARE v_booking INT;
    DECLARE v_open    INT;

    SELECT booking_id INTO v_booking FROM booking_items WHERE booking_item_id = NEW.booking_item_id;

    SELECT COUNT(*) INTO v_open
    FROM booking_items bi
    LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
    WHERE bi.booking_id = v_booking AND r.return_id IS NULL;

    IF v_open = 0 THEN
        UPDATE bookings SET booking_status = 'COMPLETED' WHERE booking_id = v_booking;
    END IF;
END$$
```

![Figure 44](../submission/07_Screenshots/s58_uc7_partial_return.jpg)

*Figure 44: UC-7 output (1): on 25 November the compactor is returned on time (no late fee); the booking stays ACTIVE with 1 machine still out, and a second return of the same machine is refused with error 1644.*

![Figure 45](../submission/07_Screenshots/s59_uc7_late_return.jpg)

*Figure 45: UC-7 output (2): the JCB, due on 27 November, comes back on 29 November: 2 late days × 5,500 × 1.5 = Rs 16,500, and the trigger has set the booking to COMPLETED.*

## 8.8 UC-8: Settle the Security Deposit

**Problem statement.** After all machines are back, the deposit must be settled: the part needed to clear unpaid charges is retained and the rest is refunded, so that the customer owes nothing and the company keeps nothing extra.

**Concepts used.** A procedure with a transaction and a row lock; arithmetic with LEAST and GREATEST; a CASE expression that chooses the new status (REFUNDED, PARTIALLY_REFUNDED or FORFEITED); CHECK constraints that keep the amounts consistent.

```sql
CREATE PROCEDURE sp_settle_deposit(IN p_booking_id INT)
BEGIN
    DECLARE v_bstatus   VARCHAR(20);
    DECLARE v_dstatus   VARCHAR(20);
    DECLARE v_collected DECIMAL(12,2);
    DECLARE v_balance   DECIMAL(12,2);
    DECLARE v_retain    DECIMAL(12,2);
    DECLARE v_refund    DECIMAL(12,2);
    DECLARE v_new_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    START TRANSACTION;
    SELECT b.booking_status, sd.deposit_status, sd.collected_amount
      INTO v_bstatus, v_dstatus, v_collected
    FROM bookings b LEFT JOIN security_deposits sd ON sd.booking_id = b.booking_id
    WHERE b.booking_id = p_booking_id
    FOR UPDATE;

    IF v_bstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    ELSEIF v_bstatus <> 'COMPLETED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deposit can be settled only after all machines are returned (booking COMPLETED)';
    ELSEIF v_dstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This booking has no security deposit';
    ELSEIF v_dstatus <> 'HELD' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deposit is not in HELD status (already settled or never collected)';
    END IF;

    SET v_balance = fn_booking_total_charges(p_booking_id) - fn_booking_amount_received(p_booking_id);
    SET v_retain  = LEAST(v_collected, GREATEST(v_balance, 0));
    SET v_refund  = v_collected - v_retain;
    SET v_new_status = CASE WHEN v_retain = 0 THEN 'REFUNDED'
                            WHEN v_refund = 0 THEN 'FORFEITED'
                            ELSE 'PARTIALLY_REFUNDED' END;

    UPDATE security_deposits
       SET retained_amount  = v_retain,
           refunded_amount  = v_refund,
           settled_date     = fn_business_date(),
           retention_reason = IF(v_retain > 0, CONCAT('Adjusted against unpaid charges of Rs ', v_balance), NULL),
           deposit_status   = v_new_status
     WHERE booking_id = p_booking_id;
    COMMIT;

    SELECT p_booking_id AS booking_id, v_collected AS deposit_collected, v_balance AS unpaid_before,
           v_retain AS retained, v_refund AS refunded, v_new_status AS deposit_status,
           v_balance - v_retain AS still_owed_by_customer;
END$$
```

![Figure 46](../submission/07_Screenshots/s60_uc8_settle_deposit.jpg)

*Figure 46: UC-8 output: the customer pays the rent balance of Rs 22,000; total charges are Rs 48,500 (32,000 rent + 16,500 late fee), Rs 16,500 of the deposit is retained for the late fee and Rs 18,500 refunded, the balance due is 0.00 and the deposit is PARTIALLY_REFUNDED.*

## 8.9 UC-9: Automatic Audit Trail

**Problem statement.** The company needs to know when a booking was created, started, completed or cancelled, and by which database user, without relying on every program to write a log.

**Concepts used.** AFTER INSERT and AFTER UPDATE triggers on bookings; the OLD and NEW row values; the CURRENT_USER() function.

```sql
CREATE TRIGGER trg_bookings_ai
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    INSERT INTO booking_status_log (booking_id, old_status, new_status, changed_by)
    VALUES (NEW.booking_id, NULL, NEW.booking_status, CURRENT_USER());
END$$
```

```sql
CREATE TRIGGER trg_bookings_au
AFTER UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF NEW.booking_status <> OLD.booking_status THEN
        INSERT INTO booking_status_log (booking_id, old_status, new_status, changed_by)
        VALUES (NEW.booking_id, OLD.booking_status, NEW.booking_status, CURRENT_USER());
    END IF;
END$$
```

![Figure 47](../submission/07_Screenshots/s61_uc9_audit_trail.jpg)

*Figure 47: UC-9 output: the three log rows of booking 27, written only by the triggers: NULL → RESERVED (insert), RESERVED → ACTIVE and ACTIVE → COMPLETED (updates), each with the time and root@localhost.*

## 8.10 UC-10: Cancel a Booking

**Problem statement.** A customer may cancel a booking only before the machines are handed over. The cancellation, the closing of the deposit and the refund of any advance payment must be saved together.

**Concepts used.** A procedure with input validation, a row lock and four UPDATE statements in one transaction; the EXIT HANDLER rolls back on any error.

```sql
CREATE PROCEDURE sp_cancel_booking(IN p_booking_id INT, IN p_reason VARCHAR(200))
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    IF p_reason IS NULL OR TRIM(p_reason) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A cancellation reason is required';
    END IF;

    START TRANSACTION;
    SELECT booking_status INTO v_status FROM bookings WHERE booking_id = p_booking_id FOR UPDATE;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    ELSEIF v_status <> 'RESERVED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only RESERVED bookings can be cancelled (machines not yet handed over)';
    END IF;

    UPDATE bookings
       SET booking_status = 'CANCELLED', cancelled_date = fn_business_date(), cancellation_reason = p_reason
     WHERE booking_id = p_booking_id;

    UPDATE security_deposits
       SET deposit_status = 'CANCELLED'
     WHERE booking_id = p_booking_id AND deposit_status = 'PENDING';

    UPDATE security_deposits
       SET refunded_amount = collected_amount, settled_date = fn_business_date(), deposit_status = 'REFUNDED'
     WHERE booking_id = p_booking_id AND deposit_status = 'HELD';

    UPDATE payments
       SET payment_status = 'REFUNDED'
     WHERE booking_id = p_booking_id AND payment_status = 'COMPLETED';
    COMMIT;

    SELECT f.booking_id, f.booking_status, f.total_charges, f.amount_received, f.deposit_status
    FROM vw_booking_financial_summary f WHERE f.booking_id = p_booking_id;
END$$
```

![Figure 48](../submission/07_Screenshots/s62_uc10_cancel_booking.jpg)

*Figure 48: UC-10 output: reserved booking 24 is cancelled with no charges and its pending deposit is closed; cancelling the completed booking 27 is refused with error 1644, "Only RESERVED bookings can be cancelled".*

## 8.11 UC-11: Schedule Maintenance Without Clashes

**Problem statement.** A technician plans a service. The job must not overlap a rental or another job of the same machine, must not be in the past, and may only be assigned to a technician.

**Concepts used.** A procedure that locks the machine row, reuses fn_unit_conflict and raises a SIGNAL with a computed message; the trigger trg_maintenance_bi checks the technician's role and the clash for direct inserts.

```sql
CREATE PROCEDURE sp_schedule_maintenance(
    IN  p_equipment_id  INT,
    IN  p_type          VARCHAR(20),
    IN  p_start         DATE,
    IN  p_end           DATE,
    IN  p_technician_id INT,
    IN  p_description   VARCHAR(255),
    OUT p_maintenance_id INT)
BEGIN
    DECLARE v_tag    VARCHAR(20);
    DECLARE v_reason VARCHAR(30);
    DECLARE v_msg    VARCHAR(255);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; SET p_maintenance_id = NULL; RESIGNAL; END;

    SET p_maintenance_id = NULL;
    IF p_start IS NULL OR p_end IS NULL OR p_end < p_start THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid maintenance period';
    END IF;
    IF p_start < fn_business_date() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Maintenance cannot be scheduled in the past';
    END IF;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;
    SELECT asset_tag INTO v_tag FROM equipment_units WHERE equipment_id = p_equipment_id FOR UPDATE;
    IF v_tag IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Equipment does not exist';
    END IF;

    SET v_reason = fn_unit_conflict(p_equipment_id, p_start, p_end, NULL, NULL);
    IF v_reason IS NOT NULL THEN
        SET v_msg = CONCAT('Cannot schedule maintenance for ', v_tag, ': ', v_reason);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    INSERT INTO maintenance_records (equipment_id, technician_staff_id, maintenance_type, maintenance_status,
                                     scheduled_start, scheduled_end, description)
    VALUES (p_equipment_id, p_technician_id, p_type, 'SCHEDULED', p_start, p_end, p_description);
    SET p_maintenance_id = LAST_INSERT_ID();
    COMMIT;

    SELECT * FROM maintenance_records WHERE maintenance_id = p_maintenance_id;
END$$
```

![Figure 49](../submission/07_Screenshots/s63_uc11_schedule_maintenance.jpg)

*Figure 49: UC-11 output: a preventive service for the returned JCB on 30 November is scheduled (maintenance 16); a service for CER-EXC-006 on 5 to 6 December is refused with error 1644 because the machine is booked from 1 to 15 December (BOOKING_CONFLICT).*

## 8.12 UC-12: Overdue Report with a Cursor

**Problem statement.** Every morning the manager wants a list of the machines that are overdue, with the customer's phone, the days overdue, the late fee accrued so far and a follow-up priority.

**Concepts used.** A cursor over the overdue booking items; FETCH in a LOOP with LEAVE; a CONTINUE HANDLER FOR NOT FOUND; IF / ELSEIF for the priority; a temporary table that collects the rows.

```sql
CREATE PROCEDURE sp_overdue_report()
BEGIN
    DECLARE v_done      INT DEFAULT 0;
    DECLARE v_booking   INT;
    DECLARE v_customer  VARCHAR(150);
    DECLARE v_phone     VARCHAR(13);
    DECLARE v_tag       VARCHAR(20);
    DECLARE v_due       DATE;
    DECLARE v_rate      DECIMAL(10,2);
    DECLARE v_days      INT;
    DECLARE v_fee       DECIMAL(12,2);
    DECLARE v_priority  VARCHAR(10);
    DECLARE v_total_fee DECIMAL(12,2) DEFAULT 0;
    DECLARE v_mult      DECIMAL(4,2);
    DECLARE v_today     DATE DEFAULT fn_business_date();

    DECLARE cur_overdue CURSOR FOR
        SELECT b.booking_id, COALESCE(cu.organisation_name, cu.full_name), cu.phone,
               u.asset_tag, b.expected_return_date, bi.agreed_daily_rate
        FROM bookings b
        JOIN customers cu ON cu.customer_id = b.customer_id
        JOIN booking_items bi ON bi.booking_id = b.booking_id
        JOIN equipment_units u ON u.equipment_id = bi.equipment_id
        LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
        WHERE b.booking_status = 'ACTIVE' AND r.return_id IS NULL
          AND b.expected_return_date < v_today
        ORDER BY b.expected_return_date;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    SELECT late_fee_multiplier INTO v_mult FROM system_settings WHERE settings_id = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_overdue_report;
    CREATE TEMPORARY TABLE tmp_overdue_report (
        booking_id INT, customer_name VARCHAR(150), phone VARCHAR(13), asset_tag VARCHAR(20),
        due_date DATE, days_overdue INT, accrued_late_fee DECIMAL(12,2), priority VARCHAR(10));

    OPEN cur_overdue;
    read_loop: LOOP
        FETCH cur_overdue INTO v_booking, v_customer, v_phone, v_tag, v_due, v_rate;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_days = DATEDIFF(v_today, v_due);
        SET v_fee  = v_days * v_rate * v_mult;
        SET v_total_fee = v_total_fee + v_fee;

        IF v_days > 7 THEN
            SET v_priority = 'HIGH';
        ELSEIF v_days > 2 THEN
            SET v_priority = 'MEDIUM';
        ELSE
            SET v_priority = 'LOW';
        END IF;

        INSERT INTO tmp_overdue_report
        VALUES (v_booking, v_customer, v_phone, v_tag, v_due, v_days, v_fee, v_priority);
    END LOOP;
    CLOSE cur_overdue;

    SELECT * FROM tmp_overdue_report ORDER BY days_overdue DESC;
    SELECT COUNT(*) AS overdue_machines, v_total_fee AS total_accrued_late_fees, v_today AS as_of_date
    FROM tmp_overdue_report;
    DROP TEMPORARY TABLE IF EXISTS tmp_overdue_report;
END$$
```

![Figure 50](../submission/07_Screenshots/s64_uc12_overdue_report_cursor.jpg)
![Figure 50](../submission/07_Screenshots/s65_uc12_overdue_report_summary.jpg)

*Figure 50: UC-12 output on 29 November: CER-EXC-003 is 13 days overdue (HIGH, Rs 2,53,500) and CER-RLR-002 6 days (MEDIUM, Rs 72,000); the second result set gives 2 overdue machines and Rs 3,25,500 of accrued late fees.*

## 8.13 UC-13: Two Agents Book the Same Machine

**Problem statement.** Two rental agents try to book the same JCB (machine 7) for overlapping periods at the same moment. Exactly one of them may succeed, and the other must get a clear message instead of a double booking.

**Concepts used.** Two concurrent transactions; the row lock on the machine taken by SELECT ... FOR UPDATE in trg_booking_items_bi and sp_create_booking; READ COMMITTED, so that the waiting session re-reads the latest committed data; locking reads (FOR SHARE) in fn_unit_conflict. A plain SELECT check followed by an INSERT would not be safe, because two sessions could both see the machine as free.

Session A (agent Neha, MySQL command-line client) books machine 7 for 26 to 28 November and keeps its transaction open for 20 seconds; Session B (agent Gurpreet, MySQL Workbench) calls sp_create_booking for 27 to 30 November one second later.

```sql
-- Session A (mysql command-line client)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date, expected_return_date, booking_status, site_address)
VALUES (4, 2, '2026-11-20', '2026-11-26', '2026-11-28', 'RESERVED', 'Session A: Panchkula site');
INSERT INTO booking_items (booking_id, equipment_id, agreed_daily_rate) VALUES (LAST_INSERT_ID(), 7, 5500);
SELECT CONNECTION_ID() AS session_a, LAST_INSERT_ID() AS booking_item_id, CURTIME(3) AS lock_taken_at;
SELECT SLEEP(20) AS holding_lock_20_s;
COMMIT;
SELECT CURTIME(3) AS committed_at;

-- output of Session A
session_a = 192    booking_item_id = 48    lock_taken_at = 11:38:46.062
committed_at = 11:39:06.068

-- Session B (MySQL Workbench)
CALL sp_create_booking(10, 3, '2026-11-27', '2026-11-30', '7', 'Session B: Zirakpur site', @b);
```

![Figure 51](../submission/07_Screenshots/s66_uc13_session_b_waiting.jpg)

*Figure 51: UC-13 output (1): Session B's CALL, started at 11:38:47, stays at "Running..." because Session A holds the lock on machine 7.*

![Figure 52](../submission/07_Screenshots/s67_uc13_session_b_refused.jpg)

*Figure 52: UC-13 output (2): after Session A commits, Session B (connection 190) continues, sees A's committed booking and is refused with error 1644 (BOOKING_CONFLICT) after waiting 18.402 s; no double booking exists.*

The same mechanism was also tested in two further scenarios with two parallel command-line sessions during development (tests/concurrency_tests.md):

| Scenario | What happens | Result in the recorded run |
|---|---|---|
| C1 Same machine, overlapping dates (this use case) | A holds the lock on machine 7; B calls sp_create_booking | B waited until A committed, then BOOKING_CONFLICT |
| C2 Old snapshot, direct INSERT | B reads under REPEATABLE READ, A commits a booking, B's plain SELECT still shows the old count, then B inserts a booking item | The plain read was stale, but the trigger's locking read saw A's row and rejected B's INSERT |
| C3 Different machine | B books another machine while A holds machine 7 | Not blocked: finished in about 4 to 8 ms |

*Table 28: Concurrency scenarios and their results.*

Deadlocks are prevented by always locking rows in the same order: a booking of several machines locks them in ascending equipment_id order, so two sessions can never wait for each other in a circle.

## 8.14 UC-14: Commit or Undo a Group of Changes

**Problem statement.** A wrong change entered by mistake must be undone completely, a correct change must become permanent, and part of a transaction must be undoable without losing the rest.

**Concepts used.** START TRANSACTION, COMMIT, ROLLBACK and SAVEPOINT; the ACID properties; CHECK constraints and triggers that keep the database consistent.

![Figure 53](../submission/07_Screenshots/s39_transaction_rollback.jpg)

*Figure 53: UC-14 output (1): a wrong UPDATE doubles every daily rate; inside the transaction CAT 320 costs 30,000 and the JCB 11,000, and after ROLLBACK the original prices 15,000 and 5,500 are back.*

![Figure 54](../submission/07_Screenshots/s68_uc14_savepoint.jpg)

*Figure 54: UC-14 output (2): after collecting the deposit of booking 23 a SAVEPOINT is set and a payment of Rs 5,000 is inserted (deposit_1 HELD, paid_1 5,000); ROLLBACK TO SAVEPOINT undoes only the payment (deposit_2 HELD, paid_2 0.00); the final ROLLBACK undoes the rest (deposit_3 PENDING).*

| Property | How the project satisfies it |
|---|---|
| Atomicity | Every writing procedure (sp_create_booking, sp_return_equipment, sp_settle_deposit, sp_cancel_booking, ...) has an EXIT HANDLER that rolls back all its changes on any error (UC-2, UC-3) |
| Consistency | Keys, 34 CHECK constraints and 12 triggers allow only valid states (UC-5, UC-6, Section 9) |
| Isolation | The machine or booking row is locked with SELECT ... FOR UPDATE, so bookings of the same machine run one after another (UC-13) |
| Durability | After COMMIT, InnoDB keeps the change even after a restart (redo log) |

*Table 29: ACID properties in the project.*

## 8.15 Business Rules Enforced by Triggers

The 12 triggers of 08_triggers.sql enforce the rules that involve more than one row or table, so they also hold for statements that do not use the procedures. Each was tested with valid and invalid statements in tests/business_rule_tests.sql (68 tests) and tests/financial_tests.sql (44 tests), all passed.

| Trigger | Table and timing | Rule enforced |
|---|---|---|
| trg_bookings_bi | bookings, BEFORE INSERT | a new booking is RESERVED, has a valid period that is not in the past and not longer than 180 days, and belongs to an active customer |
| trg_bookings_bu | bookings, BEFORE UPDATE | lifecycle state machine; customer and dates frozen; hand-over needs machines, a HELD deposit and a date inside the period; completion needs every machine back; cancellation needs a reason |
| trg_bookings_ai, trg_bookings_au | bookings, AFTER INSERT / UPDATE | audit trail in booking_status_log |
| trg_booking_items_bi | booking_items, BEFORE INSERT | double-booking guard: machine row locked, no overlapping booking, no maintenance, not retired |
| trg_equipment_returns_bi | equipment_returns, BEFORE INSERT | only machines of an ACTIVE booking; return date between start and today; late charge equals fn_late_charge; received by active staff |
| trg_equipment_returns_ai | equipment_returns, AFTER INSERT | the booking becomes COMPLETED when the last machine is back |
| trg_maintenance_bi | maintenance_records, BEFORE INSERT | only a TECHNICIAN may be assigned; no clash with a rental or another job |
| trg_maintenance_bu | maintenance_records, BEFORE UPDATE | valid status changes (SCHEDULED → IN_PROGRESS / CANCELLED, IN_PROGRESS → COMPLETED); a job cannot move to another machine |
| trg_payments_bi | payments, BEFORE INSERT | booking exists and is not cancelled; date between booking date and today; no overpayment |
| trg_payments_bu | payments, BEFORE UPDATE | amount and booking frozen; valid status changes; confirming a payment cannot overpay |
| trg_security_deposits_bu | security_deposits, BEFORE UPDATE | a settled or cancelled deposit is final; the required amount cannot change after collection; never retain more than is owed |

*Table 30: The 12 triggers and the business rules they enforce.*

# 9. Data Integrity and Validation Testing

The constraints were tested with valid and invalid inputs using the script 14_integrity_validation_tests.sql. It is run after 00_master_setup.sql in MySQL Workbench. Invalid inputs must be rejected, and the error code and message prove which rule stopped them; valid inputs (DEFAULT values, UPDATE, DELETE and cascading actions) must be accepted with the shown result. Every valid change runs inside a transaction that is rolled back, so the sample data is unchanged afterwards (18 customers, 32 machines and 26 bookings before and after). The error codes are: 1062 duplicate PRIMARY KEY or UNIQUE value, 1048 NULL in a NOT NULL column, 1364 NOT NULL column without a DEFAULT left out, 1452 foreign key parent does not exist, 1451 parent still has child rows, 3819 CHECK constraint violated, 1265 value not in the ENUM list, 1292 invalid date and 1644 business rule raised by a trigger or procedure with SIGNAL. Table 31 records the expected and the actual behaviour of all 39 tests, and the figures after it show selected tests in Workbench.

| ID | Test (input) | Expected behaviour | Actual behaviour | Result |
|---|---|---|---|---|
| ::PRIMARY KEY |
| T01 | Duplicate primary key depot_id = 1 (depots.PRIMARY) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '1' for key 'depots.PRIMARY' | Pass |
| T02 | Duplicate primary key category_id = 1 (equipment_categories.PRIMARY) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '1' for key 'equipment_categories.PRIMARY' | Pass |
| ::UNIQUE |
| T03 | Duplicate customer phone (uq_customers_phone) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '+919876501001' for key 'customers.uq_customers_phone' | Pass |
| T04 | Duplicate equipment serial number (uq_units_serial) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry 'CAT0320GKTW10231' for key 'equipment_units.uq_units_serial' | Pass |
| T05 | Duplicate composite key (manufacturer, model_name) (uq_models_make_name) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry 'JCB-3DX Super' for key 'equipment_models.uq_models_make_name' | Pass |
| T06 | A second return record for booking item 32 (uq_returns_item) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '32' for key 'equipment_returns.uq_returns_item' | Pass |
| ::NOT NULL |
| T07 | NULL inserted into NOT NULL column customers.full_name | Rejected, ERROR 1048 | ERROR 1048: Column 'full_name' cannot be null | Pass |
| T08 | NULL inserted into NOT NULL column equipment_units.serial_number | Rejected, ERROR 1048 | ERROR 1048: Column 'serial_number' cannot be null | Pass |
| T09 | NOT NULL column depots.phone (no DEFAULT) left out of the INSERT | Rejected, ERROR 1364 | ERROR 1364: Field 'phone' doesn't have a default value | Pass |
| ::FOREIGN KEY (referential integrity) |
| T10 | Unit with a model that does not exist (fk_units_model) | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_units`, CONSTRAIN… | Pass |
| T11 | Booking for customer 9999 that does not exist (fk_bookings_customer) | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`bookings`, CONSTRAINT `… | Pass |
| T12 | Model in category 99 that does not exist (fk_models_category) | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_models`, CONSTRAI… | Pass |
| T13 | UPDATE a unit to a depot that does not exist (fk_units_depot) | Rejected, ERROR 1452 | ERROR 1452: Cannot add or update a child row: a foreign key constraint fails (`construction_rental_db`.`equipment_units`, CONSTRAIN… | Pass |
| T14 | Delete a retired unit that still has rental history (ON DELETE RESTRICT) | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`booking_items`, CONSTRA… | Pass |
| T15 | Delete a category that still has models (ON DELETE RESTRICT) | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`equipment_models`, CONS… | Pass |
| ::CHECK constraints, ENUM and DATE domains |
| T16 | Phone must match +91 followed by 10 digits (chk_customers_phone) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_phone' is violated. | Pass |
| T17 | Pincode cannot start with 0 (chk_customers_pincode) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_pincode' is violated. | Pass |
| T18 | Daily rate must be > 0 (chk_models_rate) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_models_rate' is violated. | Pass |
| T19 | Maintenance cannot end before it starts (chk_maint_sched_period) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_maint_sched_period' is violated. | Pass |
| T20 | Refund larger than the deposit collected (chk_deposits_balance) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_deposits_balance' is violated. | Pass |
| T21 | A RETIRED unit must have a retired_date (chk_units_retired) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_units_retired' is violated. | Pass |
| T22 | 'NGO' is not one of the ENUM values of customer_type | Rejected, ERROR 1265 | ERROR 1265: Data truncated for column 'customer_type' at row 1 | Pass |
| T23 | 30 February does not exist (DATE domain) | Rejected, ERROR 1292 | ERROR 1292: Incorrect date value: '2026-02-30' for column 'registration_date' at row 1 | Pass |
| ::DEFAULT values (valid inserts, rolled back) |
| T24 | Customers: registration_date and is_active are left out | Accepted: registration_date = today's date (DEFAULT (CURRENT_DATE)), is_active = 1 (DEFAULT TRUE) | 1 row affected → customer_id=20, full_name=Default Check, registration_date=2026-12-09, is_active=1 | Pass |
| T25 | Equipment_units: condition_rating, lifecycle_status, retired_date are left out | Accepted: condition_rating = 'GOOD', lifecycle_status = 'ACTIVE', retired_date = NULL | 1 row affected → asset_tag=CER-CMP-004, condition_rating=GOOD, lifecycle_status=ACTIVE, retired_date=NULL | Pass |
| T26 | Security_deposits: only booking and required amount given (booking 3 has no deposit) | Accepted: collected/refunded/retained = 0.00, deposit_status = 'PENDING' | 1 row affected → booking_id=3, required_amount=10000.00, collected_amount=0.00, refunded_amount=0.00, retained_amount=0.00, deposit_status=PENDING | Pass |
| T27 | Maintenance_records: status and cost left out | Accepted: maintenance_status = 'SCHEDULED', maintenance_cost = 0.00 | 1 row affected → maintenance_id=16, maintenance_status=SCHEDULED, maintenance_cost=0.00 | Pass |
| ::UPDATE and DELETE operations (valid and invalid), rolled back |
| T28 | Valid UPDATE | Accepted: 1 row affected, new e-mail visible | 1 row affected → customer_id=17, full_name=Arjun Verma, email=arjun.verma@outlook.com | Pass |
| T29 | E-mail without '@' and '.' (chk_customers_email) | Rejected, ERROR 3819 | ERROR 3819: Check constraint 'chk_customers_email' is violated. | Pass |
| T30 | UPDATE to a phone that belongs to another customer (UNIQUE) | Rejected, ERROR 1062 | ERROR 1062: Duplicate entry '+919876501001' for key 'customers.uq_customers_phone' | Pass |
| T31 | ON UPDATE CASCADE: change the key of the Gurugram depot from 3 to 30 | Accepted: the 10 Gurugram units automatically point to depot 30 | 1 row affected → depot_id=1, units=13; depot_id=2, units=9; depot_id=30, units=10 | Pass |
| T32 | Valid DELETE of a customer with no bookings | Accepted: 1 row deleted | 1 row affected → bajwa_rows=0 | Pass |
| T33 | DELETE a customer who has bookings (ON DELETE RESTRICT) | Rejected, ERROR 1451 | ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails (`construction_rental_db`.`bookings`, CONSTRAINT &… | Pass |
| T34 | ON DELETE SET NULL: a technician who manages someone and is assigned to a job is deleted | Accepted: the job's technician and the employee's manager become NULL; nothing else is deleted | 1 row affected → 1 row affected → 1 row affected → 1 row affected → helper_manager_now=NULL, job_13_technician_now=NULL | Pass |
| ::Business rules enforced by triggers and procedures (multi-table rules) |
| T35 | Double booking - CER-EXC-006 is already booked 1-15 Dec (booking 22) | Rejected, ERROR 1644 | ERROR 1644: Equipment CER-EXC-006 is not available for the requested period (BOOKING_CONFLICT) | Pass |
| T36 | Booking a machine that is in the workshop (MAINTENANCE_CONFLICT) | Rejected, ERROR 1644 | ERROR 1644: Equipment CER-CRN-003 is not available for the requested period (MAINTENANCE_CONFLICT) | Pass |
| T37 | Overpayment - booking 21 is already fully paid | Rejected, ERROR 1644 | ERROR 1644: Overpayment: amount exceeds the balance due on this booking | Pass |
| T38 | Invalid status change COMPLETED -> RESERVED | Rejected, ERROR 1644 | ERROR 1644: Invalid booking status transition | Pass |
| T39 | The same machine cannot be returned twice | Rejected, ERROR 1644 | ERROR 1644: This machine has already been returned (duplicate return refused) | Pass |

*Table 31: Data integrity and validation tests with the expected and the actual behaviour (sql/14_integrity_validation_tests.sql).*

![Figure 55](../submission/07_Screenshots/s40_t01_duplicate_pk.jpg)
![Figure 55](../submission/07_Screenshots/s41_t03_duplicate_unique.jpg)

*Figure 55: T01 and T03: a duplicate PRIMARY KEY (depot_id = 1) and a duplicate value in a UNIQUE column (customer phone) are both rejected with error 1062.*

![Figure 56](../submission/07_Screenshots/s42_t07_not_null.jpg)
![Figure 56](../submission/07_Screenshots/s43_t10_invalid_fk.jpg)

*Figure 56: T07 and T10: NULL in the NOT NULL column full_name (error 1048) and a machine whose model 999 does not exist (error 1452, foreign key).*

![Figure 57](../submission/07_Screenshots/s44_t33_delete_restrict.jpg)
![Figure 57](../submission/07_Screenshots/s45_t16_check.jpg)

*Figure 57: T33 and T16: deleting a customer who has bookings is blocked by ON DELETE RESTRICT (error 1451); an invalid phone number violates the CHECK constraint chk_customers_phone (error 3819).*

![Figure 58](../submission/07_Screenshots/s46_t22_enum.jpg)

*Figure 58: T22: 'NGO' is not one of the ENUM values of customer_type (error 1265).*

![Figure 59](../submission/07_Screenshots/s47_t24_defaults.jpg)

*Figure 59: T24 and T25: the columns left out of the INSERT received their DEFAULT values (registration_date = today, is_active = 1, condition_rating = GOOD, lifecycle_status = ACTIVE, retired_date = NULL); then ROLLBACK.*

![Figure 60](../submission/07_Screenshots/s48_t31_on_update_cascade.jpg)
![Figure 60](../submission/07_Screenshots/s49_t34_on_delete_set_null.jpg)

*Figure 60: T31 and T34: ON UPDATE CASCADE moves the 10 machines of depot 3 to depot 30 when the depot key changes; ON DELETE SET NULL clears the manager and technician references when a technician is deleted (both rolled back).*

Besides these 39 tests, three automated test files were run in MySQL. Each test statement runs inside a small helper procedure that records PASS or FAIL instead of stopping at the first expected error.

| Test suite | What it covers | Result |
|---|---|---|
| tests/integrity_tests.sql | PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, NOT NULL, ENUM and DATE domains | 31 / 31 passed |
| tests/business_rule_tests.sql | double booking, cancellation, hand-over, partial and duplicate returns, maintenance clashes, audit log | 68 / 68 passed |
| tests/financial_tests.sql | charges, price snapshot, overpayment, late fees, damage, deposit refund / retain / forfeit, reconciliation | 44 / 44 passed |
| tests/verify_database.sql | schema objects, row counts, orphan rows, overlaps, lifecycle and financial invariants | 41 / 41 checks passed |

*Table 32: Automated test suites and their results.*

# 10. Functional Dependencies and Normalization

## 10.1 Functional Dependencies and Their Types

A functional dependency X → Y means that any two rows with the same value of X always have the same value of Y; X is called the determinant. The types relevant to this project are:

- **Trivial:** Y is a subset of X, e.g. (booking_id, equipment_id) → booking_id. **Non-trivial:** Y is not a subset of X, e.g. booking_id → customer_id.
- **Full:** Y depends on the whole composite determinant, e.g. (booking_id, equipment_id) → agreed_daily_rate (neither the booking nor the machine alone fixes the agreed price). **Partial:** Y depends on part of a composite key, e.g. booking_id → start_date in a relation keyed by (booking_id, equipment_id).
- **Transitive:** X → Y and Y → Z with Y not a key, e.g. equipment_id → model_id → daily_rate.

Armstrong's axioms are used to derive further dependencies: reflexivity (if Y ⊆ X then X → Y), augmentation (if X → Y then XZ → YZ) and transitivity (if X → Y and Y → Z then X → Z), with the derived rules union (X → Y and X → Z give X → YZ), decomposition (X → YZ gives X → Y) and pseudo-transitivity (X → Y and WY → Z give WX → Z). For example, equipment_id → model_id and model_id → daily_rate give equipment_id → daily_rate by transitivity: a machine determines its current list price.

## 10.2 Functional Dependencies Identified

| Table | Functional dependencies | Candidate keys |
|---|---|---|
| system_settings | settings_id → all | settings_id |
| depots | depot_id → all; depot_name → depot_id | depot_id; depot_name |
| staff | staff_id → all; phone → staff_id; email → staff_id | staff_id; phone; email |
| customers | customer_id → all; phone → customer_id; email → customer_id (when given) | customer_id; phone |
| equipment_categories | category_id → category_name, description; category_name → category_id | category_id; category_name |
| equipment_models | model_id → all; (manufacturer, model_name) → model_id | model_id; (manufacturer, model_name) |
| equipment_units | equipment_id → all; asset_tag → equipment_id; serial_number → equipment_id | equipment_id; asset_tag; serial_number |
| bookings | booking_id → customer_id, created_by_staff_id, booking_date, start_date, expected_return_date, booking_status, site_address, cancelled_date, cancellation_reason | booking_id |
| booking_items | booking_item_id → all; (booking_id, equipment_id) → booking_item_id, agreed_daily_rate | booking_item_id; (booking_id, equipment_id) |
| security_deposits | deposit_id → all; booking_id → deposit_id | deposit_id; booking_id |
| payments | payment_id → all; reference_no → payment_id (when given) | payment_id |
| equipment_returns | return_id → all; booking_item_id → return_id | return_id; booking_item_id |
| maintenance_records | maintenance_id → all; related_return_id → maintenance_id (when given) | maintenance_id |
| booking_status_log | log_id → all | log_id |

*Table 33: Functional dependencies and candidate keys of every table.*

Every determinant in this table is a candidate key (a PRIMARY KEY, or a UNIQUE NOT NULL column), or a UNIQUE column that may be NULL. The dependencies were also checked on the stored data (query N1 of 15_normalization_demo.sql): booking_id → customer_id, equipment_id → model_id, (manufacturer, model_name) → daily_rate and (booking_id, equipment_id) → agreed_daily_rate all hold. model_id → agreed_daily_rate does **not** hold, because the same model was rented at two different prices; this is why the agreed price is stored per booking item and not taken from the model.

![Figure 61](../submission/07_Screenshots/s50_fd_check.jpg)

*Figure 61: Testing a dependency on the data: model_id → agreed_daily_rate does not hold, because CAT 320 was rented at Rs 14,000 and Rs 15,000 and the BD80 dozer at Rs 15,000 and Rs 16,000.*

## 10.3 Normalization Issues in the Unnormalized Relation

Before the database, all the information of a rental was written on one paper slip, which corresponds to the unnormalised relation RENTAL_SLIP. Braces mark repeating groups:

```sql
RENTAL_SLIP (slip_no, booking_date, start_date, end_date, site_address,
             customer_name, customer_phone, customer_city, agent_name, agent_role,
             {asset_tag, serial_no, depot, manufacturer, model_name, category, category_desc,
              list_rate, deposit_per_unit, agreed_rate, return_date, return_condition, late_charge},
             {payment_date, amount, method, reference})
```

| slip_no | booking_date | customer | phone | agent | machines (repeating group) |
|---|---|---|---|---|---|
| 17 | 2026-11-08 | Gill Infrastructure, Mohali | +919876501001 | Neha Sharma | {CER-EXC-001 Caterpillar CAT 320, Excavators, list 15,000, agreed 14,000; CER-BHL-001 JCB 3DX Super, Backhoe Loaders, 5,500; CER-DMP-001 Tata Signa tipper, Dump Trucks, 7,500} |
| 18 | 2026-11-01 | Shivalik Constructions, Zirakpur | +919876501005 | Gurpreet Kaur | {CER-EXC-003 Komatsu PC200-8, Excavators, 13,000; CER-FRK-001 Godrej GX 300, Forklifts, 2,500, returned 16-11 GOOD} |

*Table 34: Two rows of the unnormalised RENTAL_SLIP built from the sample data (bookings 17 and 18).*

- **Non-atomic values:** machines and payments are repeating groups with several values in one row, so "how many times was CER-EXC-001 rented?" cannot be answered with SQL.
- **Redundancy:** customer, agent, model and category details are copied onto every slip; in the flat relation the list price of the CAT 320 is stored 7 times and the description of Excavators 10 times (query N2b).
- **Insertion anomaly:** a new machine or a new category (such as Tower Cranes, which has no models yet) cannot be stored until someone rents it.
- **Update anomaly:** when the CAT 320 list price changes, every row that mentions it must be changed, and missing one leaves two "current" prices.
- **Deletion anomaly:** deleting slip 18 also deletes the only record that CER-FRK-001 is a Godrej GX 300 kept at the Mohali yard.

## 10.4 Attribute Closure

After removing the repeating groups (Section 10.5), the relation RENTAL has one row per (slip, machine). Its attributes are abbreviated as follows: S slip_no; BD, SD, ED, SA booking_date, start_date, end_date, site_address; CP, CN, CC customer phone, name and city; AG, AN, AR agent id, name and role; T asset_tag; SN serial_no; DP depot; MF, MN manufacturer and model_name; CT, CD category and its description; LR, DU list_rate and deposit_per_unit; AR2 agreed_rate; RD, RC, LC return_date, return_condition and late_charge. The business rules give the set F:

| FD | Dependency | Reason |
|---|---|---|
| F1 | S → BD, SD, ED, SA, CP, AG | one slip has one date, period, site, customer and agent |
| F2 | CP → CN, CC | a phone number belongs to one customer |
| F3 | AG → AN, AR | one employee record per agent |
| F4 | T → SN, DP, MF, MN | one machine has one serial number, yard and model |
| F5 | SN → T | a serial number identifies one machine |
| F6 | MF, MN → CT, LR, DU | a model has one category, list price and deposit |
| F7 | CT → CD | a category has one description |
| F8 | S, T → AR2, RD, RC, LC | the agreed price and the return belong to this machine in this rental |

*Table 35: Functional dependencies F of the 1NF relation RENTAL.*

The closure X⁺ is the set of all attributes that X determines: start with X and repeatedly add the right side of every dependency whose left side is already included. X is a candidate key when X⁺ contains every attribute and no proper subset of X does.

```sql
{S, T}+  start          = { S, T }
         F1 (S)         + BD, SD, ED, SA, CP, AG
         F2 (CP)        + CN, CC
         F3 (AG)        + AN, AR
         F4 (T)         + SN, DP, MF, MN
         F6 (MF, MN)    + CT, LR, DU
         F7 (CT)        + CD
         F8 (S, T)      + AR2, RD, RC, LC          -> all 24 attributes: {S, T} is a superkey
S+       = { S, BD, SD, ED, SA, CP, AG, CN, CC, AN, AR }        -> not a key (no machine attributes)
T+       = { T, SN, DP, MF, MN, CT, LR, DU, CD }                 -> not a key (no slip attributes)
{S, SN}+ = F5 gives T, then the same steps as {S, T}+           -> all attributes
```

Neither S nor T alone is a key, so **{S, T}** is a candidate key, and so is **{S, SN}** because T and SN determine each other. S appears on no right side, so it is part of every key. The prime attributes are S, T and SN; all others are non-prime.

## 10.5 Conversion to 1NF, 2NF, 3NF and BCNF

**First Normal Form (1NF).** Every value must be atomic and there must be no repeating groups. Each repeating group of RENTAL_SLIP is moved to its own relation: the machine group becomes one row per (slip, machine), the address is split into atomic parts, and the payments get their own relation because a slip has many payments independently of its machines.

```sql
RENTAL  (S, T, BD, SD, ED, SA, CP, CN, CC, AG, AN, AR, SN, DP, MF, MN, CT, CD, LR, DU, AR2, RD, RC, LC)   key {S, T}
PAYMENT (payment_id, S, payment_date, amount, method, reference)                                       key payment_id
```

**Second Normal Form (2NF).** The relation must be in 1NF with no partial dependency of a non-prime attribute on part of a candidate key. In RENTAL, the booking, customer and agent attributes depend on S alone (F1 to F3), and the machine, model and category attributes depend on T alone (F4, F6, F7). Removing these partial dependencies gives:

```sql
R1 BOOKING      (S, BD, SD, ED, SA, CP, CN, CC, AG, AN, AR)         key S
R2 UNIT         (T, SN, DP, MF, MN, CT, CD, LR, DU)                 key T (also SN)
R3 BOOKING_ITEM (S, T, AR2, RD, RC, LC)                             key {S, T}, only the full dependency F8
```

**Third Normal Form (3NF).** The relation must be in 2NF with no transitive dependency of a non-key attribute on the key. The transitive dependencies are removed into new relations:

| Transitive dependency | New relation |
|---|---|
| S → CP → CN, CC | CUSTOMERS (CP, CN, CC) |
| S → AG → AN, AR | STAFF (AG, AN, AR) |
| T → (MF, MN) → CT, LR, DU | MODELS (MF, MN, CT, LR, DU) |
| (MF, MN) → CT → CD | CATEGORIES (CT, CD) |

*Table 36: Transitive dependencies removed in 3NF.*

```sql
BOOKINGS      (S, BD, SD, ED, SA, CP, AG)      CUSTOMERS  (CP, CN, CC)          STAFF (AG, AN, AR)
UNITS         (T, SN, DP, MF, MN)              MODELS     (MF, MN, CT, LR, DU)  CATEGORIES (CT, CD)
BOOKING_ITEMS (S, T, AR2)                      RETURNS    (S, T, RD, RC, LC)    PAYMENTS (payment_id, S, ...)
```

BOOKING_ITEM was already in 3NF; it is still split into BOOKING_ITEMS and RETURNS so that a machine that has not come back yet carries no NULL return columns, and so that a UNIQUE key can stop a machine from being returned twice. The final design replaces the natural keys with surrogate keys (keeping the natural keys as UNIQUE), adds DEPOTS for the yard, and adds SECURITY_DEPOSITS, MAINTENANCE_RECORDS, BOOKING_STATUS_LOG and SYSTEM_SETTINGS from the requirements, giving the 14 tables of Section 5.6.

**Boyce-Codd Normal Form (BCNF).** For every non-trivial dependency X → Y, X must be a superkey. Table 33 shows that every determinant in every table (for example phone and email in customers, (manufacturer, model_name) in equipment_models, or (booking_id, equipment_id) in booking_items) is a candidate key, so all 14 tables are in BCNF.

A relation can be in 3NF without being in BCNF. If each rental agent worked at exactly one depot and a customer were always served by the same agent at a depot, SERVICE(customer, depot, agent) with customer, depot → agent and agent → depot would have the candidate keys {customer, depot} and {customer, agent}. It is in 3NF (depot is prime) but not in BCNF (agent is not a superkey). Its BCNF decomposition into (agent, depot) and (customer, agent) is lossless but loses the dependency customer, depot → agent. Our schema has no such rule, so it is in BCNF and dependency-preserving.

## 10.6 Decomposition, Lossless Join and Dependency Preservation

Decomposition replaces a relation R by smaller relations R1 and R2 whose union of attributes is R. A decomposition must be lossless and should preserve dependencies.

**Lossless join.** Joining R1 and R2 must return exactly the original rows, with no rows lost and no extra (spurious) rows. The test is that the common attributes R1 ∩ R2 must be a key of R1 or of R2.

| Decomposition | Common attribute | Key of | Lossless? |
|---|---|---|---|
| RENTAL → R1 BOOKING + (S, T, rest) | S | R1 (S → R1) | Yes |
| (S, T, rest) → R2 UNIT + R3 BOOKING_ITEM | T | R2 (T → R2) | Yes |
| R1 → BOOKINGS + CUSTOMERS | CP | CUSTOMERS | Yes |
| BOOKINGS → BOOKINGS + STAFF | AG | STAFF | Yes |
| R2 → UNITS + MODELS | MF, MN | MODELS | Yes |
| MODELS → MODELS + CATEGORIES | CT | CATEGORIES | Yes |
| R3 → BOOKING_ITEMS + RETURNS | S, T | both | Yes |
| booking_items → L1 (booking_id, agreed_daily_rate) + L2 (equipment_id, agreed_daily_rate) | agreed_daily_rate | neither | No |

*Table 37: Lossless-join test of the decompositions.*

The lossless property was proved on the real data (query N3): the flat relation (booking, machine, customer, start date, model, agreed rate) has 47 rows; projected into R1 (booking_id, customer_id, start_date), R2 (equipment_id, model_id) and R3 (booking_id, equipment_id, agreed_daily_rate) and joined back, it gives 47 rows again with 0 missing and 0 extra rows. The last decomposition of the table is lossy: joining L1 and L2 gives 96 rows instead of 47, that is 49 spurious tuples. Booking 4 rented only machine 8 (a JCB at Rs 5,500), but the join also pairs it with machines 6, 7 and 30, which were rented at Rs 5,500 in other bookings. The project therefore always joins on a key.

![Figure 62](../submission/07_Screenshots/s51_lossless_join.jpg)

*Figure 62: Lossless join verified in MySQL Workbench: 47 original rows, 47 rows after joining the decomposed tables, but 96 rows after the lossy split.*

![Figure 63](../submission/07_Screenshots/s52_lossy_spurious.jpg)

*Figure 63: Spurious tuples of the lossy decomposition for booking 4: 1 real row and 3 SPURIOUS rows.*

**Dependency preservation.** A decomposition of R with dependencies F into R1, ..., Rn preserves dependencies if (F1 ∪ ... ∪ Fn)⁺ = F⁺, where Fi is the projection of F on Ri. Every dependency of F has all its attributes inside one final table, so it lies in some Fi and can be checked without a join:

| Dependency of RENTAL | Checked in | Enforced by |
|---|---|---|
| F1 S → BD, SD, ED, SA, CP, AG | BOOKINGS (bookings) | PRIMARY KEY |
| F2 CP → CN, CC | CUSTOMERS (customers) | PRIMARY KEY, UNIQUE (phone) |
| F3 AG → AN, AR | STAFF (staff) | PRIMARY KEY |
| F4 T → SN, DP, MF, MN and F5 SN → T | UNITS (equipment_units) | PRIMARY KEY, UNIQUE (asset_tag), UNIQUE (serial_number) |
| F6 MF, MN → CT, LR, DU | MODELS (equipment_models) | UNIQUE (manufacturer, model_name) |
| F7 CT → CD | CATEGORIES (equipment_categories) | PRIMARY KEY, UNIQUE (category_name) |
| F8 S, T → AR2 | BOOKING_ITEMS (booking_items) | UNIQUE (booking_id, equipment_id) |
| F8 S, T → RD, RC, LC | RETURNS (equipment_returns) | UNIQUE (booking_item_id) |

*Table 38: Dependencies preserved by the decomposition.*

Hence F1 ∪ ... ∪ Fn contains F, and the decomposition is both lossless and dependency-preserving. Some values are stored on purpose although they look repeated: booking_items.agreed_daily_rate (its dependency is (booking_id, equipment_id) → rate, not model_id → rate), security_deposits.required_amount and equipment_returns.late_charge are financial facts fixed at a point in time, so a later price or policy change does not rewrite old bills. Rental days, booking totals, amounts paid, balance due, the current state of a machine and the days overdue are derived values and are computed in views and functions instead of being stored.

# 11. Conclusion

The project delivers a complete MySQL database for a construction equipment and machinery rental company. Its 14 tables are derived from an ER model, documented in a data dictionary and normalised to BCNF with lossless, dependency-preserving decompositions that were also proved on the real data. Data rules are enforced inside the database by 14 primary keys, 16 foreign keys, 14 UNIQUE and 34 CHECK constraints and 12 triggers, and the main operations (booking, hand-over, payment, return, deposit settlement, cancellation and maintenance) run as ACID transactions in 14 stored procedures supported by 7 functions and 8 views. Concurrent bookings of the same machine are serialised by row locks, so a machine can never be rented twice for the same day. All SQL commands required by the assignment, fourteen procedural use cases, the concurrency scenario and 39 integrity tests were executed in MySQL Workbench, and 143 automated tests and 41 database health checks passed.

Possible future work, within the same database, includes weekly and monthly tariffs, GST on invoices, transport and operator charges, a scheduled event that reminds customers of overdue rentals, and maintenance planned by engine hours instead of rental days.

# References

[1] Silberschatz, A., Korth, H. F. and Sudarshan, S. *Database System Concepts*, 7th ed. McGraw-Hill, 2019.

[2] Elmasri, R. and Navathe, S. B. *Fundamentals of Database Systems*, 7th ed. Pearson, 2016.

[3] Date, C. J. *An Introduction to Database Systems*, 8th ed. Pearson, 2003.

[4] Chitkara University. *Course Handout: Database Management System (24CSE0209)*, July-December 2026.

[5] Oracle. *MySQL 8.0 Reference Manual*. https://dev.mysql.com/doc/refman/8.0/en/

[6] Oracle. *MySQL 8.0 Reference Manual: CHECK Constraints*. https://dev.mysql.com/doc/refman/8.0/en/create-table-check-constraints.html

[7] Oracle. *MySQL 8.0 Reference Manual: Stored Objects*. https://dev.mysql.com/doc/refman/8.0/en/stored-objects.html

[8] Oracle. *MySQL 8.0 Reference Manual: InnoDB Locking and Transaction Model*. https://dev.mysql.com/doc/refman/8.0/en/innodb-locking-transaction-model.html

[9] Oracle. *MySQL Workbench Manual*. https://dev.mysql.com/doc/workbench/en/

# Appendix: Submission Checklist

The first table maps every submission requirement of the assignment to the place where it is satisfied; the second maps the report structure prescribed in the documentation guidelines to the sections of this report.

| Submission requirement | Where it is provided |
|---|---|
| 1. Complete project documentation in PDF format | This report (submission/01_Project_Documentation.pdf) |
| 2. ER Diagram | Section 5.4, Figure 1 (submission/02_ER_Diagram.pdf) |
| 3. Relational Schema | Sections 5.5 and 5.6, Figure 2 (submission/03_Relational_Schema.pdf) |
| 4. Separate Data Dictionary for every table | Sections 6.1 to 6.14 (submission/04_Data_Dictionary.pdf) |
| 5. Complete MySQL database creation script | sql/00_master_setup.sql (submission/05_Database_Creation_Script.sql) |
| 6. SQL script with all table definitions and sample data | sql/01_create_database.sql and sql/02_seed_data.sql (submission/06_Table_Definitions_and_Sample_Data.sql) |
| 7. Screenshots of executed SQL queries and outputs | Sections 7, 8, 9 and 10 (submission/07_Screenshots/) |
| 8. Data Integrity and Validation Testing evidence | Section 9 and Section 8.15 (submission/08_Data_Integrity_Testing.pdf) |
| 9. Functional Dependencies and Normalization up to BCNF | Sections 10.1 to 10.5 (submission/09_Normalization_and_Decomposition.pdf) |
| 10. Decomposition with Lossless Join and Dependency Preservation | Section 10.6 |

*Table 39: Submission checklist.*

| Prescribed report structure | Where it is in this report |
|---|---|
| Title Page; Table of Contents | Page 1; page 2 |
| 1. Introduction | Section 1 (Project Overview, with Introduction in 1.1) |
| 2. E-R Diagram | Section 5.1-5.4 (entities, keys, relationships, Figures 1 and 2) |
| 3. Database Schema | Sections 5.5-5.6 (relational schema) and 6 (data dictionary) |
| 4. Use Cases: a. SQL queries; b. screenshots / output | Section 8 (UC-1 to UC-14, 8.15) and Section 7 for the SQL commands |

*Table 40: Mapping of the prescribed report structure to this report.*

**Run order:** 00_master_setup.sql (creates the whole database; running it again resets it) → scripts 03, 04 and 05 (read-only queries) → scripts 13, 14 and 15 (they undo their own changes) → 09_transactions.sql and 10_demo_queries.sql (they change data; run 00_master_setup.sql again afterwards). Statements marked EXPECTED ERROR are meant to fail.
