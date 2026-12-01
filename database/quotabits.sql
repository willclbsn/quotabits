-- =========================================================================================
-- Database creation script, with sample data and users.
-- Author: William Corrêa Lucas (2026)
-- =========================================================================================

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS quotabits;
CREATE DATABASE quotabits
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE quotabits;

DROP TABLE IF EXISTS invoice_version_line;
DROP TABLE IF EXISTS invoice_version;
DROP TABLE IF EXISTS invoice_line;
DROP TABLE IF EXISTS invoice;
DROP TABLE IF EXISTS quotation_version_line;
DROP TABLE IF EXISTS quotation_version;
DROP TABLE IF EXISTS quotation_line;
DROP TABLE IF EXISTS quotation_section;
DROP TABLE IF EXISTS quotation;
DROP TABLE IF EXISTS customer_order;
DROP TABLE IF EXISTS price_record;
DROP TABLE IF EXISTS customer_description_mapping;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS supplier;
DROP TABLE IF EXISTS customer_contact;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS user_panel_currency;
DROP TABLE IF EXISTS user_permission;
DROP TABLE IF EXISTS module;
DROP TABLE IF EXISTS app_user;
DROP TABLE IF EXISTS company;
DROP TABLE IF EXISTS currency;

CREATE TABLE currency (
  code   CHAR(3)     NOT NULL,
  name   VARCHAR(40) NOT NULL,
  symbol VARCHAR(5)  NOT NULL,
  CONSTRAINT pk_currency PRIMARY KEY (code)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE company (
  id                  INT          NOT NULL AUTO_INCREMENT,
  name                VARCHAR(150) NOT NULL,
  registration_number VARCHAR(20)  NULL,
  base_currency       CHAR(3)      NOT NULL,
  min_margin          DECIMAL(5,2) NOT NULL DEFAULT 0,
  document_language   CHAR(2)      NOT NULL DEFAULT 'en',
  plan                VARCHAR(30)  NOT NULL,
  subscription_status VARCHAR(15)  NOT NULL,
  created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_company PRIMARY KEY (id),
  CONSTRAINT uq_company_registration_number UNIQUE (registration_number),
  CONSTRAINT fk_company_base_currency FOREIGN KEY (base_currency)
    REFERENCES currency (code) ON DELETE RESTRICT,
  CONSTRAINT ck_company_min_margin CHECK (min_margin >= 0 AND min_margin < 100),
  CONSTRAINT ck_company_document_language CHECK (document_language IN ('pt', 'en')),
  CONSTRAINT ck_company_subscription_status
    CHECK (subscription_status IN ('active', 'suspended', 'cancelled'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE app_user (
  id            INT          NOT NULL AUTO_INCREMENT,
  company_id    INT          NOT NULL,
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(150) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          VARCHAR(15)  NOT NULL,
  active        BOOLEAN      NOT NULL DEFAULT TRUE,
  unique_owner  TINYINT GENERATED ALWAYS AS
                (CASE WHEN role = 'owner' THEN 1 END) STORED NULL,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_app_user PRIMARY KEY (id),
  CONSTRAINT uq_app_user_owner UNIQUE (company_id, unique_owner),
  CONSTRAINT uq_app_user_email UNIQUE (email),
  CONSTRAINT fk_app_user_company FOREIGN KEY (company_id)
    REFERENCES company (id) ON DELETE RESTRICT,
  CONSTRAINT ck_app_user_role CHECK (role IN ('owner', 'admin', 'standard'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE module (
  id   INT         NOT NULL AUTO_INCREMENT,
  name VARCHAR(50) NOT NULL,
  CONSTRAINT pk_module PRIMARY KEY (id),
  CONSTRAINT uq_module_name UNIQUE (name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE user_permission (
  user_id   INT NOT NULL,
  module_id INT NOT NULL,
  CONSTRAINT pk_user_permission PRIMARY KEY (user_id, module_id),
  CONSTRAINT fk_user_permission_user FOREIGN KEY (user_id)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT fk_user_permission_module FOREIGN KEY (module_id)
    REFERENCES module (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE user_panel_currency (
  currency_code CHAR(3) NOT NULL,
  user_id       INT     NOT NULL,
  CONSTRAINT pk_user_panel_currency PRIMARY KEY (currency_code, user_id),
  CONSTRAINT fk_user_panel_currency_user FOREIGN KEY (user_id)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT fk_user_panel_currency_currency FOREIGN KEY (currency_code)
    REFERENCES currency (code) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE customer (
  id         INT          NOT NULL AUTO_INCREMENT,
  company_id INT          NOT NULL,
  name       VARCHAR(150) NOT NULL,
  type       VARCHAR(30)  NULL,
  active     BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_customer PRIMARY KEY (id),
  CONSTRAINT fk_customer_company FOREIGN KEY (company_id)
    REFERENCES company (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE customer_contact (
  id          INT          NOT NULL AUTO_INCREMENT,
  customer_id INT          NOT NULL,
  name        VARCHAR(100) NOT NULL,
  job_title   VARCHAR(50)  NULL,
  email       VARCHAR(150) NULL,
  phone       VARCHAR(30)  NULL,
  CONSTRAINT pk_customer_contact PRIMARY KEY (id),
  CONSTRAINT fk_customer_contact_customer FOREIGN KEY (customer_id)
    REFERENCES customer (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE supplier (
  id         INT          NOT NULL AUTO_INCREMENT,
  company_id INT          NOT NULL,
  name       VARCHAR(150) NOT NULL,
  email      VARCHAR(150) NULL,
  phone      VARCHAR(30)  NULL,
  active     BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_supplier PRIMARY KEY (id),
  CONSTRAINT fk_supplier_company FOREIGN KEY (company_id)
    REFERENCES company (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE product (
  id           INT          NOT NULL AUTO_INCREMENT,
  company_id   INT          NOT NULL,
  code         VARCHAR(30)  NOT NULL,
  description  VARCHAR(200) NOT NULL,
  default_unit VARCHAR(20)  NULL,
  active       BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_product PRIMARY KEY (id),
  CONSTRAINT uq_product_code UNIQUE (company_id, code),
  CONSTRAINT fk_product_company FOREIGN KEY (company_id)
    REFERENCES company (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE customer_description_mapping (
  id                   INT          NOT NULL AUTO_INCREMENT,
  customer_id          INT          NOT NULL,
  customer_description VARCHAR(255) NOT NULL,
  product_id           INT          NOT NULL,
  CONSTRAINT pk_customer_description_mapping PRIMARY KEY (id),
  CONSTRAINT uq_mapping_description UNIQUE (customer_id, customer_description),
  CONSTRAINT fk_customer_description_mapping_customer FOREIGN KEY (customer_id)
    REFERENCES customer (id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_description_mapping_product FOREIGN KEY (product_id)
    REFERENCES product (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE price_record (
  id          INT           NOT NULL AUTO_INCREMENT,
  product_id  INT           NOT NULL,
  supplier_id INT           NOT NULL,
  price       DECIMAL(12,4) NOT NULL,
  source      VARCHAR(15)   NOT NULL,
  recorded_by INT           NOT NULL,
  recorded_at DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_price_record PRIMARY KEY (id),
  CONSTRAINT fk_price_record_product FOREIGN KEY (product_id)
    REFERENCES product (id) ON DELETE RESTRICT,
  CONSTRAINT fk_price_record_supplier FOREIGN KEY (supplier_id)
    REFERENCES supplier (id) ON DELETE RESTRICT,
  CONSTRAINT fk_price_record_recorded_by FOREIGN KEY (recorded_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT ck_price_record_price CHECK (price >= 0),
  CONSTRAINT ck_price_record_source CHECK (source IN ('manual', 'imported', 'quotation'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE customer_order (
  id                INT          NOT NULL AUTO_INCREMENT,
  customer_id       INT          NOT NULL,
  port              VARCHAR(100) NOT NULL,
  delivery_deadline DATE         NULL,
  status            VARCHAR(15)  NOT NULL DEFAULT 'open',
  created_by        INT          NOT NULL,
  created_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_by        INT          NULL,
  updated_at        DATETIME     NULL,
  CONSTRAINT pk_customer_order PRIMARY KEY (id),
  CONSTRAINT fk_customer_order_customer FOREIGN KEY (customer_id)
    REFERENCES customer (id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_order_created_by FOREIGN KEY (created_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_order_updated_by FOREIGN KEY (updated_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT ck_customer_order_status CHECK (status IN ('open', 'fulfilled', 'cancelled'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE quotation (
  id                 INT           NOT NULL AUTO_INCREMENT,
  order_id           INT           NOT NULL,
  source             VARCHAR(20)   NOT NULL,
  customer_reference VARCHAR(50)   NULL,
  currency_code      CHAR(3)       NOT NULL,
  margin             DECIMAL(5,2)  NULL,
  exchange_rate      DECIMAL(12,6) NULL,
  issue_date         DATE          NULL,
  valid_until        DATE          NULL,
  status             VARCHAR(15)   NOT NULL DEFAULT 'draft',
  created_by         INT           NOT NULL,
  created_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_by         INT           NULL,
  updated_at         DATETIME      NULL,
  CONSTRAINT pk_quotation PRIMARY KEY (id),
  CONSTRAINT fk_quotation_order FOREIGN KEY (order_id)
    REFERENCES customer_order (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_currency FOREIGN KEY (currency_code)
    REFERENCES currency (code) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_created_by FOREIGN KEY (created_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_updated_by FOREIGN KEY (updated_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT ck_quotation_source CHECK (source IN ('customer_request', 'own_list')),
  CONSTRAINT ck_quotation_margin CHECK (margin >= 0 AND margin < 100),
  CONSTRAINT ck_quotation_exchange_rate CHECK (exchange_rate > 0),
  CONSTRAINT ck_quotation_valid_until CHECK (valid_until >= issue_date),
  CONSTRAINT ck_quotation_status
    CHECK (status IN ('draft', 'sent', 'expired', 'confirmed', 'cancelled')),
  CONSTRAINT ck_quotation_sent CHECK (
    status IN ('draft', 'cancelled')
    OR (issue_date IS NOT NULL AND valid_until IS NOT NULL
        AND margin IS NOT NULL AND exchange_rate IS NOT NULL))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE quotation_section (
  id           INT         NOT NULL AUTO_INCREMENT,
  quotation_id INT         NOT NULL,
  name         VARCHAR(60) NOT NULL,
  sort_order   SMALLINT    NOT NULL,
  CONSTRAINT pk_quotation_section PRIMARY KEY (id),
  CONSTRAINT uq_quotation_section_sort_order UNIQUE (quotation_id, sort_order),
  CONSTRAINT fk_quotation_section_quotation FOREIGN KEY (quotation_id)
    REFERENCES quotation (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE quotation_line (
  id                   INT           NOT NULL AUTO_INCREMENT,
  quotation_id         INT           NOT NULL,
  section_id           INT           NULL,
  sort_order           SMALLINT      NOT NULL,
  customer_code        VARCHAR(30)   NULL,
  original_description VARCHAR(255)  NOT NULL,
  customer_remarks     VARCHAR(255)  NULL,
  company_remarks      VARCHAR(255)  NULL,
  product_id           INT           NULL,
  quantity             DECIMAL(12,3) NOT NULL,
  unit                 VARCHAR(20)   NOT NULL,
  supplier_id          INT           NULL,
  unit_cost            DECIMAL(12,4) NULL,
  manual_price         DECIMAL(12,2) NULL,
  stock                DECIMAL(12,3) NULL,
  CONSTRAINT pk_quotation_line PRIMARY KEY (id),
  CONSTRAINT fk_quotation_line_quotation FOREIGN KEY (quotation_id)
    REFERENCES quotation (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_line_section FOREIGN KEY (section_id)
    REFERENCES quotation_section (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_line_product FOREIGN KEY (product_id)
    REFERENCES product (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_line_supplier FOREIGN KEY (supplier_id)
    REFERENCES supplier (id) ON DELETE RESTRICT,
  CONSTRAINT ck_quotation_line_quantity CHECK (quantity >= 0),
  CONSTRAINT ck_quotation_line_unit_cost CHECK (unit_cost >= 0),
  CONSTRAINT ck_quotation_line_manual_price CHECK (manual_price >= 0),
  CONSTRAINT ck_quotation_line_stock CHECK (stock >= 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE quotation_version (
  id             INT           NOT NULL AUTO_INCREMENT,
  quotation_id   INT           NOT NULL,
  version_number SMALLINT      NOT NULL,
  event          VARCHAR(20)   NOT NULL,
  status         VARCHAR(15)   NOT NULL,
  valid_until    DATE          NULL,
  margin         DECIMAL(5,2)  NULL,
  exchange_rate  DECIMAL(12,6) NULL,
  recorded_by    INT           NOT NULL,
  recorded_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_quotation_version PRIMARY KEY (id),
  CONSTRAINT uq_quotation_version_number UNIQUE (quotation_id, version_number),
  CONSTRAINT fk_quotation_version_quotation FOREIGN KEY (quotation_id)
    REFERENCES quotation (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_version_recorded_by FOREIGN KEY (recorded_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT ck_quotation_version_event CHECK (event IN (
    'created', 'sent', 'extended', 'confirmed', 'merged', 'split', 'cancelled'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE quotation_version_line (
  id                   INT           NOT NULL AUTO_INCREMENT,
  quotation_version_id INT           NOT NULL,
  section_name         VARCHAR(60)   NULL,
  original_description VARCHAR(255)  NOT NULL,
  customer_remarks     VARCHAR(255)  NULL,
  company_remarks      VARCHAR(255)  NULL,
  supplier_id          INT           NULL,
  product_id           INT           NULL,
  quantity             DECIMAL(12,3) NOT NULL,
  unit                 VARCHAR(20)   NOT NULL,
  unit_cost            DECIMAL(12,4) NULL,
  sale_price           DECIMAL(12,2) NULL,
  manually_adjusted    BOOLEAN       NOT NULL,
  CONSTRAINT pk_quotation_version_line PRIMARY KEY (id),
  CONSTRAINT fk_quotation_version_line_quotation_version FOREIGN KEY (quotation_version_id)
    REFERENCES quotation_version (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_version_line_product FOREIGN KEY (product_id)
    REFERENCES product (id) ON DELETE RESTRICT,
  CONSTRAINT fk_quotation_version_line_supplier FOREIGN KEY (supplier_id)
    REFERENCES supplier (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE invoice (
  id                 INT         NOT NULL AUTO_INCREMENT,
  order_id           INT         NOT NULL,
  type               VARCHAR(25) NOT NULL,
  customer_reference VARCHAR(50) NULL,
  currency_code      CHAR(3)     NOT NULL,
  issue_date         DATE        NOT NULL,
  delivered_at       DATETIME    NULL,
  created_by         INT         NOT NULL,
  created_at         DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_invoice PRIMARY KEY (id),
  CONSTRAINT fk_invoice_order FOREIGN KEY (order_id)
    REFERENCES customer_order (id) ON DELETE RESTRICT,
  CONSTRAINT fk_invoice_currency FOREIGN KEY (currency_code)
    REFERENCES currency (code) ON DELETE RESTRICT,
  CONSTRAINT fk_invoice_created_by FOREIGN KEY (created_by)
    REFERENCES app_user (id) ON DELETE RESTRICT,
  CONSTRAINT ck_invoice_type CHECK (type IN ('goods', 'operating_costs'))
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE invoice_line (
  id                INT           NOT NULL AUTO_INCREMENT,
  invoice_id        INT           NOT NULL,
  quotation_line_id INT           NULL,
  sort_order        SMALLINT      NOT NULL,
  description       VARCHAR(255)  NOT NULL,
  quantity          DECIMAL(12,3) NOT NULL,
  unit              VARCHAR(20)   NOT NULL,
  unit_price        DECIMAL(12,2) NOT NULL,
  CONSTRAINT pk_invoice_line PRIMARY KEY (id),
  CONSTRAINT fk_invoice_line_invoice FOREIGN KEY (invoice_id)
    REFERENCES invoice (id) ON DELETE RESTRICT,
  CONSTRAINT fk_invoice_line_quotation_line FOREIGN KEY (quotation_line_id)
    REFERENCES quotation_line (id) ON DELETE RESTRICT,
  CONSTRAINT ck_invoice_line_quantity CHECK (quantity >= 0),
  CONSTRAINT ck_invoice_line_unit_price CHECK (unit_price >= 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE invoice_version (
  id             INT      NOT NULL AUTO_INCREMENT,
  invoice_id     INT      NOT NULL,
  version_number SMALLINT NOT NULL,
  delivered_at   DATETIME NULL,
  recorded_by    INT      NOT NULL,
  recorded_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_invoice_version PRIMARY KEY (id),
  CONSTRAINT uq_invoice_version_number UNIQUE (invoice_id, version_number),
  CONSTRAINT fk_invoice_version_invoice FOREIGN KEY (invoice_id)
    REFERENCES invoice (id) ON DELETE RESTRICT,
  CONSTRAINT fk_invoice_version_recorded_by FOREIGN KEY (recorded_by)
    REFERENCES app_user (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE invoice_version_line (
  id                 INT           NOT NULL AUTO_INCREMENT,
  invoice_version_id INT           NOT NULL,
  description        VARCHAR(255)  NOT NULL,
  quantity           DECIMAL(12,3) NOT NULL,
  unit               VARCHAR(20)   NOT NULL,
  unit_price         DECIMAL(12,2) NOT NULL,
  CONSTRAINT pk_invoice_version_line PRIMARY KEY (id),
  CONSTRAINT fk_invoice_version_line_invoice_version FOREIGN KEY (invoice_version_id)
    REFERENCES invoice_version (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE INDEX idx_price_record_product_supplier_date
  ON price_record (product_id, supplier_id, recorded_at);

DROP VIEW IF EXISTS v_line_pricing;
CREATE VIEW v_line_pricing AS
WITH base AS (
  SELECT l.id AS line_id, l.quotation_id, l.sort_order, l.original_description, l.quantity,
         l.unit, q.currency_code, q.margin, q.exchange_rate, co.min_margin,
         l.unit_cost, l.manual_price,
         ROUND(l.unit_cost / (1 - q.margin / 100) / q.exchange_rate, 2)
           AS calculated_price
  FROM quotation_line l
  JOIN quotation q      ON q.id = l.quotation_id
  JOIN customer_order o ON o.id = q.order_id
  JOIN customer c       ON c.id = o.customer_id
  JOIN company co       ON co.id = c.company_id
),
priced AS (
  SELECT base.*, COALESCE(manual_price, calculated_price) AS sale_price
  FROM base
),
result AS (
  SELECT priced.*,
         ROUND(sale_price * quantity, 2) AS line_total,
         ROUND((sale_price * exchange_rate - unit_cost)
               / NULLIF(sale_price * exchange_rate, 0) * 100, 2) AS resulting_margin
  FROM priced
)
SELECT line_id, quotation_id, sort_order, original_description, quantity, unit,
       currency_code, unit_cost, calculated_price, sale_price,
       (manual_price IS NOT NULL) AS adjusted,
       line_total, resulting_margin,
       CASE
         WHEN sale_price * exchange_rate < unit_cost THEN 'below cost'
         WHEN resulting_margin < min_margin THEN 'margin below minimum'
       END AS alert
FROM result;

START TRANSACTION;

INSERT INTO currency (code, name, symbol) VALUES
  ('BRL', 'Brazilian real', 'R$'),
  ('USD', 'United States dollar', 'US$'),
  ('EUR', 'Euro', '€');

INSERT INTO module (id, name) VALUES
  (1, 'Companies and users'), (2, 'Master data'), (3, 'Price history'),
  (4, 'Quotations'), (5, 'Orders'), (6, 'Supplier price requests'),
  (7, 'Pricing'), (8, 'Validity and versions'), (9, 'Customer exchange file'),
  (10, 'Purchase list'), (11, 'Invoices'), (12, 'Exchange rate panel');

INSERT INTO company (id, name, base_currency, min_margin, document_language, plan,
                     subscription_status) VALUES
  (1, 'Âncora Sul Suprimentos Marítimos Ltda.', 'BRL', 15.00, 'en', 'Professional',
   'active'),
  (2, 'Porto Norte Ship Supply Ltda.', 'BRL', 12.00, 'en', 'Essential', 'active');

INSERT INTO app_user (id, company_id, name, email, password_hash, role) VALUES
  (1, 1, 'Ana Souza', 'ana.souza@ancorasul.example',
   '$2b$12$i3Xj8W1gvVf.0hPCArdVEuZKOrgzdCR3Ub24wrOUElFgwgBxGS25C', 'owner'),
  (2, 1, 'Bruno Lima', 'bruno.lima@ancorasul.example',
   '$2b$12$rnumrOkO3Y.mZNUgKBMm6eJrV8W/YGxLohz0mge6z1bVeV3h5/1au', 'admin'),
  (3, 1, 'Carla Dias', 'carla.dias@ancorasul.example',
   '$2b$12$N3c8gMIUZmJpc91XNEOANOlLA7chz8dpmnRmFdkiQY/msGXbWCW6C', 'standard'),
  (4, 2, 'Diego Rocha', 'diego.rocha@portonorte.example',
   '$2b$12$QCsACA5c39zKek6N9UMEreewQlYPjgP.7ZSE94fKDUmryukgSdBjW', 'owner');

INSERT INTO user_permission (user_id, module_id) VALUES
  (3, 2), (3, 3), (3, 4), (3, 5), (3, 7), (3, 10), (3, 11);

INSERT INTO user_panel_currency (currency_code, user_id) VALUES
  ('USD', 1), ('EUR', 1), ('USD', 2), ('EUR', 2),
  ('USD', 3), ('EUR', 3), ('USD', 4), ('EUR', 4);

INSERT INTO customer (id, company_id, name, type) VALUES
  (1, 1, 'MV Aurora Austral', 'vessel'),
  (2, 1, 'MV Cabo Polônio', 'vessel'),
  (3, 2, 'MV Estrela do Norte', 'vessel');

INSERT INTO customer_contact (id, customer_id, name, job_title, email) VALUES
  (1, 1, 'Marco Antunes', 'master', 'master.aurora@shipmail.example'),
  (2, 1, 'Rui Prates', 'chief cook', NULL),
  (3, 2, 'Lena Ortiz', 'chief mate', 'chiefmate.cabopolonio@shipmail.example');

INSERT INTO supplier (id, company_id, name, email) VALUES
  (1, 1, 'Hortifruti Cassino Ltda.', 'vendas@hortifruticassino.example'),
  (2, 1, 'Distribuidora Litoral Sul Ltda.', 'cotacoes@litoralsul.example'),
  (3, 1, 'Comercial Barra Limpeza Ltda.', NULL),
  (4, 2, 'Atacado Porto Norte Ltda.', NULL);

INSERT INTO product (id, company_id, code, description, default_unit) VALUES
  (1, 1, 'PRV-0001', 'Black beans, 1 kg pack', 'kg'),
  (2, 1, 'PRV-0002', 'Roasted ground coffee, 250 g pack', 'pkt'),
  (3, 1, 'PRV-0003', 'Soybean oil, 900 ml bottle', 'ea'),
  (4, 1, 'PRV-0004', 'Spaghetti, 1 kg pack', 'pkt'),
  (5, 1, 'CAB-0001', 'Washing powder, 1 kg box', 'box'),
  (6, 1, 'PRV-0005', 'White rice type 1, 5 kg pack', 'pkt'),
  (7, 1, 'PRV-0006', 'Still mineral water, 1.5 l bottle', 'ea'),
  (8, 2, 'PRV-0001', 'Carioca beans, 1 kg pack', 'kg');

INSERT INTO customer_description_mapping (id, customer_id, customer_description,
                                          product_id) VALUES
  (1, 1, 'BLACK BEANS 1KG', 1),
  (2, 1, 'COFFEE GROUND 250G', 2);

INSERT INTO price_record (id, product_id, supplier_id, price, source, recorded_by,
                          recorded_at) VALUES
  (1, 1, 1, 7.5000, 'manual', 2, '2026-10-05 09:12:00'),
  (2, 2, 2, 10.5000, 'imported', 3, '2026-10-12 10:05:00'),
  (3, 1, 2, 8.4000, 'manual', 2, '2026-11-10 14:30:00'),
  (4, 1, 1, 8.0000, 'imported', 3, '2026-11-20 08:40:00'),
  (5, 3, 2, 8.0000, 'imported', 3, '2026-11-20 08:45:00'),
  (6, 4, 2, 8.0000, 'imported', 3, '2026-11-20 08:45:00'),
  (7, 6, 2, 24.9000, 'imported', 3, '2026-11-20 08:45:00'),
  (8, 7, 2, 2.1000, 'imported', 3, '2026-11-20 08:45:00'),
  (9, 5, 3, 8.0000, 'manual', 3, '2026-11-21 16:20:00'),
  (10, 2, 2, 9.9900, 'quotation', 3, '2026-11-24 11:00:00');

INSERT INTO customer_order (id, customer_id, port, delivery_deadline, status, created_by,
                            created_at, updated_by, updated_at) VALUES
  (1, 1, 'Rio Grande (RS)', '2026-11-28', 'open', 3, '2026-11-23 09:00:00', NULL, NULL),
  (2, 2, 'Rio Grande (RS)', NULL, 'fulfilled', 3, '2026-11-21 10:00:00',
   3, '2026-11-23 15:40:00');

INSERT INTO quotation (id, order_id, source, customer_reference, currency_code, margin,
                       exchange_rate, issue_date, valid_until, status, created_by,
                       created_at, updated_by, updated_at) VALUES
  (1, 1, 'customer_request', 'REQ-2611-01', 'USD', 20.00, 5.000000, '2026-11-24',
   '2026-11-27', 'confirmed', 3, '2026-11-23 09:10:00', 3, '2026-11-25 10:15:00'),
  (2, 1, 'customer_request', 'REQ-2611-02', 'USD', NULL, NULL, NULL, NULL,
   'draft', 3, '2026-11-26 14:00:00', NULL, NULL),
  (3, 2, 'own_list', NULL, 'BRL', 25.00, 1.000000, '2026-11-21', '2026-11-24',
   'confirmed', 3, '2026-11-21 10:05:00', 3, '2026-11-22 09:30:00'),
  (4, 2, 'customer_request', 'CP-118', 'BRL', 25.00, 1.000000, '2026-11-21', '2026-11-24',
   'sent', 3, '2026-11-21 11:00:00', 3, '2026-11-21 16:30:00');

INSERT INTO quotation_section (id, quotation_id, name, sort_order) VALUES
  (1, 1, 'Provisions', 1),
  (2, 1, 'Cabin stores', 2);

INSERT INTO quotation_line (id, quotation_id, section_id, sort_order, customer_code,
                            original_description, customer_remarks, company_remarks,
                            product_id, quantity, unit, supplier_id, unit_cost,
                            manual_price, stock)
VALUES
  (1, 1, 1, 1, NULL, 'BLACK BEANS 1KG', NULL, NULL, 1, 10, 'kg', 1, 8.0000, NULL, 4),
  (2, 1, 1, 2, NULL, 'COFFEE GROUND 250G', NULL, NULL, 2, 3, 'pkt', 2, 9.9900, NULL, NULL),
  (3, 1, 1, 3, NULL, 'SOYBEAN OIL 900ML', NULL, NULL, 3, 5, 'ea', 2, 8.0000, 1.90, NULL),
  (4, 1, 1, 4, NULL, 'SPAGHETTI 1KG', 'Any brand', NULL, 4, 5, 'pkt', 2, 8.0000, 1.80,
   NULL),
  (5, 1, 2, 5, NULL, 'WASHING POWDER 1KG', NULL, '1 kg box only', 5, 2, 'box', 3, 8.0000,
   1.50, 2),
  (6, 2, NULL, 1, NULL, 'RICE 5KG', NULL, NULL, 6, 2, 'pkt', NULL, NULL, NULL, NULL),
  (7, 2, NULL, 2, NULL, 'TOMATO SAUCE 340G', 'Glass jar', NULL, NULL, 12, 'ea', NULL, NULL,
   NULL, NULL),
  (8, 2, NULL, 3, NULL, 'BLACK BEANS 1KG', NULL, NULL, 1, 8, 'kg', NULL, NULL, NULL, NULL),
  (9, 3, NULL, 1, 'PRV-0005', 'White rice type 1, 5 kg pack', NULL, NULL, 6, 4, 'pkt', 2,
   24.9000, NULL, NULL),
  (10, 3, NULL, 2, 'PRV-0001', 'Black beans, 1 kg pack', NULL, NULL, 1, 6, 'kg', 1, 8.0000,
   NULL, NULL),
  (11, 4, NULL, 1, NULL, 'MINERAL WATER 1.5L', NULL, NULL, 7, 24, 'ea', 2, 2.1000, NULL,
   NULL);

INSERT INTO quotation_version (id, quotation_id, version_number, event, status,
                               valid_until, margin, exchange_rate, recorded_by,
                               recorded_at) VALUES
  (1, 1, 1, 'created', 'draft', NULL, NULL, NULL, 3, '2026-11-23 09:10:00'),
  (2, 1, 2, 'sent', 'sent', '2026-11-27', 20.00, 5.000000, 3, '2026-11-24 11:30:00'),
  (3, 1, 3, 'confirmed', 'confirmed', '2026-11-27', 20.00, 5.000000, 3,
   '2026-11-25 10:15:00'),
  (4, 2, 1, 'created', 'draft', NULL, NULL, NULL, 3, '2026-11-26 14:00:00'),
  (5, 3, 1, 'created', 'draft', NULL, NULL, NULL, 3, '2026-11-21 10:05:00'),
  (6, 3, 2, 'sent', 'sent', '2026-11-24', 25.00, 1.000000, 3, '2026-11-21 16:00:00'),
  (7, 3, 3, 'confirmed', 'confirmed', '2026-11-24', 25.00, 1.000000, 3,
   '2026-11-22 09:30:00'),
  (8, 4, 1, 'created', 'draft', NULL, NULL, NULL, 3, '2026-11-21 11:00:00'),
  (9, 4, 2, 'sent', 'sent', '2026-11-24', 25.00, 1.000000, 3, '2026-11-21 16:30:00');

INSERT INTO quotation_version_line (quotation_version_id, section_name,
                                    original_description, customer_remarks,
                                    company_remarks, supplier_id, product_id, quantity,
                                    unit, unit_cost, sale_price, manually_adjusted)
SELECT v.id, qs.name, l.original_description, l.customer_remarks, NULL, NULL, l.product_id,
       l.quantity, l.unit, NULL, NULL, FALSE
FROM quotation_version v
JOIN quotation_line l ON l.quotation_id = v.quotation_id
LEFT JOIN quotation_section qs ON qs.id = l.section_id
WHERE v.event = 'created'
ORDER BY v.id, l.sort_order;

INSERT INTO quotation_version_line (quotation_version_id, section_name,
                                    original_description, customer_remarks,
                                    company_remarks, supplier_id, product_id, quantity,
                                    unit, unit_cost, sale_price, manually_adjusted)
SELECT v.id, qs.name, l.original_description, l.customer_remarks, l.company_remarks,
       l.supplier_id, l.product_id, l.quantity, l.unit, l.unit_cost,
       p.sale_price, p.adjusted
FROM quotation_version v
JOIN quotation_line l ON l.quotation_id = v.quotation_id
LEFT JOIN quotation_section qs ON qs.id = l.section_id
JOIN v_line_pricing p ON p.line_id = l.id
WHERE v.event IN ('sent', 'confirmed')
ORDER BY v.id, l.sort_order;

INSERT INTO invoice (id, order_id, type, customer_reference, currency_code, issue_date,
                     delivered_at, created_by, created_at) VALUES
  (1, 1, 'goods', 'REQ-2611-01', 'USD', '2026-11-26', NULL, 3, '2026-11-26 09:00:00'),
  (2, 1, 'operating_costs', 'REQ-2611-01', 'USD', '2026-11-26', NULL, 3,
   '2026-11-26 09:20:00'),
  (3, 2, 'goods', NULL, 'BRL', '2026-11-22', '2026-11-23 15:40:00', 3,
   '2026-11-22 11:00:00');

INSERT INTO invoice_line (invoice_id, quotation_line_id, sort_order, description, quantity,
                          unit, unit_price)
SELECT CASE p.quotation_id WHEN 1 THEN 1 ELSE 3 END, p.line_id, p.sort_order,
       p.original_description, p.quantity, p.unit, p.sale_price
FROM v_line_pricing p
WHERE p.quotation_id IN (1, 3)
ORDER BY p.quotation_id, p.sort_order;

INSERT INTO invoice_line (invoice_id, quotation_line_id, sort_order, description, quantity,
                          unit, unit_price) VALUES
  (2, NULL, 1, 'Launch hire to vessel', 1, 'ea', 60.00),
  (2, NULL, 2, 'Night delivery fee (waived)', 1, 'ea', 0.00);

INSERT INTO invoice_version (id, invoice_id, version_number, delivered_at, recorded_by,
                             recorded_at) VALUES
  (1, 1, 1, NULL, 3, '2026-11-26 09:00:00'),
  (2, 2, 1, NULL, 3, '2026-11-26 09:20:00'),
  (3, 3, 1, NULL, 3, '2026-11-22 11:00:00'),
  (4, 3, 2, '2026-11-23 15:40:00', 3, '2026-11-23 15:40:00');

INSERT INTO invoice_version_line (invoice_version_id, description, quantity, unit,
                                  unit_price)
SELECT v.id, l.description, l.quantity, l.unit, l.unit_price
FROM invoice_version v
JOIN invoice_line l ON l.invoice_id = v.invoice_id
ORDER BY v.id, l.sort_order;

COMMIT;

DROP USER IF EXISTS 'quotabits_app'@'localhost';
CREATE USER 'quotabits_app'@'localhost' IDENTIFIED BY 'Change#This#Password1';

GRANT SELECT ON quotabits.* TO 'quotabits_app'@'localhost';

GRANT INSERT, UPDATE ON quotabits.company TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.app_user TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.customer TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.customer_contact TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.supplier TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.product TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.customer_description_mapping
  TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.customer_order TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.quotation TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE ON quotabits.invoice TO 'quotabits_app'@'localhost';

GRANT INSERT, DELETE ON quotabits.user_permission TO 'quotabits_app'@'localhost';
GRANT INSERT, DELETE ON quotabits.user_panel_currency TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE, DELETE ON quotabits.quotation_section TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE, DELETE ON quotabits.quotation_line TO 'quotabits_app'@'localhost';
GRANT INSERT, UPDATE, DELETE ON quotabits.invoice_line TO 'quotabits_app'@'localhost';

GRANT INSERT ON quotabits.price_record TO 'quotabits_app'@'localhost';
GRANT INSERT ON quotabits.quotation_version TO 'quotabits_app'@'localhost';
GRANT INSERT ON quotabits.quotation_version_line TO 'quotabits_app'@'localhost';
GRANT INSERT ON quotabits.invoice_version TO 'quotabits_app'@'localhost';
GRANT INSERT ON quotabits.invoice_version_line TO 'quotabits_app'@'localhost';

DROP USER IF EXISTS 'quotabits_backup'@'localhost';
CREATE USER 'quotabits_backup'@'localhost' IDENTIFIED BY 'Change#This#Password2';
GRANT SELECT, SHOW VIEW ON quotabits.* TO 'quotabits_backup'@'localhost';