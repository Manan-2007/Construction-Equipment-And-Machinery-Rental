-- 7.5 CREATE TABLE, INSERT, RENAME, TRUNCATE, DROP FOREIGN KEY, DROP TABLE
USE construction_rental_db;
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
