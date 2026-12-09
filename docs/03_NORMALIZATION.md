# Functional Dependencies and Normalization

This section starts from the paper rental slip the company used before the database (an unnormalised relation). It identifies the functional dependencies, computes attribute closures to find the keys, and decomposes the relation step by step into 1NF, 2NF, 3NF and BCNF. Every decomposition is checked for **lossless join** and **dependency preservation**. The SQL evidence on the real data is in [`sql/15_normalization_demo.sql`](../sql/15_normalization_demo.sql).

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

**Counter-example: a lossy decomposition (query N4).** Split `booking_items(booking_id, equipment_id, agreed_daily_rate)` into L1(booking_id, agreed_daily_rate) and L2(equipment_id, agreed_daily_rate). The common attribute `agreed_daily_rate` is **not a key** of either part. Joining them back gives **96 rows instead of 47: 49 spurious tuples.** Example: booking 4 rented only unit 8 (a JCB at ₹5,500), but the join also pairs it with units 6, 7 and 30, which were rented at ₹5,500 in *other* bookings. The information "which machine went with which booking" is lost.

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
