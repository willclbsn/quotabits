-- =========================================================================================
-- Author: William Corrêa Lucas (2026)
-- =========================================================================================

SET NAMES utf8mb4;
USE quotabits;
START TRANSACTION;

-- T1: margin must be below 100%
UPDATE quotation SET margin = 100 WHERE id = 1;

-- T2: validity date before the issue date
UPDATE quotation SET valid_until = '2026-11-20' WHERE id = 1;

-- T3: sent quotation without dates, margin and exchange rate
INSERT INTO quotation (order_id, source, currency_code, status, created_by)
VALUES (1, 'customer_request', 'USD', 'sent', 3);

-- T4: status outside the allowed list
UPDATE quotation SET status = 'approved' WHERE id = 1;

-- T5: second owner in the same company
INSERT INTO app_user (company_id, name, email, password_hash, role)
VALUES (1, 'Test', 'test@ancorasul.example', 'hash', 'owner');

-- T6: duplicate product code in the same company
INSERT INTO product (company_id, code, description) VALUES (1, 'PRV-0002', 'Test');

-- T7: same product code in another company (accepted)
INSERT INTO product (company_id, code, description) VALUES (2, 'PRV-0002', 'Accepted test');

-- T8: duplicate description for the same customer, ignoring case
INSERT INTO customer_description_mapping (customer_id, customer_description, product_id)
VALUES (1, 'black beans 1kg', 4);

-- T9: deleting a supplier that has history
DELETE FROM supplier WHERE id = 1;

-- T10: quotation for an order that does not exist
INSERT INTO quotation (order_id, source, currency_code, created_by)
VALUES (999, 'customer_request', 'USD', 3);

-- T11: negative quantity on an invoice line
INSERT INTO invoice_line (invoice_id, sort_order, description, quantity, unit, unit_price)
VALUES (2, 3, 'Test', -1, 'ea', 0);

ROLLBACK;