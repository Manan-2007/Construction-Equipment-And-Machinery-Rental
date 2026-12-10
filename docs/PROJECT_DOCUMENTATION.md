# Construction Equipment & Machinery Rental Management System

Database Management System (24CSE0209), Semester-III (Batch-2025), Chitkara University

Supervised by: Dr. Niharika Thakur

Submitted by: Arshpreet Kaur (2510992817), Manan Kochhar (2510993803), Atharv Bains (2510993832)

This Markdown file is the source text of `submission/01_Project_Documentation.pdf`.

# 1. Introduction

## 1.1 Project Overview

Business Scenario. CER Rentals is a fictional company that rents heavy construction machinery from three yards in Mohali, Ludhiana and Gurugram. It owns 32 machines of 17 models in 12 categories (excavators, backhoe loaders, mobile cranes, road rollers, dump trucks, diesel generators and others) and rents them to individuals, construction companies and government departments. A customer books one or more machines for a period, pays a refundable security deposit and receives the machines; the machines come back, possibly on different days, late or damaged; late fees and damage charges are calculated and the deposit is settled. Technicians service the machines, and a machine in the workshop cannot be rented.

Problem Statement. When rentals are kept on paper slips and spreadsheets, the same excavator can be promised to two customers for overlapping dates, a machine can be booked while it is in the workshop, deposits are forgotten or refunded twice, late fees are calculated differently by different clerks and old bills change when the price list is updated. The company needs a database that stores every fact once, rejects invalid data, never rents the same machine twice for the same day and records every booking, payment and return completely or not at all.

Objective. Design and implement a relational MySQL database, construction_rental_db, that manages construction equipment, machinery availability, rental bookings, customers, rental periods, rental charges, security deposits, payments, maintenance schedules and equipment return records, together with reports and an automatic audit trail.

Scope and Safety. This is an academic database project. All customer and staff data is fictional; machine manufacturers and models are real products used only as catalogue entries. The project uses MySQL Server and MySQL Workbench only; a front-end application is not required. All scripts were run on MySQL 9.7.1 with MySQL Workbench 8.0.47 CE in December 2026, and every output in this report is a screenshot of that run.

## 1.2 Learning Outcomes

- Translate the rental company's workflows into database requirements, business rules and an ER model.
- Design a relational schema with primary keys, foreign keys, UNIQUE, NOT NULL, CHECK and DEFAULT constraints, and document it in a data dictionary.
- Normalise the design up to BCNF and show lossless, dependency-preserving decomposition.
- Implement DDL, DML, SELECT queries, joins, aggregate functions, subqueries, set operations, views and indexes.
- Implement business processes with stored procedures, functions, cursors, triggers and transactions, and control concurrent bookings with row locks.
- Test data integrity with valid and invalid inputs and record the expected and actual behaviour.

## 1.3 Scope and Functional Requirements

| Module | Functional Requirements |
|---|---|
| Customer Management | Register individuals, companies and government departments with a valid phone, PIN code and e-mail; deactivate customers instead of deleting them. |
| Staff and Depot Management | Keep employees with their role (manager, rental agent, technician, accountant) and reporting hierarchy, and the three yards. |
| Equipment Catalogue and Inventory | Store categories, models with list prices and deposits, and every physical machine with asset tag, serial number, yard and condition; show the current state of each machine. |
| Availability and Booking | Find machines free for a period; book one or more machines in one all-or-nothing operation; prevent double booking; cancel bookings. |
| Rental Operations | Hand machines over after the deposit is paid; record on-time, early, late, damaged and partial returns; calculate late fees; complete the booking automatically. |
| Payments and Deposits | Record payments by method; block overpayment; collect, refund, retain or forfeit security deposits. |
| Maintenance | Schedule, start and complete preventive, corrective and inspection jobs; block bookings during maintenance. |
| Reports and Views | Inventory, active and overdue rentals, booking finances, customer history, revenue per machine and pending refunds. |
| Audit and Configuration | Log every booking status change; keep the business date and the late-fee policy. |

*Table 1: Module-wise scope and functional requirements of the rental database*

| ID | Functional requirement | Implemented by |
|---|---|---|
| FR-1 | Store each customer's type, name, organisation, phone, e-mail, address and registration date; phone and e-mail unique; valid formats | customers table, UNIQUE and CHECK (REGEXP) |
| FR-2 | A company or government customer must have an organisation name; a customer with bookings cannot be deleted | CHECK; FOREIGN KEY ... ON DELETE RESTRICT |
| FR-3 | Store staff with role, contact details, hire date and manager; removing a manager sets the reference to NULL | staff table, self FOREIGN KEY with ON DELETE SET NULL |
| FR-4 | Categories contain models and models contain machines; asset tag, serial number and (manufacturer, model_name) are unique | FOREIGN KEYs, UNIQUE constraints |
| FR-5 | Daily rate > 0, deposit >= 0, a RETIRED machine must have a retired date | CHECK constraints |
| FR-6 | List the machines that are free on every day of a requested period | sp_check_availability, fn_unit_conflict |
| FR-7 | Book several machines in one transaction; if any machine is busy, in maintenance or retired, nothing is booked | sp_create_booking, trg_booking_items_bi |
| FR-8 | The price agreed on the booking date is frozen; a rental lasts at most 180 days | booking_items.agreed_daily_rate; trg_bookings_bi |
| FR-9 | Machines are handed over only after the deposit is collected; each machine is returned once | trg_bookings_bu; UNIQUE (booking_item_id) |
| FR-10 | Late fee = late days × agreed daily rate × 1.5; the booking completes when the last machine returns | fn_late_charge; trg_equipment_returns_ai |
| FR-11 | Total received can never exceed the total charges; the deposit is settled after completion | trg_payments_bi; sp_settle_deposit |
| FR-12 | Maintenance cannot overlap a booking or another job and is assigned only to a technician | sp_schedule_maintenance, trg_maintenance_bi |
| FR-13 | Every booking status change is logged with the time and user | trg_bookings_ai, trg_bookings_au |
| FR-14 | Reports: booking finances, overdue rentals, machine states, revenue | 8 views, sp_overdue_report |

*Table 2: Functional requirements and where they are implemented*

# 2. E-R Diagram

## 2.1 Business Rules

- A category contains many models, and a model has many physical machines; every machine belongs to exactly one model and is parked at exactly one depot.
- Rental periods are inclusive: 10 to 12 November is 3 rental days (DATEDIFF(end, start) + 1).
- Two periods overlap if start1 <= end2 and start2 <= end1. A machine returned on day d can be rented again from day d + 1.
- A machine cannot be part of two overlapping live bookings, and it cannot be booked while it is in maintenance or retired.
- A booking with several machines is all or nothing: if one machine is not free, no part of the booking is saved.
- A booking moves RESERVED → ACTIVE → COMPLETED, or RESERVED → CANCELLED; no other change is allowed, and the customer and dates of a booking cannot be changed afterwards.
- Machines are handed over (ACTIVE) only during the booked period and only after the security deposit has been collected. Government customers pay no deposit.
- The rental charge is the sum of the agreed daily rates × rental days; an early return is still billed for the booked period. The late fee is late days × agreed daily rate × 1.5.
- Payments can never exceed the total charges of a booking.
- A deposit can be settled only after all machines are back; the part needed for unpaid charges is retained and the rest is refunded.
- Only a technician can be assigned to a maintenance job, and maintenance blocks bookings for its whole window.
- History is never deleted: customers, machines, bookings and payments that have history cannot be deleted (customers are deactivated and machines retired instead).
- Every change of a booking's status is recorded with the time and the database user who made it.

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

*Table 3: Data validation and integrity requirements*

Rules enforced by constraints and triggers hold for every statement, whether it comes from a procedure or is typed directly in Workbench. Rules that describe a whole process are enforced by stored procedures that run as one transaction. The rule numbers below follow the order of the business rules listed above.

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

*Table 4: Where each business rule is enforced*

## 2.2 ER Diagram

Figure 1 is the complete ER diagram of the database in Chen notation, printed on its own landscape page so that every entity, relationship and attribute can be read on screen. Rectangles are entities, diamonds are relationships and ellipses are attributes; key attributes are underlined, derived attributes (rental_days, current_state) have dashed ellipses, and the composite attribute address branches into its four parts. BOOKING_ITEM is an associative entity (a rectangle around a diamond) that resolves the M:N relationship *rents* between BOOKING and EQUIPMENT_UNIT. Double lines show total participation, and 1, N and M mark the cardinality ratios. The same design at table level, with data types and keys, is Figure 5 in Section 3.2.

![Figure 1](../diagrams/ER_Diagram_Conceptual_Chen.png)

*Figure 1: ER diagram of the construction_rental_db database (Chen notation). Notation: rectangle = entity, diamond = relationship, ellipse = attribute (underlined = key, dashed = derived), rectangle with diamond = associative entity, double line = total participation, 1 / N / M = cardinality.*

## 2.3 Entities and Relationships

The ER diagram represents the entities, attributes, primary keys and relationship cardinalities of the rental company. The implemented database contains fourteen tables:

- customers, staff and depots
- equipment_categories, equipment_models and equipment_units
- bookings and booking_items
- security_deposits and payments
- equipment_returns and maintenance_records
- booking_status_log and system_settings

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

*Table 5: Entities and their attributes*

Attribute types used: simple attributes (daily_rate, phone); a **composite** attribute, the customer address, made of address_line, city, state and pincode; **derived** attributes (rental_days of a booking and current_state of a machine), drawn with dashed ellipses and calculated by functions and views instead of being stored; and **key** attributes, underlined. The design has no multivalued attribute: the machines of a booking, which would be multivalued on a paper slip, are modelled by the M:N relationship *rents* and the associative entity BOOKING_ITEM, which carries the attribute agreed_daily_rate.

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

*Table 6: Relationships with their cardinality and participation*

All three kinds of cardinality occur: 1:1 (secured by, returned via, repaired by), 1:N (eleven relationships, one of them the recursive *manages*) and M:N (rents). The total participation of BOOKING in *rents* (every booking has at least one machine) is guaranteed by sp_create_booking and by the trigger trg_bookings_bu, which refuses to start a rental with no machines; it is not a declarative constraint.

# 3. Database Schema

## 3.1 Normalization

### Functional Dependencies and Their Types

A functional dependency X → Y means that any two rows with the same value of X always have the same value of Y; X is called the determinant. The types relevant to this project are:

- **Trivial:** Y is a subset of X, e.g. (booking_id, equipment_id) → booking_id. **Non-trivial:** Y is not a subset of X, e.g. booking_id → customer_id.
- **Full:** Y depends on the whole composite determinant, e.g. (booking_id, equipment_id) → agreed_daily_rate (neither the booking nor the machine alone fixes the agreed price). **Partial:** Y depends on part of a composite key, e.g. booking_id → start_date in a relation keyed by (booking_id, equipment_id).
- **Transitive:** X → Y and Y → Z with Y not a key, e.g. equipment_id → model_id → daily_rate.

Armstrong's axioms are used to derive further dependencies: reflexivity (if Y ⊆ X then X → Y), augmentation (if X → Y then XZ → YZ) and transitivity (if X → Y and Y → Z then X → Z), with the derived rules union (X → Y and X → Z give X → YZ), decomposition (X → YZ gives X → Y) and pseudo-transitivity (X → Y and WY → Z give WX → Z). For example, equipment_id → model_id and model_id → daily_rate give equipment_id → daily_rate by transitivity: a machine determines its current list price.

### Functional Dependencies Identified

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

*Table 7: Functional dependencies and candidate keys of every table.*

Every determinant in this table is a candidate key (a PRIMARY KEY, or a UNIQUE NOT NULL column), or a UNIQUE column that may be NULL. The dependencies were also checked on the stored data (query N1 of 15_normalization_demo.sql): booking_id → customer_id, equipment_id → model_id, (manufacturer, model_name) → daily_rate and (booking_id, equipment_id) → agreed_daily_rate all hold. model_id → agreed_daily_rate does **not** hold, because the same model was rented at two different prices; this is why the agreed price is stored per booking item and not taken from the model.

![Figure 2](../submission/07_Screenshots/s50_fd_check.jpg)

*Figure 2: Testing a dependency on the data: model_id → agreed_daily_rate does not hold, because CAT 320 was rented at Rs 14,000 and Rs 15,000 and the BD80 dozer at Rs 15,000 and Rs 16,000.*

### Normalization Issues in the Unnormalized Relation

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

*Table 8: Two rows of the unnormalised RENTAL_SLIP built from the sample data (bookings 17 and 18).*

- **Non-atomic values:** machines and payments are repeating groups with several values in one row, so "how many times was CER-EXC-001 rented?" cannot be answered with SQL.
- **Redundancy:** customer, agent, model and category details are copied onto every slip; in the flat relation the list price of the CAT 320 is stored 7 times and the description of Excavators 10 times (query N2b).
- **Insertion anomaly:** a new machine or a new category (such as Tower Cranes, which has no models yet) cannot be stored until someone rents it.
- **Update anomaly:** when the CAT 320 list price changes, every row that mentions it must be changed, and missing one leaves two "current" prices.
- **Deletion anomaly:** deleting slip 18 also deletes the only record that CER-FRK-001 is a Godrej GX 300 kept at the Mohali yard.

### Attribute Closure

After removing the repeating groups (below), the relation RENTAL has one row per (slip, machine). Its attributes are abbreviated as follows: S slip_no; BD, SD, ED, SA booking_date, start_date, end_date, site_address; CP, CN, CC customer phone, name and city; AG, AN, AR agent id, name and role; T asset_tag; SN serial_no; DP depot; MF, MN manufacturer and model_name; CT, CD category and its description; LR, DU list_rate and deposit_per_unit; AR2 agreed_rate; RD, RC, LC return_date, return_condition and late_charge. The business rules give the set F:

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

*Table 9: Functional dependencies F of the 1NF relation RENTAL.*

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

### Conversion to 1NF, 2NF, 3NF and BCNF

### First Normal Form (1NF)

Every value must be atomic and there must be no repeating groups. Each repeating group of RENTAL_SLIP is moved to its own relation: the machine group becomes one row per (slip, machine), the address is split into atomic parts, and the payments get their own relation because a slip has many payments independently of its machines.

```sql
RENTAL  (S, T, BD, SD, ED, SA, CP, CN, CC, AG, AN, AR, SN, DP, MF, MN, CT, CD, LR, DU, AR2, RD, RC, LC)   key {S, T}
PAYMENT (payment_id, S, payment_date, amount, method, reference)                                       key payment_id
```

### Second Normal Form (2NF)

The relation must be in 1NF with no partial dependency of a non-prime attribute on part of a candidate key. In RENTAL, the booking, customer and agent attributes depend on S alone (F1 to F3), and the machine, model and category attributes depend on T alone (F4, F6, F7). Removing these partial dependencies gives:

```sql
R1 BOOKING      (S, BD, SD, ED, SA, CP, CN, CC, AG, AN, AR)         key S
R2 UNIT         (T, SN, DP, MF, MN, CT, CD, LR, DU)                 key T (also SN)
R3 BOOKING_ITEM (S, T, AR2, RD, RC, LC)                             key {S, T}, only the full dependency F8
```

### Third Normal Form (3NF)

The relation must be in 2NF with no transitive dependency of a non-key attribute on the key. The transitive dependencies are removed into new relations:

| Transitive dependency | New relation |
|---|---|
| S → CP → CN, CC | CUSTOMERS (CP, CN, CC) |
| S → AG → AN, AR | STAFF (AG, AN, AR) |
| T → (MF, MN) → CT, LR, DU | MODELS (MF, MN, CT, LR, DU) |
| (MF, MN) → CT → CD | CATEGORIES (CT, CD) |

*Table 10: Transitive dependencies removed in 3NF.*

```sql
BOOKINGS      (S, BD, SD, ED, SA, CP, AG)      CUSTOMERS  (CP, CN, CC)          STAFF (AG, AN, AR)
UNITS         (T, SN, DP, MF, MN)              MODELS     (MF, MN, CT, LR, DU)  CATEGORIES (CT, CD)
BOOKING_ITEMS (S, T, AR2)                      RETURNS    (S, T, RD, RC, LC)    PAYMENTS (payment_id, S, ...)
```

BOOKING_ITEM was already in 3NF; it is still split into BOOKING_ITEMS and RETURNS so that a machine that has not come back yet carries no NULL return columns, and so that a UNIQUE key can stop a machine from being returned twice. The final design replaces the natural keys with surrogate keys (keeping the natural keys as UNIQUE), adds DEPOTS for the yard, and adds SECURITY_DEPOSITS, MAINTENANCE_RECORDS, BOOKING_STATUS_LOG and SYSTEM_SETTINGS from the requirements, giving the 14 tables of Section 3.2.

### Boyce-Codd Normal Form (BCNF)

For every non-trivial dependency X → Y, X must be a superkey. Table 7 shows that every determinant in every table (for example phone and email in customers, (manufacturer, model_name) in equipment_models, or (booking_id, equipment_id) in booking_items) is a candidate key, so all 14 tables are in BCNF.

A relation can be in 3NF without being in BCNF. If each rental agent worked at exactly one depot and a customer were always served by the same agent at a depot, SERVICE(customer, depot, agent) with customer, depot → agent and agent → depot would have the candidate keys {customer, depot} and {customer, agent}. It is in 3NF (depot is prime) but not in BCNF (agent is not a superkey). Its BCNF decomposition into (agent, depot) and (customer, agent) is lossless but loses the dependency customer, depot → agent. Our schema has no such rule, so it is in BCNF and dependency-preserving.

### Decomposition, Lossless Join and Dependency Preservation

Decomposition replaces a relation R by smaller relations R1 and R2 whose union of attributes is R. A decomposition must be lossless and should preserve dependencies.

#### Lossless Join

Joining R1 and R2 must return exactly the original rows, with no rows lost and no extra (spurious) rows. The test is that the common attributes R1 ∩ R2 must be a key of R1 or of R2.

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

*Table 11: Lossless-join test of the decompositions.*

The lossless property was proved on the real data (query N3): the flat relation (booking, machine, customer, start date, model, agreed rate) has 47 rows; projected into R1 (booking_id, customer_id, start_date), R2 (equipment_id, model_id) and R3 (booking_id, equipment_id, agreed_daily_rate) and joined back, it gives 47 rows again with 0 missing and 0 extra rows. The last decomposition of the table is lossy: joining L1 and L2 gives 96 rows instead of 47, that is 49 spurious tuples. Booking 4 rented only machine 8 (a JCB at Rs 5,500), but the join also pairs it with machines 6, 7 and 30, which were rented at Rs 5,500 in other bookings. The project therefore always joins on a key.

![Figure 3](../submission/07_Screenshots/s51_lossless_join.jpg)

*Figure 3: Lossless join verified in MySQL Workbench: 47 original rows, 47 rows after joining the decomposed tables, but 96 rows after the lossy split.*

![Figure 4](../submission/07_Screenshots/s52_lossy_spurious.jpg)

*Figure 4: Spurious tuples of the lossy decomposition for booking 4: 1 real row and 3 SPURIOUS rows.*

#### Dependency Preservation

A decomposition of R with dependencies F into R1, ..., Rn preserves dependencies if (F1 ∪ ... ∪ Fn)⁺ = F⁺, where Fi is the projection of F on Ri. Every dependency of F has all its attributes inside one final table, so it lies in some Fi and can be checked without a join:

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

*Table 12: Dependencies preserved by the decomposition.*

Hence F1 ∪ ... ∪ Fn contains F, and the decomposition is both lossless and dependency-preserving. Some values are stored on purpose although they look repeated: booking_items.agreed_daily_rate (its dependency is (booking_id, equipment_id) → rate, not model_id → rate), security_deposits.required_amount and equipment_returns.late_charge are financial facts fixed at a point in time, so a later price or policy change does not rewrite old bills. Rental days, booking totals, amounts paid, balance due, the current state of a machine and the days overdue are derived values and are computed in views and functions instead of being stored.

## 3.2 Relational Schema and Data Dictionary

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

*Table 13: ER-to-relational mapping rules applied to the rental model*

The mapping gives 14 tables: 13 from the entities and booking_items from the M:N relationship (BOOKING_ITEM). system_settings has no relationship; it holds the single configuration row used by every view and procedure.

### Relational Schema

Primary keys are underlined in the diagrams and marked PK here; foreign keys are marked FK with the table they reference.

| Relation | Attributes (PK = primary key, FK = foreign key, UQ = unique) |
|---|---|
| SYSTEM_SETTINGS | (settings_id PK, business_date, late_fee_multiplier, max_rental_days) |
| DEPOTS | (depot_id PK, depot_name UQ, city, state, phone) |
| STAFF | (staff_id PK, full_name, staff_role, phone UQ, email UQ, hire_date, manager_id FK→STAFF, is_active) |
| CUSTOMERS | (customer_id PK, customer_type, full_name, organisation_name, phone UQ, email UQ, address_line, city, state, pincode, registration_date, is_active) |
| EQUIPMENT_CATEGORIES | (category_id PK, category_name UQ, description) |
| EQUIPMENT_MODELS | (model_id PK, category_id FK→EQUIPMENT_CATEGORIES, manufacturer, model_name, capacity_spec, engine_power_hp, fuel_type, daily_rate, deposit_per_unit, service_interval_rental_days) UQ (manufacturer, model_name) |
| EQUIPMENT_UNITS | (equipment_id PK, model_id FK→EQUIPMENT_MODELS, depot_id FK→DEPOTS, asset_tag UQ, serial_number UQ, manufacture_year, purchase_date, purchase_cost, condition_rating, lifecycle_status, retired_date) |
| BOOKINGS | (booking_id PK, customer_id FK→CUSTOMERS, created_by_staff_id FK→STAFF, booking_date, start_date, expected_return_date, booking_status, site_address, cancelled_date, cancellation_reason) |
| BOOKING_ITEMS | (booking_item_id PK, booking_id FK→BOOKINGS, equipment_id FK→EQUIPMENT_UNITS, agreed_daily_rate) UQ (booking_id, equipment_id) |
| SECURITY_DEPOSITS | (deposit_id PK, booking_id FK→BOOKINGS UQ, required_amount, collected_amount, collected_date, refunded_amount, retained_amount, settled_date, retention_reason, deposit_status) |
| PAYMENTS | (payment_id PK, booking_id FK→BOOKINGS, amount, payment_date, payment_method, payment_type, payment_status, reference_no UQ) |
| EQUIPMENT_RETURNS | (return_id PK, booking_item_id FK→BOOKING_ITEMS UQ, return_date, received_by_staff_id FK→STAFF, return_condition, late_charge, damage_charge, damage_description, return_notes) |
| MAINTENANCE_RECORDS | (maintenance_id PK, equipment_id FK→EQUIPMENT_UNITS, technician_staff_id FK→STAFF, related_return_id FK→EQUIPMENT_RETURNS UQ, maintenance_type, maintenance_status, scheduled_start, scheduled_end, actual_start, actual_end, maintenance_cost, description) |
| BOOKING_STATUS_LOG | (log_id PK, booking_id FK→BOOKINGS, old_status, new_status, changed_at, changed_by) |

*Table 14: Relational schema of the 14 tables*

**Consistency check.** The ER diagram, the relational schema, the data dictionary below and the database itself describe the same 14 tables, 112 columns and 16 foreign keys. The data dictionary was generated from the installed database (information_schema), and Use Case 3 shows the constraint counts read from the live database.

![Figure 5](../diagrams/Relational_Schema_Diagram.png)

*Figure 5: Relational schema diagram of all 14 tables (Crow's Foot notation): every column with its data type, primary keys (PK), foreign keys (FK), unique keys (UQ) and the minimum and maximum cardinality at both ends of every relationship.*

### Primary Keys and Foreign Keys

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

*Table 15: The 16 foreign keys and their referential actions*

### Data Dictionary

The data dictionary below gives a separate table for each of the 14 tables of construction_rental_db. The data types and constraints were read from information_schema of the installed database, so they match the real tables exactly (Use Case 3 shows the constraint counts read from the live database); the descriptions were written by the team. The PK / FK column shows PK for a primary key and FK for a foreign key with the referenced table and column. Every table uses the InnoDB engine and the utf8mb4 character set; money columns are DECIMAL, and MySQL stores BOOLEAN as TINYINT(1) (1 = TRUE, 0 = FALSE).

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

*Table 16: The 14 tables of construction_rental_db (112 columns in total)*

### system_settings
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| settings_id | TINYINT | PK; NOT NULL; DEFAULT 1; CHECK chk_settings_single_row | Always 1 (CHECK) - guarantees a single configuration row |
| business_date | DATE | NULL allowed | Business 'today' (2026-11-20 in the demo); NULL = use the real CURDATE() |
| late_fee_multiplier | DECIMAL(4,2) | NOT NULL; DEFAULT 1.50; CHECK chk_settings_multiplier | Late fee per late day = agreed daily rate x this multiplier (1.50) |
| max_rental_days | SMALLINT | NOT NULL; DEFAULT 180; CHECK chk_settings_max_days | Longest booking allowed, in days (180) |

*Table 17: Data dictionary of the system_settings table*

### depots
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| depot_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the yard |
| depot_name | VARCHAR(60) | NOT NULL; UNIQUE (uq_depots_name) | Unique yard name |
| city | VARCHAR(60) | NOT NULL | City of the yard |
| state | VARCHAR(60) | NOT NULL | State of the yard |
| phone | VARCHAR(13) | NOT NULL; CHECK chk_depots_phone | Yard contact number, format +91XXXXXXXXXX |

*Table 18: Data dictionary of the depots table*

### staff
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| staff_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the employee |
| full_name | VARCHAR(100) | NOT NULL | Employee name |
| staff_role | ENUM('MANAGER','RENTAL_AGENT','TECHNICIAN','ACCOUNTANT') | NOT NULL | MANAGER, RENTAL_AGENT, TECHNICIAN or ACCOUNTANT - drives business permissions |
| phone | VARCHAR(13) | NOT NULL; UNIQUE (uq_staff_phone); CHECK chk_staff_phone | Unique mobile number |
| email | VARCHAR(100) | NOT NULL; UNIQUE (uq_staff_email); CHECK chk_staff_email | Unique work e-mail |
| hire_date | DATE | NOT NULL | Date of joining |
| manager_id | INT | FK → staff.staff_id; NULL allowed | Staff member this person reports to (NULL for the top manager); SET NULL if the manager row is deleted |
| is_active | TINYINT(1) | NOT NULL; DEFAULT 1 | FALSE = left the company; kept for history instead of deleting |

*Table 19: Data dictionary of the staff table*

### customers
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| customer_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the customer |
| customer_type | ENUM('INDIVIDUAL','COMPANY','GOVERNMENT') | NOT NULL; CHECK chk_customers_org | INDIVIDUAL, COMPANY or GOVERNMENT (government customers pay no deposit) |
| full_name | VARCHAR(100) | NOT NULL | Person's name, or contact person for an organisation |
| organisation_name | VARCHAR(150) | NULL allowed; CHECK chk_customers_org | Company / department name; mandatory unless INDIVIDUAL (CHECK) |
| phone | VARCHAR(13) | NOT NULL; UNIQUE (uq_customers_phone); CHECK chk_customers_phone | Unique mobile number +91XXXXXXXXXX (CHECK with REGEXP) |
| email | VARCHAR(100) | NULL allowed; UNIQUE (uq_customers_email); CHECK chk_customers_email | Unique e-mail (optional) |
| address_line | VARCHAR(200) | NOT NULL | Street address (atomic address parts = 1NF) |
| city | VARCHAR(60) | NOT NULL | City |
| state | VARCHAR(60) | NOT NULL | State / UT |
| pincode | CHAR(6) | NOT NULL; CHECK chk_customers_pincode | 6-digit Indian PIN code, cannot start with 0 |
| registration_date | DATE | NOT NULL; DEFAULT (curdate()) | Date the customer was registered |
| is_active | TINYINT(1) | NOT NULL; DEFAULT 1 | FALSE = blocked/deactivated; inactive customers cannot book |

*Table 20: Data dictionary of the customers table*

### equipment_categories
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| category_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the category |
| category_name | VARCHAR(60) | NOT NULL; UNIQUE (uq_categories_name) | Unique category name |
| description | VARCHAR(255) | NULL allowed | What the category is used for |

*Table 21: Data dictionary of the equipment_categories table*

### equipment_models
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| model_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the model |
| category_id | INT | FK → equipment_categories.category_id; NOT NULL | Category the model belongs to |
| manufacturer | VARCHAR(60) | NOT NULL; UNIQUE (uq_models_make_name: manufacturer, model_name) | Maker (Caterpillar, JCB, ...); unique together with model_name |
| model_name | VARCHAR(60) | NOT NULL; UNIQUE (uq_models_make_name: manufacturer, model_name) | Model designation |
| capacity_spec | VARCHAR(80) | NULL allowed | Key specification in words (weight, bucket size, kVA ...) |
| engine_power_hp | SMALLINT | NULL allowed; CHECK chk_models_hp | Engine power in horsepower |
| fuel_type | ENUM('DIESEL','PETROL','ELECTRIC') | NOT NULL; DEFAULT DIESEL | DIESEL, PETROL or ELECTRIC |
| daily_rate | DECIMAL(10,2) | NOT NULL; CHECK chk_models_rate | CURRENT list price per day in INR (> 0) |
| deposit_per_unit | DECIMAL(10,2) | NOT NULL; CHECK chk_models_deposit | Security deposit required per unit in INR |
| service_interval_rental_days | SMALLINT | NOT NULL; DEFAULT 30; CHECK chk_models_interval | Preventive service due after this many rental days |

*Table 22: Data dictionary of the equipment_models table*

### equipment_units
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| equipment_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the physical machine |
| model_id | INT | FK → equipment_models.model_id; NOT NULL | Which model this machine is |
| depot_id | INT | FK → depots.depot_id; NOT NULL | Home yard of the machine |
| asset_tag | VARCHAR(20) | NOT NULL; UNIQUE (uq_units_asset_tag) | Company asset label, e.g. CER-EXC-001 (unique) |
| serial_number | VARCHAR(40) | NOT NULL; UNIQUE (uq_units_serial) | Manufacturer chassis/serial number (unique) |
| manufacture_year | SMALLINT | NOT NULL; CHECK chk_units_year | Year of manufacture |
| purchase_date | DATE | NOT NULL; CHECK chk_units_retired | Date bought; machine cannot be booked before it |
| purchase_cost | DECIMAL(12,2) | NOT NULL; CHECK chk_units_cost | Purchase price in INR |
| condition_rating | ENUM('EXCELLENT','GOOD','FAIR','POOR') | NOT NULL; DEFAULT GOOD | EXCELLENT, GOOD, FAIR or POOR |
| lifecycle_status | ENUM('ACTIVE','RETIRED') | NOT NULL; DEFAULT ACTIVE; CHECK chk_units_retired | ACTIVE or RETIRED; daily availability is derived, not stored |
| retired_date | DATE | NULL allowed; CHECK chk_units_retired | Required when RETIRED, NULL when ACTIVE (CHECK) |

*Table 23: Data dictionary of the equipment_units table*

### bookings
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| booking_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the booking |
| customer_id | INT | FK → customers.customer_id; NOT NULL | Customer who rents |
| created_by_staff_id | INT | FK → staff.staff_id; NOT NULL | Agent/manager who made the booking |
| booking_date | DATE | NOT NULL; CHECK chk_bookings_advance | Date the booking was made (start_date >= booking_date) |
| start_date | DATE | NOT NULL; CHECK chk_bookings_advance; CHECK chk_bookings_period | First rental day (inclusive) |
| expected_return_date | DATE | NOT NULL; CHECK chk_bookings_period | Last rental day (inclusive); days = DATEDIFF + 1 |
| booking_status | ENUM('RESERVED','ACTIVE','COMPLETED','CANCELLED') | NOT NULL; DEFAULT RESERVED; CHECK chk_bookings_cancel | RESERVED -> ACTIVE -> COMPLETED, or RESERVED -> CANCELLED |
| site_address | VARCHAR(200) | NOT NULL | Construction site the machines go to |
| cancelled_date | DATE | NULL allowed; CHECK chk_bookings_cancel | Set only for CANCELLED bookings (CHECK) |
| cancellation_reason | VARCHAR(200) | NULL allowed; CHECK chk_bookings_cancel | Mandatory when CANCELLED |

*Table 24: Data dictionary of the bookings table*

### booking_items
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| booking_item_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the booking line |
| booking_id | INT | FK → bookings.booking_id; NOT NULL; UNIQUE (uq_booking_items_unit: booking_id, equipment_id) | Booking this line belongs to |
| equipment_id | INT | FK → equipment_units.equipment_id; NOT NULL; UNIQUE (uq_booking_items_unit: booking_id, equipment_id) | Physical machine rented; (booking_id, equipment_id) is unique |
| agreed_daily_rate | DECIMAL(10,2) | NOT NULL; CHECK chk_items_rate | Price per day agreed at booking time (historical snapshot) |

*Table 25: Data dictionary of the booking_items table*

### security_deposits
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| deposit_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the deposit |
| booking_id | INT | FK → bookings.booking_id; NOT NULL; UNIQUE (uq_deposits_booking) | Booking secured (UNIQUE -> at most one deposit per booking) |
| required_amount | DECIMAL(12,2) | NOT NULL; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg | Sum of model deposits at booking time |
| collected_amount | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_status | Money actually received (0 until collected) |
| collected_date | DATE | NULL allowed; CHECK chk_deposits_dates; CHECK chk_deposits_status | When it was collected |
| refunded_amount | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_status | Returned to the customer |
| retained_amount | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_deposits_balance; CHECK chk_deposits_nonneg; CHECK chk_deposits_retention; CHECK chk_deposits_status | Kept to cover late/damage/unpaid charges |
| settled_date | DATE | NULL allowed; CHECK chk_deposits_dates; CHECK chk_deposits_status | When the deposit was refunded/retained |
| retention_reason | VARCHAR(200) | NULL allowed; CHECK chk_deposits_retention | Why money was retained (mandatory if retained > 0) |
| deposit_status | ENUM('PENDING','HELD','REFUNDED','PARTIALLY_REFUNDED','FORFEITED','CANCELLED') | NOT NULL; DEFAULT PENDING; CHECK chk_deposits_status | PENDING, HELD, REFUNDED, PARTIALLY_REFUNDED, FORFEITED or CANCELLED - must match the amounts (CHECK) |

*Table 26: Data dictionary of the security_deposits table*

### payments
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| payment_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the payment |
| booking_id | INT | FK → bookings.booking_id; NOT NULL | Booking being paid for |
| amount | DECIMAL(12,2) | NOT NULL; CHECK chk_payments_amount | Amount in INR (> 0) |
| payment_date | DATE | NOT NULL | Date received |
| payment_method | ENUM('CASH','UPI','CARD','BANK_TRANSFER','CHEQUE') | NOT NULL; CHECK chk_payments_reference | CASH, UPI, CARD, BANK_TRANSFER or CHEQUE |
| payment_type | ENUM('ADVANCE','BALANCE','LATE_FEE','DAMAGE') | NOT NULL | ADVANCE, BALANCE, LATE_FEE or DAMAGE (purpose) |
| payment_status | ENUM('PENDING','COMPLETED','FAILED','REFUNDED') | NOT NULL; DEFAULT COMPLETED | PENDING, COMPLETED, FAILED or REFUNDED - only COMPLETED counts as received |
| reference_no | VARCHAR(40) | NULL allowed; UNIQUE (uq_payments_reference); CHECK chk_payments_reference | UPI/NEFT/cheque reference; unique; required unless CASH |

*Table 27: Data dictionary of the payments table*

### equipment_returns
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| return_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the return |
| booking_item_id | INT | FK → booking_items.booking_item_id; NOT NULL; UNIQUE (uq_returns_item) | Line returned (UNIQUE -> a machine is returned once per booking) |
| return_date | DATE | NOT NULL | Actual return date |
| received_by_staff_id | INT | FK → staff.staff_id; NOT NULL | Staff member who inspected the machine |
| return_condition | ENUM('GOOD','MINOR_DAMAGE','MAJOR_DAMAGE') | NOT NULL; DEFAULT GOOD; CHECK chk_returns_damage | GOOD, MINOR_DAMAGE or MAJOR_DAMAGE |
| late_charge | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_returns_charges | late days x agreed rate x multiplier, fixed at return time |
| damage_charge | DECIMAL(12,2) | NOT NULL; DEFAULT 0.00; CHECK chk_returns_charges; CHECK chk_returns_damage | Repair cost charged to the customer (0 if GOOD) |
| damage_description | VARCHAR(255) | NULL allowed; CHECK chk_returns_damage | What was damaged (required if not GOOD) |
| return_notes | VARCHAR(255) | NULL allowed | Free-text remarks |

*Table 28: Data dictionary of the equipment_returns table*

### maintenance_records
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| maintenance_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the job |
| equipment_id | INT | FK → equipment_units.equipment_id; NOT NULL | Machine being maintained |
| technician_staff_id | INT | FK → staff.staff_id; NULL allowed | In-house technician; NULL = external workshop |
| related_return_id | INT | FK → equipment_returns.return_id; NULL allowed; UNIQUE (uq_maintenance_return) | Return whose damage this job repairs (optional, unique) |
| maintenance_type | ENUM('PREVENTIVE','CORRECTIVE','INSPECTION') | NOT NULL | PREVENTIVE, CORRECTIVE or INSPECTION |
| maintenance_status | ENUM('SCHEDULED','IN_PROGRESS','COMPLETED','CANCELLED') | NOT NULL; DEFAULT SCHEDULED; CHECK chk_maint_status_dates | SCHEDULED, IN_PROGRESS, COMPLETED or CANCELLED |
| scheduled_start | DATE | NOT NULL; CHECK chk_maint_sched_period | Planned first day |
| scheduled_end | DATE | NOT NULL; CHECK chk_maint_sched_period | Planned last day |
| actual_start | DATE | NULL allowed; CHECK chk_maint_actual_period; CHECK chk_maint_status_dates | Real start (set when IN_PROGRESS) |
| actual_end | DATE | NULL allowed; CHECK chk_maint_actual_period; CHECK chk_maint_status_dates | Real finish (set when COMPLETED) |
| maintenance_cost | DECIMAL(10,2) | NOT NULL; DEFAULT 0.00; CHECK chk_maint_cost | Cost to the company in INR |
| description | VARCHAR(255) | NOT NULL | Work done / planned |

*Table 29: Data dictionary of the maintenance_records table*

### booking_status_log
| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| log_id | INT | PK; NOT NULL; AUTO_INCREMENT | Surrogate key of the log entry |
| booking_id | INT | FK → bookings.booking_id; NOT NULL | Booking whose status changed |
| old_status | VARCHAR(20) | NULL allowed | Previous status (NULL for the first entry) |
| new_status | VARCHAR(20) | NOT NULL | New status |
| changed_at | DATETIME | NOT NULL; DEFAULT (CURRENT_TIMESTAMP) | Timestamp of the change |
| changed_by | VARCHAR(100) | NOT NULL | MySQL account that made the change (CURRENT_USER()) |

*Table 30: Data dictionary of the booking_status_log table*

## 3.3 MySQL Implementation and Sample Data

The database was implemented in MySQL Workbench. sql/00_master_setup.sql creates everything in one run: it is the concatenation of 01_create_database.sql (CREATE DATABASE, the 14 tables with all constraints, 11 secondary indexes and two ALTER TABLE statements), 02_seed_data.sql (sample data), 06_views.sql (8 views), 07_procedures_functions.sql (7 functions and 14 stored procedures) and 08_triggers.sql (12 triggers). Tables were created in dependency order so that referenced parent tables exist before dependent tables. The bookings table below shows a primary key, two foreign keys, NOT NULL, DEFAULT, ENUM and CHECK constraints together.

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

Sample data was inserted with 02_seed_data.sql to support meaningful query execution and reporting. The records are realistic but fictional: Indian customers with +91 mobile numbers and real PIN codes, real machine models with prices in rupees, and 26 bookings that cover 15 business scenarios (completed, active, overdue, future, cancelled, partially returned, late and damaged rentals; deposits refunded, retained and forfeited).

| Table | Sample Data Included |
|---|---|
| system_settings | 1 configuration row (business date 20 November 2026, late-fee multiplier 1.5, maximum 180 days) |
| depots | 3 yards (Mohali, Ludhiana, Gurugram) |
| staff | 8 employees (1 manager, 3 rental agents, 3 technicians, 1 accountant) |
| customers | 18 customers (5 individuals, 11 companies, 2 government departments) |
| equipment_categories | 12 categories |
| equipment_models | 17 models |
| equipment_units | 32 physical machines |
| bookings | 26 bookings (15 completed, 4 active, 5 reserved, 2 cancelled) |
| booking_items | 47 booking items |
| security_deposits | 23 deposits |
| payments | 28 payments |
| equipment_returns | 28 returns |
| maintenance_records | 15 maintenance jobs |
| booking_status_log | 26 audit rows |

*Table 31: Sample data included in each table (284 rows in all)*

Verification was performed in MySQL Workbench with SHOW TABLES, DESCRIBE, information_schema and COUNT(*) queries (Use Cases 1 to 4). Figure 6 shows the final result of running 00_master_setup.sql.

![Figure 6](../submission/07_Screenshots/s00_master_setup.jpg)

*Figure 6: Executing 00_master_setup.sql in MySQL Workbench: the final status row confirms 14 tables, 8 views, 21 stored routines and 12 triggers*

## 3.4 Data Integrity and Validation Testing

The constraints were tested with valid and invalid inputs using the script 14_integrity_validation_tests.sql. It is run after 00_master_setup.sql in MySQL Workbench. Invalid inputs must be rejected, and the error code and message prove which rule stopped them; valid inputs (DEFAULT values, UPDATE, DELETE and cascading actions) must be accepted with the shown result. Every valid change runs inside a transaction that is rolled back, so the sample data is unchanged afterwards (18 customers, 32 machines and 26 bookings before and after). The error codes are: 1062 duplicate PRIMARY KEY or UNIQUE value, 1048 NULL in a NOT NULL column, 1364 NOT NULL column without a DEFAULT left out, 1452 foreign key parent does not exist, 1451 parent still has child rows, 3819 CHECK constraint violated, 1265 value not in the ENUM list, 1292 invalid date and 1644 business rule raised by a trigger or procedure with SIGNAL. Table 32 records the expected and the actual behaviour of all 39 tests, and the figures after it show selected tests in Workbench.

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

*Table 32: Data integrity and validation tests with the expected and the actual behaviour (sql/14_integrity_validation_tests.sql).*

![Figure 7](../submission/07_Screenshots/s40_t01_duplicate_pk.jpg)
![Figure 7](../submission/07_Screenshots/s41_t03_duplicate_unique.jpg)

*Figure 7: T01 and T03: a duplicate PRIMARY KEY (depot_id = 1) and a duplicate value in a UNIQUE column (customer phone) are both rejected with error 1062.*

![Figure 8](../submission/07_Screenshots/s42_t07_not_null.jpg)
![Figure 8](../submission/07_Screenshots/s43_t10_invalid_fk.jpg)

*Figure 8: T07 and T10: NULL in the NOT NULL column full_name (error 1048) and a machine whose model 999 does not exist (error 1452, foreign key).*

![Figure 9](../submission/07_Screenshots/s44_t33_delete_restrict.jpg)
![Figure 9](../submission/07_Screenshots/s45_t16_check.jpg)

*Figure 9: T33 and T16: deleting a customer who has bookings is blocked by ON DELETE RESTRICT (error 1451); an invalid phone number violates the CHECK constraint chk_customers_phone (error 3819).*

![Figure 10](../submission/07_Screenshots/s46_t22_enum.jpg)

*Figure 10: T22: 'NGO' is not one of the ENUM values of customer_type (error 1265).*

![Figure 11](../submission/07_Screenshots/s47_t24_defaults.jpg)

*Figure 11: T24 and T25: the columns left out of the INSERT received their DEFAULT values (registration_date = today, is_active = 1, condition_rating = GOOD, lifecycle_status = ACTIVE, retired_date = NULL); then ROLLBACK.*

![Figure 12](../submission/07_Screenshots/s48_t31_on_update_cascade.jpg)
![Figure 12](../submission/07_Screenshots/s49_t34_on_delete_set_null.jpg)

*Figure 12: T31 and T34: ON UPDATE CASCADE moves the 10 machines of depot 3 to depot 30 when the depot key changes; ON DELETE SET NULL clears the manager and technician references when a technician is deleted (both rolled back).*

Besides these 39 tests, three automated test files were run in MySQL. Each test statement runs inside a small helper procedure that records PASS or FAIL instead of stopping at the first expected error.

| Test suite | What it covers | Result |
|---|---|---|
| tests/integrity_tests.sql | PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, NOT NULL, ENUM and DATE domains | 31 / 31 passed |
| tests/business_rule_tests.sql | double booking, cancellation, hand-over, partial and duplicate returns, maintenance clashes, audit log | 68 / 68 passed |
| tests/financial_tests.sql | charges, price snapshot, overpayment, late fees, damage, deposit refund / retain / forfeit, reconciliation | 44 / 44 passed |
| tests/verify_database.sql | schema objects, row counts, orphan rows, overlaps, lifecycle and financial invariants | 41 / 41 checks passed |

*Table 33: Automated test suites and their results*

# 4. Use Cases (Problem Statements)

Each use case states a problem of the rental company, the SQL statement that solves it, its business interpretation and the output of the statement in MySQL Workbench. All statements were executed on the project database; statements that change data run inside a transaction that is rolled back, except the booking story of Use Cases 38 to 50, after which the database was reset with 00_master_setup.sql. The stored procedures, functions and triggers called in Use Cases 37 to 53 are listed in Annexure B.

## Use Case 1: List all tables and views of the database.

SQL Statement:

```sql
SHOW FULL TABLES;
```

Business Interpretation: Confirms that construction_rental_db contains the 14 base tables of the design and the 8 views built on them.

![Figure 13](../submission/07_Screenshots/s01_show_tables.jpg)

*Figure 13: Output of Use Case 1*

## Use Case 2: Show the structure of the bookings table.

SQL Statement:

```sql
DESCRIBE bookings;
```

Business Interpretation: Shows the columns created by CREATE TABLE with their data types, keys (PRI, MUL), NULL rules and defaults, for example booking_status ENUM with DEFAULT 'RESERVED'.

![Figure 14](../submission/07_Screenshots/s02_describe_table.jpg)

*Figure 14: Output of Use Case 2*

## Use Case 3: Count the declared constraints of each type.

SQL Statement:

```sql
SELECT constraint_type, COUNT(*) AS how_many
FROM information_schema.table_constraints
WHERE constraint_schema = 'construction_rental_db'
GROUP BY constraint_type
ORDER BY constraint_type;
```

Business Interpretation: Reads the constraints from the data dictionary of MySQL: 34 CHECK, 16 FOREIGN KEY, 14 PRIMARY KEY and 14 UNIQUE constraints protect the data.

![Figure 15](../submission/07_Screenshots/s03_constraints.jpg)

*Figure 15: Output of Use Case 3*

## Use Case 4: Count the sample records in each table.

SQL Statement:

```sql
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'equipment_categories', COUNT(*) FROM equipment_categories
UNION ALL SELECT 'equipment_models', COUNT(*) FROM equipment_models
UNION ALL SELECT 'equipment_units', COUNT(*) FROM equipment_units
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'booking_items', COUNT(*) FROM booking_items
UNION ALL SELECT 'security_deposits', COUNT(*) FROM security_deposits
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'equipment_returns', COUNT(*) FROM equipment_returns
UNION ALL SELECT 'maintenance_records', COUNT(*) FROM maintenance_records;
```

Business Interpretation: Verifies that 02_seed_data.sql loaded meaningful sample data into every table (284 rows in all).

![Figure 16](../submission/07_Screenshots/s09_row_counts.jpg)

*Figure 16: Output of Use Case 4*

## Use Case 5: Display active company customers in Punjab sorted by name.

SQL Statement:

```sql
SELECT customer_id, organisation_name, full_name AS contact_person, city
FROM customers
WHERE customer_type = 'COMPANY' AND state = 'Punjab' AND is_active = TRUE
ORDER BY organisation_name;
```

Business Interpretation: Uses WHERE with AND to select rows and ORDER BY to sort them: 7 active company customers in Punjab.

![Figure 17](../submission/07_Screenshots/s13_select_where_order.jpg)

*Figure 17: Output of Use Case 5*

## Use Case 6: Summarise the completed payments.

SQL Statement:

```sql
SELECT COUNT(*)              AS completed_payments,
       SUM(amount)           AS total_received,
       ROUND(AVG(amount), 2) AS average_payment,
       MIN(amount)           AS smallest_payment,
       MAX(amount)           AS largest_payment
FROM payments
WHERE payment_status = 'COMPLETED';
```

Business Interpretation: COUNT, SUM, AVG, MIN and MAX turn 25 completed payments into one summary row: Rs 33,85,300 received in total.

![Figure 18](../submission/07_Screenshots/s14_aggregates.jpg)

*Figure 18: Output of Use Case 6*

## Use Case 7: Display the models in which more than Rs 1 crore is invested.

SQL Statement:

```sql
SELECT model_id, COUNT(*) AS units_owned, SUM(purchase_cost) AS total_investment
FROM equipment_units
GROUP BY model_id
HAVING SUM(purchase_cost) > 10000000
ORDER BY total_investment DESC;
```

Business Interpretation: GROUP BY forms one group per model and HAVING keeps only the groups whose total purchase cost is above Rs 1 crore.

![Figure 19](../submission/07_Screenshots/s15_group_by_having.jpg)

*Figure 19: Output of Use Case 7*

## Use Case 8: Display bookings with customer and agent names.

SQL Statement:

```sql
SELECT b.booking_id, COALESCE(c.organisation_name, c.full_name) AS customer,
       s.full_name AS booked_by, b.start_date, b.expected_return_date, b.booking_status
FROM bookings b
INNER JOIN customers c ON c.customer_id = b.customer_id
INNER JOIN staff     s ON s.staff_id    = b.created_by_staff_id
ORDER BY b.booking_id;
```

Business Interpretation: INNER JOIN combines bookings with customers and staff, so every booking shows who rented and which agent created it.

![Figure 20](../submission/07_Screenshots/s16_inner_join.jpg)

*Figure 20: Output of Use Case 8*

## Use Case 9: Count the models in every category, including empty categories.

SQL Statement:

```sql
SELECT c.category_name, COUNT(m.model_id) AS models
FROM equipment_categories c
LEFT JOIN equipment_models m ON m.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY models DESC, c.category_name;
```

Business Interpretation: LEFT JOIN keeps every category; Tower Cranes appears with 0 models, which an INNER JOIN would drop.

![Figure 21](../submission/07_Screenshots/s17_left_join.jpg)

*Figure 21: Output of Use Case 9*

## Use Case 10: Show how many times each machine was booked.

SQL Statement:

```sql
SELECT u.asset_tag, COUNT(bi.booking_item_id) AS times_booked
FROM booking_items bi
RIGHT JOIN equipment_units u ON u.equipment_id = bi.equipment_id
GROUP BY u.equipment_id, u.asset_tag
ORDER BY times_booked, u.asset_tag;
```

Business Interpretation: RIGHT JOIN keeps every machine of equipment_units; machines that were never booked show 0.

![Figure 22](../submission/07_Screenshots/s18_right_join.jpg)

*Figure 22: Output of Use Case 10*

## Use Case 11: Display technicians and maintenance jobs on both sides.

SQL Statement:

```sql
SELECT t.full_name AS technician, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
LEFT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id
UNION
SELECT t.full_name, mr.maintenance_id, mr.maintenance_type
FROM (SELECT * FROM staff WHERE staff_role = 'TECHNICIAN') t
RIGHT JOIN maintenance_records mr ON mr.technician_staff_id = t.staff_id
ORDER BY technician, maintenance_id;
```

Business Interpretation: MySQL has no FULL OUTER JOIN, so LEFT JOIN UNION RIGHT JOIN is used: a technician with no job and a job done by an outside workshop both appear.

![Figure 23](../submission/07_Screenshots/s19_full_outer_join.jpg)

*Figure 23: Output of Use Case 11*

## Use Case 12: Display every employee with the manager they report to.

SQL Statement:

```sql
SELECT e.staff_id, e.full_name AS employee, e.staff_role, m.full_name AS reports_to
FROM staff e
LEFT JOIN staff m ON m.staff_id = e.manager_id
ORDER BY e.staff_id;
```

Business Interpretation: A SELF JOIN of staff resolves the recursive relationship manager_id → staff_id.

![Figure 24](../submission/07_Screenshots/s20_self_join.jpg)

*Figure 24: Output of Use Case 12*

## Use Case 13: Find the customers who rented an excavator.

SQL Statement:

```sql
SELECT customer_id, COALESCE(organisation_name, full_name) AS customer
FROM customers
WHERE customer_id IN (
    SELECT b.customer_id FROM bookings b
    JOIN booking_items bi ON bi.booking_id = b.booking_id
    WHERE b.booking_status <> 'CANCELLED'
      AND bi.equipment_id IN (
          SELECT u.equipment_id FROM equipment_units u
          JOIN equipment_models m ON m.model_id = u.model_id
          WHERE m.category_id = (SELECT category_id FROM equipment_categories
                                 WHERE category_name = 'Excavators')))
ORDER BY customer;
```

Business Interpretation: Three nested IN subqueries go from category to model to machine to booking: 6 customers have rented an excavator.

![Figure 25](../submission/07_Screenshots/s21_nested_subquery.jpg)

*Figure 25: Output of Use Case 13*

## Use Case 14: Find bookings worth more than the same customer's average booking.

SQL Statement:

```sql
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
```

Business Interpretation: A correlated subquery is re-evaluated for every outer row, so each booking is compared with its own customer's average.

![Figure 26](../submission/07_Screenshots/s22_correlated_subquery.jpg)

*Figure 26: Output of Use Case 14*

## Use Case 15: Find the customers who have never made a booking.

SQL Statement:

```sql
SELECT c.customer_id, COALESCE(c.organisation_name, c.full_name) AS customer, c.registration_date
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM bookings b WHERE b.customer_id = c.customer_id);
```

Business Interpretation: NOT EXISTS returns the registered customers with no booking at all (2 customers).

![Figure 27](../submission/07_Screenshots/s23_exists_not_exists.jpg)

*Figure 27: Output of Use Case 15*

## Use Case 16: Build one phone directory of customers and staff.

SQL Statement:

```sql
SELECT COALESCE(organisation_name, full_name) AS name, phone, 'CUSTOMER' AS contact_type FROM customers
UNION
SELECT full_name, phone, CONCAT('STAFF - ', staff_role) FROM staff
ORDER BY contact_type, name;
```

Business Interpretation: UNION combines the contacts of two tables into one list and removes duplicates.

![Figure 28](../submission/07_Screenshots/s24_union.jpg)

*Figure 28: Output of Use Case 16*

## Use Case 17: Find machines that were both rented and maintained in 2026.

SQL Statement:

```sql
SELECT DISTINCT bi.equipment_id
FROM booking_items bi
JOIN bookings b ON b.booking_id = bi.booking_id
WHERE YEAR(b.start_date) = 2026 AND b.booking_status <> 'CANCELLED'
  AND bi.equipment_id IN (SELECT mr.equipment_id FROM maintenance_records mr
                          WHERE YEAR(mr.scheduled_start) = 2026
                            AND mr.maintenance_status <> 'CANCELLED')
ORDER BY bi.equipment_id;
```

Business Interpretation: MySQL's equivalent of INTERSECT (IN with a subquery) returns machines 3, 6, 11, 12, 16, 18, 19, 24 and 25.

![Figure 29](../submission/07_Screenshots/s25_intersect_equivalent.jpg)

*Figure 29: Output of Use Case 17*

## Use Case 18: Find active machines that have never been booked.

SQL Statement:

```sql
SELECT equipment_id
FROM equipment_units
WHERE lifecycle_status = 'ACTIVE'
  AND equipment_id NOT IN (SELECT equipment_id FROM booking_items)
ORDER BY equipment_id;
```

Business Interpretation: MySQL's equivalent of MINUS (NOT IN) returns the 5 machines that were never booked: 5, 13, 21, 28 and 32.

![Figure 30](../submission/07_Screenshots/s26_minus_equivalent.jpg)

*Figure 30: Output of Use Case 18*

## Use Case 19: Find the categories that have an active machine at every depot.

SQL Statement:

```sql
SELECT c.category_id, c.category_name
FROM equipment_categories c
WHERE NOT EXISTS (
    SELECT 1 FROM depots d
    WHERE NOT EXISTS (
        SELECT 1
        FROM equipment_units u JOIN equipment_models m ON m.model_id = u.model_id
        WHERE m.category_id = c.category_id AND u.depot_id = d.depot_id
          AND u.lifecycle_status = 'ACTIVE'))
ORDER BY c.category_id;
```

Business Interpretation: Relational division written with a double NOT EXISTS: Excavators, Backhoe Loaders, Mobile Cranes and Diesel Generators are stocked at all three yards.

![Figure 31](../submission/07_Screenshots/s71_relational_division.jpg)

*Figure 31: Output of Use Case 19*

## Use Case 20: Register a new customer with default values.

SQL Statement:

```sql
START TRANSACTION;
INSERT INTO customers (customer_type, full_name, organisation_name, phone, email, address_line, city, state, pincode)
VALUES ('COMPANY', 'Simran Kaur', 'Kaur Infra Projects', '+919988776655', 'simran@kaurinfra.in', 'Sector 115', 'Mohali', 'Punjab', '140307');
SELECT * FROM customers WHERE phone = '+919988776655';
ROLLBACK;
```

Business Interpretation: The INSERT gives the new customer an AUTO_INCREMENT id and fills registration_date (today) and is_active (1) from their DEFAULT values; ROLLBACK then removes the test row.

![Figure 32](../submission/07_Screenshots/s10_insert.jpg)

*Figure 32: Output of Use Case 20*

## Use Case 21: Update a customer's e-mail and city.

SQL Statement:

```sql
START TRANSACTION;
UPDATE customers SET email = 'arjun.verma@outlook.com', city = 'Kharar' WHERE customer_id = 17;
SELECT customer_id, full_name, email, city FROM customers WHERE customer_id = 17;
ROLLBACK;
```

Business Interpretation: UPDATE changes one row (1 row affected) inside a transaction; ROLLBACK keeps the sample data unchanged.

![Figure 33](../submission/07_Screenshots/s11_update.jpg)

*Figure 33: Output of Use Case 21*

## Use Case 22: Delete a customer who has no bookings.

SQL Statement:

```sql
START TRANSACTION;
SELECT COUNT(*) AS customers_before FROM customers;
DELETE FROM customers WHERE customer_id = 14;
SELECT COUNT(*) AS customers_after_delete FROM customers;
ROLLBACK;
```

Business Interpretation: DELETE removes the customer (18 rows before, 17 after); ROLLBACK restores it. A customer with bookings cannot be deleted (Section 3.4, T33).

![Figure 34](../submission/07_Screenshots/s12_delete.jpg)

*Figure 34: Output of Use Case 22*

## Use Case 23: Add, modify and rename columns with ALTER TABLE.

SQL Statement:

```sql
ALTER TABLE depots ADD COLUMN opening_date DATE NULL AFTER state;
ALTER TABLE depots ADD COLUMN yard_area_sqm INT NOT NULL DEFAULT 5000;
ALTER TABLE depots MODIFY COLUMN yard_area_sqm MEDIUMINT UNSIGNED NOT NULL DEFAULT 5000;
ALTER TABLE depots RENAME COLUMN yard_area_sqm TO yard_area_m2;
ALTER TABLE depots ALTER COLUMN opening_date SET DEFAULT '2020-01-01';
ALTER TABLE depots ADD CONSTRAINT chk_depots_area CHECK (yard_area_m2 BETWEEN 500 AND 200000);
ALTER TABLE depots ADD INDEX idx_depots_city (city);
UPDATE depots SET opening_date = '2018-04-01', yard_area_m2 = 12000 WHERE depot_id = 1;
SELECT depot_id, depot_name, city, opening_date, yard_area_m2 FROM depots;

DESCRIBE depots;
```

Business Interpretation: ALTER TABLE adds two columns (existing rows get NULL or the DEFAULT 5000), changes a data type, renames a column, adds a default, a CHECK constraint and an index.

![Figure 35](../submission/07_Screenshots/s04_alter_table.jpg)
![Figure 35](../submission/07_Screenshots/s05_alter_describe.jpg)

*Figure 35: Output of Use Case 23*

## Use Case 24: Reject invalid data with a CHECK constraint added by ALTER TABLE.

SQL Statement:

```sql
UPDATE depots SET yard_area_m2 = 10 WHERE depot_id = 2;
```

Business Interpretation: The new CHECK constraint works at once: a yard of 10 m² is rejected with error 3819.

![Figure 36](../submission/07_Screenshots/s06_alter_check_error.jpg)

*Figure 36: Output of Use Case 24*

## Use Case 25: Restore the depots table with ALTER TABLE ... DROP.

SQL Statement:

```sql
ALTER TABLE depots
    DROP CHECK chk_depots_area,
    DROP INDEX idx_depots_city,
    DROP COLUMN opening_date,
    DROP COLUMN yard_area_m2;
DESCRIBE depots;
```

Business Interpretation: One ALTER TABLE drops the CHECK constraint, the index and both added columns, restoring the original five columns.

![Figure 37](../submission/07_Screenshots/s07_alter_revert.jpg)

*Figure 37: Output of Use Case 25*

## Use Case 26: Create, rename, truncate and drop a staging table.

SQL Statement:

```sql
CREATE TABLE price_revision_staging (
    revision_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    model_id INT NOT NULL,
    new_daily_rate DECIMAL(10,2) NOT NULL CHECK (new_daily_rate > 0),
    effective_from DATE NOT NULL,
    approved BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_price_revision_model FOREIGN KEY (model_id) REFERENCES equipment_models (model_id));
INSERT INTO price_revision_staging (model_id, new_daily_rate, effective_from)
VALUES (1, 15750, '2027-04-01'), (4, 5800, '2027-04-01'), (14, 3200, '2027-04-01');
ALTER TABLE price_revision_staging RENAME TO price_revisions_2027;
TRUNCATE TABLE price_revisions_2027;
ALTER TABLE price_revisions_2027 DROP FOREIGN KEY fk_price_revision_model;
DROP TABLE price_revisions_2027;
DROP TABLE IF EXISTS price_revisions_2027;
SHOW TABLES LIKE 'price%';
```

Business Interpretation: CREATE TABLE, RENAME, TRUNCATE (rows removed, structure kept), DROP FOREIGN KEY and DROP TABLE all succeed; DROP TABLE IF EXISTS on the dropped table only gives a warning.

![Figure 38](../submission/07_Screenshots/s08_create_truncate_drop.jpg)

*Figure 38: Output of Use Case 26*

## Use Case 27: Create a view of the active customers.

SQL Statement:

```sql
CREATE VIEW vw_active_customers AS
SELECT customer_id, customer_type, full_name, organisation_name, phone, email,
       address_line, city, state, pincode, is_active
FROM customers
WHERE is_active = TRUE
WITH CHECK OPTION;
SELECT customer_id, full_name, organisation_name, city, is_active FROM vw_active_customers;
```

Business Interpretation: The view behaves like a virtual table: it shows the 17 active customers and hides the inactive one.

![Figure 39](../submission/07_Screenshots/s27_create_view.jpg)

*Figure 39: Output of Use Case 27*

## Use Case 28: Insert and update rows through the view.

SQL Statement:

```sql
START TRANSACTION;
INSERT INTO vw_active_customers (customer_type, full_name, organisation_name, phone, email,
                                 address_line, city, state, pincode, is_active)
VALUES ('COMPANY', 'Simran Gill', 'Gill Steel Structures', '+919988001122', 'simran@gillsteel.in',
        'Industrial Area Phase 8', 'Mohali', 'Punjab', '160071', TRUE);
UPDATE vw_active_customers SET city = 'Kharar', pincode = '140301' WHERE phone = '+919988001122';
SELECT c.customer_id, c.full_name, c.city, c.pincode, c.registration_date
FROM customers c WHERE c.phone = '+919988001122';
ROLLBACK;
```

Business Interpretation: A simple view on one table is updatable: the INSERT and UPDATE are stored in the base table customers (then rolled back).

![Figure 40](../submission/07_Screenshots/s28_view_insert_update.jpg)

*Figure 40: Output of Use Case 28*

## Use Case 29: Stop changes that would make a row leave the view.

SQL Statement:

```sql
UPDATE vw_active_customers SET is_active = FALSE WHERE customer_id = 1;
```

Business Interpretation: WITH CHECK OPTION rejects the update that would make the customer inactive (error 1369).

![Figure 41](../submission/07_Screenshots/s29_view_check_option_error.jpg)

*Figure 41: Output of Use Case 29*

## Use Case 30: Delete a row through the view.

SQL Statement:

```sql
START TRANSACTION;
DELETE FROM vw_active_customers WHERE customer_id = 14;
SELECT COUNT(*) AS customer_14_rows_left FROM customers WHERE customer_id = 14;
ROLLBACK;
```

Business Interpretation: DELETE through the view removes the row from the base table: 0 rows are left for customer 14 inside the transaction.

![Figure 42](../submission/07_Screenshots/s30_view_delete.jpg)

*Figure 42: Output of Use Case 30*

## Use Case 31: Alter and drop the view.

SQL Statement:

```sql
ALTER VIEW vw_active_customers AS
SELECT customer_id, organisation_name, full_name AS contact_person, phone, city
FROM customers WHERE is_active = TRUE AND customer_type = 'COMPANY';
SELECT * FROM vw_active_customers;
SELECT table_name AS view_name, is_updatable FROM information_schema.views
WHERE table_schema = 'construction_rental_db' ORDER BY table_name;
DROP VIEW vw_active_customers;
```

Business Interpretation: ALTER VIEW changes the definition, information_schema.views shows which views are updatable, and DROP VIEW removes only the definition.

![Figure 43](../submission/07_Screenshots/s31_view_alter_drop.jpg)

*Figure 43: Output of Use Case 31*

## Use Case 32: Try to update a view built with GROUP BY.

SQL Statement:

```sql
UPDATE vw_booking_financial_summary SET balance_due = 0 WHERE booking_id = 16;
```

Business Interpretation: A view with GROUP BY and aggregate functions is not updatable (error 1288).

![Figure 44](../submission/07_Screenshots/s32_view_not_updatable.jpg)

*Figure 44: Output of Use Case 32*

## Use Case 33: Display the financial summary of every booking.

SQL Statement:

```sql
SELECT booking_id, customer_name, booking_status, rental_charge, late_charges, damage_charges,
       total_charges, amount_received, balance_due, deposit_status
FROM vw_booking_financial_summary;
```

Business Interpretation: The view vw_booking_financial_summary computes rental, late and damage charges, amount received and balance due of every booking.

![Figure 45](../submission/07_Screenshots/s33_business_view.jpg)

*Figure 45: Output of Use Case 33*

## Use Case 34: Display the current state of every machine.

SQL Statement:

```sql
SELECT current_state, COUNT(*) AS units
FROM vw_equipment_inventory
GROUP BY current_state;
SELECT asset_tag, category_name, model_name, depot_name, current_state, next_reservation_start
FROM vw_equipment_inventory ORDER BY category_name, asset_tag;
```

Business Interpretation: The view vw_equipment_inventory derives each machine's state (available, reserved, on rent, in maintenance, retired) from bookings and maintenance instead of storing it.

![Figure 46](../submission/07_Screenshots/s34_view_inventory.jpg)

*Figure 46: Output of Use Case 34*

## Use Case 35: List the indexes of the bookings and booking_items tables.

SQL Statement:

```sql
SELECT table_name, index_name, seq_in_index, column_name, non_unique
FROM information_schema.statistics
WHERE table_schema = 'construction_rental_db' AND table_name IN ('bookings', 'booking_items')
ORDER BY table_name, index_name, seq_in_index;
```

Business Interpretation: Shows the clustered PRIMARY indexes, the UNIQUE index, the foreign-key index and the composite secondary indexes with their column order.

![Figure 47](../submission/07_Screenshots/s69_index_list.jpg)

*Figure 47: Output of Use Case 35*

## Use Case 36: Check how MySQL runs the availability query.

SQL Statement:

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT COUNT(*)
FROM booking_items bi
JOIN bookings b ON b.booking_id = bi.booking_id
LEFT JOIN equipment_returns r ON r.booking_item_id = bi.booking_item_id
WHERE bi.equipment_id = 7
  AND b.booking_status IN ('RESERVED','ACTIVE','COMPLETED')
  AND b.start_date <= '2026-11-27'
  AND COALESCE(r.return_date, b.expected_return_date) >= '2026-11-23';
```

Business Interpretation: EXPLAIN shows a ref lookup on idx_items_equipment_booking and eq_ref lookups on the PRIMARY and UNIQUE keys, so no table is scanned.

![Figure 48](../submission/07_Screenshots/s70_explain.jpg)

*Figure 48: Output of Use Case 36*

## Use Case 37: Find the machines that are free for a whole rental period.

SQL Statement:

```sql
CALL sp_check_availability('2026-11-23', '2026-11-27', 2);
```

Business Interpretation: The procedure sp_check_availability lists only CER-BHL-002 and CER-BHL-003 as free on every day from 23 to 27 November (one machine is on rent, one is booked, one is retired).

![Figure 49](../submission/07_Screenshots/s35_proc_availability.jpg)

*Figure 49: Output of Use Case 37*

## Use Case 38: Register a customer and book two machines in one transaction.

SQL Statement:

```sql
INSERT INTO customers (customer_type, full_name, organisation_name, phone, email, address_line, city, state, pincode, registration_date)
VALUES ('COMPANY', 'Mehar Singh Brar', 'Brar Constructions', '+919417012345', 'mehar@brarconstructions.in',
        'Near Bus Stand, Kharar Road', 'Kurali', 'Punjab', '140103', '2026-11-20');
SET @cust = LAST_INSERT_ID();
CALL sp_create_booking(@cust, 2, '2026-11-23', '2026-11-27', '7,27', 'Brar Residency, Kurali', @bk);
SELECT b.booking_id, c.organisation_name AS customer, u.asset_tag, CONCAT(m.manufacturer, ' ', m.model_name) AS machine,
       bi.agreed_daily_rate, b.start_date, b.expected_return_date, b.booking_status, sd.required_amount AS deposit, sd.deposit_status
FROM bookings b
JOIN customers c        ON c.customer_id  = b.customer_id
JOIN booking_items bi   ON bi.booking_id  = b.booking_id
JOIN equipment_units u  ON u.equipment_id = bi.equipment_id
JOIN equipment_models m ON m.model_id     = u.model_id
LEFT JOIN security_deposits sd ON sd.booking_id = b.booking_id
WHERE b.booking_id = @bk;
```

Business Interpretation: sp_create_booking creates booking 27 with both machines at today's list prices (Rs 5,500 and Rs 900 per day) and a pending deposit of Rs 35,000, all in one transaction.

![Figure 50](../submission/07_Screenshots/s53_uc2_register_and_book.jpg)

*Figure 50: Output of Use Case 38*

## Use Case 39: Prevent the same machine from being booked twice.

SQL Statement:

```sql
CALL sp_create_booking(4, 3, '2026-11-25', '2026-11-26', '7', 'Panchkula', @second_booking);
```

Business Interpretation: The trigger on booking_items locks the machine and finds the overlapping booking, so the second booking is refused (error 1644, BOOKING_CONFLICT) and nothing is saved.

![Figure 51](../submission/07_Screenshots/s37_double_booking_error.jpg)

*Figure 51: Output of Use Case 39*

## Use Case 40: Calculate the rental charge of a booking.

SQL Statement:

```sql
SELECT bi.booking_item_id, u.asset_tag, bi.agreed_daily_rate,
       fn_rental_days(b.start_date, b.expected_return_date) AS rental_days,
       bi.agreed_daily_rate * fn_rental_days(b.start_date, b.expected_return_date) AS item_charge,
       fn_booking_rental_charge(b.booking_id) AS booking_rental_charge
FROM bookings b
JOIN booking_items bi  ON bi.booking_id  = b.booking_id
JOIN equipment_units u ON u.equipment_id = bi.equipment_id
WHERE b.booking_id = 27;
```

Business Interpretation: fn_rental_days counts both the first and the last day (5 days); 5,500 × 5 + 900 × 5 gives a rental charge of Rs 32,000.

![Figure 52](../submission/07_Screenshots/s54_uc4_rental_charge.jpg)

*Figure 52: Output of Use Case 40*

## Use Case 41: Refuse to hand machines over before the deposit is paid.

SQL Statement:

```sql
CALL sp_set_business_date('2026-11-23');
CALL sp_start_rental(27);
```

Business Interpretation: On 23 November the trigger on bookings refuses the hand-over: "Security deposit must be collected before handover".

![Figure 53](../submission/07_Screenshots/s55_uc5_handover_refused.jpg)

*Figure 53: Output of Use Case 41*

## Use Case 42: Collect the security deposit and hand the machines over.

SQL Statement:

```sql
CALL sp_collect_deposit(27);
CALL sp_start_rental(27);
SELECT b.booking_id, b.booking_status, sd.required_amount, sd.collected_amount, sd.collected_date, sd.deposit_status
FROM bookings b JOIN security_deposits sd ON sd.booking_id = b.booking_id
WHERE b.booking_id = 27;
```

Business Interpretation: After sp_collect_deposit the deposit of Rs 35,000 is HELD and sp_start_rental moves the booking to ACTIVE.

![Figure 54](../submission/07_Screenshots/s56_uc5_deposit_and_handover.jpg)

*Figure 54: Output of Use Case 42*

## Use Case 43: Take an advance payment and block an overpayment.

SQL Statement:

```sql
CALL sp_record_payment(27, 10000, 'UPI', 'ADVANCE', 'UPI-DEMO-27', @pay1);
CALL sp_record_payment(27, 50000, 'CASH', 'BALANCE', NULL, @pay2);
```

Business Interpretation: An advance of Rs 10,000 leaves a balance of Rs 22,000; a payment of Rs 50,000 is refused because it exceeds the balance (error 1644).

![Figure 55](../submission/07_Screenshots/s57_uc6_payment_and_overpayment.jpg)

*Figure 55: Output of Use Case 43*

## Use Case 44: Record a partial return and refuse a duplicate return.

SQL Statement:

```sql
CALL sp_set_business_date('2026-11-25');
SET @item_compactor = (SELECT booking_item_id FROM booking_items WHERE booking_id = 27 AND equipment_id = 27);
CALL sp_return_equipment(@item_compactor, NULL, 'GOOD', 0, NULL, 4, @ret1);
CALL sp_return_equipment(@item_compactor, NULL, 'GOOD', 0, NULL, 4, @ret_dup);
```

Business Interpretation: The compactor comes back on time while the JCB stays out (booking still ACTIVE); returning the same machine again is refused.

![Figure 56](../submission/07_Screenshots/s58_uc7_partial_return.jpg)

*Figure 56: Output of Use Case 44*

## Use Case 45: Record a late return with its late fee.

SQL Statement:

```sql
CALL sp_set_business_date('2026-11-29');
SET @item_jcb = (SELECT booking_item_id FROM booking_items WHERE booking_id = 27 AND equipment_id = 7);
CALL sp_return_equipment(@item_jcb, NULL, 'GOOD', 0, NULL, 5, @ret2);
```

Business Interpretation: The JCB due on 27 November is returned on 29 November: 2 late days × 5,500 × 1.5 = Rs 16,500, and the last return sets the booking to COMPLETED.

![Figure 57](../submission/07_Screenshots/s59_uc7_late_return.jpg)

*Figure 57: Output of Use Case 45*

## Use Case 46: Settle the security deposit.

SQL Statement:

```sql
CALL sp_record_payment(27, 22000, 'UPI', 'BALANCE', 'UPI-DEMO-BAL-27', @pay3);
CALL sp_settle_deposit(27);
SELECT f.booking_id, f.booking_status, f.rental_charge, f.late_charges, f.total_charges, f.payments_received,
       f.deposit_retained, sd.refunded_amount AS deposit_refunded, f.balance_due, f.deposit_status
FROM vw_booking_financial_summary f JOIN security_deposits sd ON sd.booking_id = f.booking_id
WHERE f.booking_id = 27;
```

Business Interpretation: After the rent balance is paid, Rs 16,500 of the deposit is retained for the late fee and Rs 18,500 refunded; the balance due is 0.00.

![Figure 58](../submission/07_Screenshots/s60_uc8_settle_deposit.jpg)

*Figure 58: Output of Use Case 46*

## Use Case 47: Show the audit trail of a booking.

SQL Statement:

```sql
SELECT log_id, booking_id, old_status, new_status, changed_at, changed_by
FROM booking_status_log
WHERE booking_id = 27
ORDER BY log_id;
```

Business Interpretation: The AFTER INSERT and AFTER UPDATE triggers wrote every status change of booking 27 (RESERVED, ACTIVE, COMPLETED) with the time and the database user.

![Figure 59](../submission/07_Screenshots/s61_uc9_audit_trail.jpg)

*Figure 59: Output of Use Case 47*

## Use Case 48: Cancel a reserved booking.

SQL Statement:

```sql
CALL sp_cancel_booking(24, 'Customer postponed the project');
CALL sp_cancel_booking(27, 'Change of plan');
```

Business Interpretation: Reserved booking 24 is cancelled with no charges and its pending deposit is closed; cancelling the completed booking 27 is refused.

![Figure 60](../submission/07_Screenshots/s62_uc10_cancel_booking.jpg)

*Figure 60: Output of Use Case 48*

## Use Case 49: Schedule maintenance without clashing with a rental.

SQL Statement:

```sql
CALL sp_schedule_maintenance(7, 'PREVENTIVE', '2026-11-30', '2026-11-30', 5, 'Post-rental service', @m1);
CALL sp_schedule_maintenance(29, 'PREVENTIVE', '2026-12-05', '2026-12-06', 5, 'Mid-rental service', @m2);
```

Business Interpretation: A service for the returned JCB on 30 November is scheduled; a service for CER-EXC-006 during its booking is refused (BOOKING_CONFLICT).

![Figure 61](../submission/07_Screenshots/s63_uc11_schedule_maintenance.jpg)

*Figure 61: Output of Use Case 49*

## Use Case 50: Produce the daily overdue report with a cursor.

SQL Statement:

```sql
CALL sp_overdue_report();
```

Business Interpretation: The cursor in sp_overdue_report walks the overdue machines: CER-EXC-003 is 13 days overdue (HIGH, Rs 2,53,500) and CER-RLR-002 6 days (MEDIUM, Rs 72,000); 2 machines and Rs 3,25,500 in total.

![Figure 62](../submission/07_Screenshots/s64_uc12_overdue_report_cursor.jpg)
![Figure 62](../submission/07_Screenshots/s65_uc12_overdue_report_summary.jpg)

*Figure 62: Output of Use Case 50*

## Use Case 51: Let two agents book the same machine at the same moment.

SQL Statement:

```sql
-- Session A (mysql command-line client)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date, expected_return_date,
                      booking_status, site_address)
VALUES (4, 2, '2026-11-20', '2026-11-26', '2026-11-28', 'RESERVED', 'Session A: Panchkula site');
INSERT INTO booking_items (booking_id, equipment_id, agreed_daily_rate) VALUES (LAST_INSERT_ID(), 7, 5500);
SELECT SLEEP(20) AS holding_lock_20_s;
COMMIT;                    -- committed at 11:39:06

-- Session B (MySQL Workbench), started one second after Session A
SELECT CONNECTION_ID() AS session_b;
CALL sp_create_booking(10, 3, '2026-11-27', '2026-11-30', '7', 'Session B: Zirakpur site', @b);
```

Business Interpretation: Session A holds the row lock on machine 7 for 20 seconds; Session B's CALL waits ("Running..."), then sees A's committed booking and is refused after 18.402 s. Exactly one booking exists, so concurrent bookings never double-book a machine.

![Figure 63](../submission/07_Screenshots/s66_uc13_session_b_waiting.jpg)
![Figure 63](../submission/07_Screenshots/s67_uc13_session_b_refused.jpg)

*Figure 63: Output of Use Case 51*

## Use Case 52: Undo a wrong change with ROLLBACK.

SQL Statement:

```sql
START TRANSACTION;
UPDATE equipment_models SET daily_rate = daily_rate * 2 WHERE model_id > 0;
SELECT model_name, daily_rate AS rate_inside_transaction FROM equipment_models WHERE model_id IN (1, 4);
ROLLBACK;
SELECT model_name, daily_rate AS rate_after_rollback FROM equipment_models WHERE model_id IN (1, 4);
```

Business Interpretation: A wrong UPDATE doubles every daily rate inside the transaction (30,000 and 11,000); ROLLBACK restores the original prices 15,000 and 5,500 (atomicity).

![Figure 64](../submission/07_Screenshots/s39_transaction_rollback.jpg)

*Figure 64: Output of Use Case 52*

## Use Case 53: Undo part of a transaction with SAVEPOINT.

SQL Statement:

```sql
START TRANSACTION;
UPDATE security_deposits SET collected_amount = required_amount, collected_date = '2026-11-20', deposit_status = 'HELD'
WHERE booking_id = 23;
SAVEPOINT deposit_collected;
INSERT INTO payments (booking_id, amount, payment_date, payment_method, payment_type, payment_status, reference_no)
VALUES (23, 5000.00, '2026-11-20', 'UPI', 'ADVANCE', 'COMPLETED', 'UPI-TXN-DEMO-0023B');
SELECT deposit_status, payments_received INTO @dep1, @paid1 FROM vw_booking_financial_summary WHERE booking_id = 23;
ROLLBACK TO SAVEPOINT deposit_collected;
SELECT deposit_status, payments_received INTO @dep2, @paid2 FROM vw_booking_financial_summary WHERE booking_id = 23;
ROLLBACK;
SELECT deposit_status INTO @dep3 FROM security_deposits WHERE booking_id = 23;
SELECT @dep1 AS deposit_1, @paid1 AS paid_1,      -- after UPDATE + INSERT
       @dep2 AS deposit_2, @paid2 AS paid_2,      -- after ROLLBACK TO SAVEPOINT
       @dep3 AS deposit_3;                        -- after ROLLBACK
```

Business Interpretation: After the deposit update a SAVEPOINT is set; ROLLBACK TO SAVEPOINT undoes only the payment (paid_2 = 0.00, deposit_2 still HELD) and the final ROLLBACK undoes the rest (deposit_3 PENDING).

![Figure 65](../submission/07_Screenshots/s68_uc14_savepoint.jpg)

*Figure 65: Output of Use Case 53*

# 5. Conclusion and Future Enhancements

The Construction Equipment & Machinery Rental Management System demonstrates the design and implementation of a relational database for an equipment rental company. Its 14 tables are derived from an ER model, documented in a data dictionary and normalised to BCNF with lossless, dependency-preserving decompositions that were also proved on the real data. Data rules are enforced inside MySQL by 14 primary keys, 16 foreign keys, 14 UNIQUE and 34 CHECK constraints and 12 triggers, and the main operations (booking, hand-over, payment, return, deposit settlement, cancellation and maintenance) run as ACID transactions in 14 stored procedures supported by 7 functions and 8 views. Concurrent bookings of the same machine are serialised by row locks, so a machine can never be rented twice for the same day. All 53 use cases and 39 integrity tests were executed in MySQL Workbench, and 143 automated tests and 41 database health checks passed.

Possible future enhancements include a web or mobile interface for agents and customers, weekly and monthly tariffs with GST invoices, transport and operator charges, automatic reminders for due and overdue rentals, online payment integration, maintenance planned by engine hours instead of rental days, and dashboard reporting for the management.

# Annexure A: Project Details (Evaluation Notice)

| Item | Details |
|---|---|
| Course | Database Management System (24CSE0209), Semester-III (Batch-2025) |
| Project title | Construction Equipment & Machinery Rental Management System |
| Project description | A database system to manage construction equipment, machinery availability, rental bookings, customers, rental periods, rental charges, security deposits, maintenance schedules, and equipment return records. |
| Team members | Arshpreet Kaur (2510992817), Manan Kochhar (2510993803), Atharv Bains (2510993832) |
| Faculty | Dr. Niharika Thakur |
| Database and tools | MySQL Server 9.7.1 and MySQL Workbench 8.0.47 CE (scripts compatible with MySQL 8.0.16 and later); no front-end |
| Database name | construction_rental_db: 14 tables, 8 views, 7 functions, 14 stored procedures, 12 triggers, 284 sample rows |

*Table 34: Project details*

| Submission requirement | Where it is provided |
|---|---|
| 1. Complete project documentation in PDF format | This report (submission/01_Project_Documentation.pdf) |
| 2. ER Diagram | Section 2.2, Figure 1 (submission/02_ER_Diagram.pdf) |
| 3. Relational Schema | Section 3.2, Figure 5 (submission/03_Relational_Schema.pdf) |
| 4. Separate Data Dictionary for every table | Section 3.2, Data Dictionary (submission/04_Data_Dictionary.pdf) |
| 5. Complete MySQL database creation script | sql/00_master_setup.sql (submission/05_Database_Creation_Script.sql) |
| 6. SQL script with all table definitions and sample data | sql/01_create_database.sql and sql/02_seed_data.sql (submission/06_Table_Definitions_and_Sample_Data.sql) |
| 7. Screenshots of executed SQL queries and outputs | Section 4, Use Cases 1 to 53 (submission/07_Screenshots/) |
| 8. Data Integrity and Validation Testing evidence | Section 3.4 (submission/08_Data_Integrity_Testing.pdf) |
| 9. Functional Dependencies and Normalization up to BCNF | Section 3.1 (submission/09_Normalization_and_Decomposition.pdf) |
| 10. Decomposition with Lossless Join and Dependency Preservation | Section 3.1, Decomposition, Lossless Join and Dependency Preservation |

*Table 35: Submission checklist*

Run order: 00_master_setup.sql (creates the whole database; running it again resets it) → scripts 03, 04 and 05 (read-only queries) → scripts 13, 14 and 15 (they undo their own changes) → 09_transactions.sql and 10_demo_queries.sql (they change data; run 00_master_setup.sql again afterwards). Statements marked EXPECTED ERROR in the scripts are meant to fail.

# Annexure B: Stored Procedures, Functions and Triggers

This annexure lists the stored programs called in Use Cases 37 to 53, exactly as they are defined in sql/07_procedures_functions.sql and sql/08_triggers.sql (the scripts use DELIMITER $$).

### Functions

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

### Stored Procedures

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

```sql
CREATE PROCEDURE sp_create_booking(
    IN  p_customer_id   INT,
    IN  p_staff_id      INT,
    IN  p_start         DATE,
    IN  p_end           DATE,
    IN  p_equipment_ids VARCHAR(255),
    IN  p_site_address  VARCHAR(200),
    OUT p_booking_id    INT)
BEGIN
    DECLARE v_today       DATE DEFAULT fn_business_date();
    DECLARE v_max_days    INT;
    DECLARE v_list        VARCHAR(255);
    DECLARE v_token       VARCHAR(20);
    DECLARE v_unit_count  INT DEFAULT 0;
    DECLARE v_cust_active BOOLEAN;
    DECLARE v_cust_type   VARCHAR(12);
    DECLARE v_staff_ok    INT DEFAULT 0;
    DECLARE v_eq_id       INT;
    DECLARE v_tag         VARCHAR(20);
    DECLARE v_reason      VARCHAR(30);
    DECLARE v_deposit     DECIMAL(12,2) DEFAULT 0;
    DECLARE v_rate        DECIMAL(10,2);
    DECLARE v_unit_deposit DECIMAL(10,2);
    DECLARE v_done        INT DEFAULT 0;
    DECLARE v_msg         VARCHAR(255);

    -- cursor walks the requested units in ascending id order (deadlock-safe locking)
    DECLARE cur_units CURSOR FOR
        SELECT equipment_id FROM tmp_requested_units ORDER BY equipment_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS tmp_requested_units;
        SET p_booking_id = NULL;
        RESIGNAL;                       -- pass the original error to the caller
    END;

    SET p_booking_id = NULL;

    -- ---------- 1. validate simple inputs ----------
    SELECT max_rental_days INTO v_max_days FROM system_settings WHERE settings_id = 1;

    IF p_start IS NULL OR p_end IS NULL OR p_end < p_start THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid rental period: expected return date is before start date';
    END IF;
    IF p_start < v_today THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rental cannot start in the past';
    END IF;
    IF fn_rental_days(p_start, p_end) > v_max_days THEN
        SET v_msg = CONCAT('Rental period exceeds the maximum of ', v_max_days, ' days');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF p_equipment_ids IS NULL OR TRIM(p_equipment_ids) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'At least one equipment id is required';
    END IF;

    SELECT COUNT(*) INTO v_staff_ok FROM staff
    WHERE staff_id = p_staff_id AND is_active = TRUE AND staff_role IN ('RENTAL_AGENT','MANAGER');
    IF v_staff_ok = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking must be created by an active rental agent or manager';
    END IF;

    -- ---------- 2. parse '7,21,26' into a temporary table (WHILE loop) ----------
    DROP TEMPORARY TABLE IF EXISTS tmp_requested_units;
    CREATE TEMPORARY TABLE tmp_requested_units (equipment_id INT PRIMARY KEY);

    SET v_list = CONCAT(REPLACE(p_equipment_ids, ' ', ''), ',');
    WHILE LOCATE(',', v_list) > 0 DO
        SET v_token = SUBSTRING_INDEX(v_list, ',', 1);
        SET v_list  = SUBSTRING(v_list, LOCATE(',', v_list) + 1);
        IF v_token <> '' THEN
            IF v_token NOT REGEXP '^[0-9]+$' THEN
                SET v_msg = CONCAT('Invalid equipment id: ', v_token);
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
            END IF;
            IF EXISTS (SELECT 1 FROM tmp_requested_units WHERE equipment_id = CAST(v_token AS UNSIGNED)) THEN
                SET v_msg = CONCAT('Equipment id ', v_token, ' is listed more than once');
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
            END IF;
            INSERT INTO tmp_requested_units VALUES (CAST(v_token AS UNSIGNED));
            SET v_unit_count = v_unit_count + 1;
        END IF;
    END WHILE;

    IF v_unit_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'At least one equipment id is required';
    END IF;
    IF EXISTS (SELECT 1 FROM tmp_requested_units t
               WHERE NOT EXISTS (SELECT 1 FROM equipment_units u WHERE u.equipment_id = t.equipment_id)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'One or more equipment ids do not exist';
    END IF;

    -- ---------- 3. the atomic part ----------
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;   -- each read sees latest committed data
    START TRANSACTION;

    -- customer must exist and be active (shared lock: nobody deactivates it meanwhile)
    SELECT is_active, customer_type INTO v_cust_active, v_cust_type
    FROM customers WHERE customer_id = p_customer_id FOR SHARE;
    IF v_done = 1 OR v_cust_active IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;
    IF v_cust_active = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer account is inactive';
    END IF;

    -- booking header first (rolled back automatically if any unit fails)
    INSERT INTO bookings (customer_id, created_by_staff_id, booking_date, start_date,
                          expected_return_date, booking_status, site_address)
    VALUES (p_customer_id, p_staff_id, v_today, p_start, p_end, 'RESERVED', p_site_address);
    SET p_booking_id = LAST_INSERT_ID();

    -- for every requested unit (ascending id): lock it, check it, add it
    OPEN cur_units;
    unit_loop: LOOP
        FETCH cur_units INTO v_eq_id;
        IF v_done = 1 THEN
            LEAVE unit_loop;
        END IF;

        SELECT u.asset_tag, m.daily_rate, m.deposit_per_unit
          INTO v_tag, v_rate, v_unit_deposit
        FROM equipment_units u JOIN equipment_models m ON m.model_id = u.model_id
        WHERE u.equipment_id = v_eq_id
        FOR UPDATE;                                    -- serialises bookings of this unit

        SET v_reason = fn_unit_conflict(v_eq_id, p_start, p_end, NULL, NULL);
        IF v_reason IS NOT NULL THEN
            SET v_msg = CONCAT('Equipment ', v_tag, ' is not available for the requested period (', v_reason, ')');
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;   -- -> EXIT handler -> ROLLBACK of everything
        END IF;

        -- price snapshot: today's list price becomes the agreed price.
        -- (Row-by-row VALUES insert: MySQL error 1442 forbids the item trigger
        --  from locking equipment_units if this INSERT itself SELECTed from it.)
        INSERT INTO booking_items (booking_id, equipment_id, agreed_daily_rate)
        VALUES (p_booking_id, v_eq_id, v_rate);
        SET v_deposit = v_deposit + v_unit_deposit;
    END LOOP;
    CLOSE cur_units;

    -- security deposit (government customers are exempt - rule BR-D1)
    IF v_cust_type <> 'GOVERNMENT' THEN
        IF v_deposit > 0 THEN
            INSERT INTO security_deposits (booking_id, required_amount, deposit_status)
            VALUES (p_booking_id, v_deposit, 'PENDING');
        END IF;
    END IF;

    COMMIT;
    DROP TEMPORARY TABLE IF EXISTS tmp_requested_units;

    SELECT b.booking_id, b.booking_status, b.start_date, b.expected_return_date,
           fn_rental_days(b.start_date, b.expected_return_date) AS rental_days,
           v_unit_count                                        AS units_booked,
           fn_booking_rental_charge(b.booking_id)              AS rental_charge,
           COALESCE(sd.required_amount, 0)                     AS deposit_required
    FROM bookings b
    LEFT JOIN security_deposits sd ON sd.booking_id = b.booking_id
    WHERE b.booking_id = p_booking_id;
END$$
```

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
CREATE PROCEDURE sp_start_rental(IN p_booking_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    START TRANSACTION;
    SELECT booking_status INTO v_status FROM bookings WHERE booking_id = p_booking_id FOR UPDATE;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    END IF;
    UPDATE bookings SET booking_status = 'ACTIVE' WHERE booking_id = p_booking_id;
    COMMIT;

    SELECT booking_id, booking_status, start_date, expected_return_date
    FROM bookings WHERE booking_id = p_booking_id;
END$$
```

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

### Triggers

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
