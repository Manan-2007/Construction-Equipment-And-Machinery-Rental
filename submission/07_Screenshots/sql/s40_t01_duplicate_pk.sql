-- 9 T01: duplicate PRIMARY KEY (EXPECTED ERROR 1062)
USE construction_rental_db;
INSERT INTO depots (depot_id, depot_name, city, state, phone)
VALUES (1, 'Second Mohali Yard', 'Mohali', 'Punjab', '+917087099999');
