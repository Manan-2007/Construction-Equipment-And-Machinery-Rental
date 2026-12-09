# Data Dictionary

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
