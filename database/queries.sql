-- =========================================================================================
-- Author: William Corrêa Lucas (2026)
-- =========================================================================================

SET NAMES utf8mb4;
USE quotabits;

-- Query 1: sent quotations past their validity date
SELECT q.id, q.customer_reference, q.issue_date, q.valid_until, q.status
FROM quotation q
JOIN customer_order o ON o.id = q.order_id
JOIN customer c       ON c.id = o.customer_id
WHERE c.company_id = 1
  AND q.status = 'sent'
  AND q.valid_until < CURRENT_DATE;

-- Query 2: price history of product PRV-0001, by supplier
SELECT s.name AS supplier, r.price, r.source, u.name AS recorded_by, r.recorded_at
FROM price_record r
JOIN product p  ON p.id = r.product_id
JOIN supplier s ON s.id = r.supplier_id
JOIN app_user u ON u.id = r.recorded_by
WHERE p.company_id = 1
  AND p.code = 'PRV-0001'
ORDER BY s.name, r.recorded_at;

-- Query 3: latest price per supplier for the lines of quotation 2
SELECT l.sort_order, l.original_description, s.name AS supplier, r.price AS latest_price,
       r.recorded_at
FROM quotation_line l
JOIN price_record r ON r.product_id = l.product_id
JOIN supplier s     ON s.id = r.supplier_id
WHERE l.quotation_id = 2
  AND s.company_id = 1
  AND r.recorded_at = (SELECT MAX(r2.recorded_at)
                       FROM price_record r2
                       WHERE r2.product_id = r.product_id
                         AND r2.supplier_id = r.supplier_id)
ORDER BY l.sort_order, r.price;

-- Query 4: sales per customer and currency in November 2026
SELECT c.name AS customer, i.currency_code AS currency, COUNT(DISTINCT i.id) AS invoices,
       SUM(ROUND(il.quantity * il.unit_price, 2)) AS total_sales
FROM invoice i
JOIN invoice_line il  ON il.invoice_id = i.id
JOIN customer_order o ON o.id = i.order_id
JOIN customer c       ON c.id = o.customer_id
WHERE c.company_id = 1
  AND i.issue_date BETWEEN '2026-11-01' AND '2026-11-30'
GROUP BY c.name, i.currency_code
ORDER BY c.name;

-- Query 5: purchase list of order 1, from confirmed quotations only
SELECT s.name AS supplier, p.code,
       SUM(l.quantity) AS requested,
       SUM(COALESCE(l.stock, 0)) AS stock,
       SUM(GREATEST(l.quantity - COALESCE(l.stock, 0), 0)) AS to_buy,
       CASE WHEN SUM(GREATEST(l.quantity - COALESCE(l.stock, 0), 0)) = 0
            THEN 'no purchase needed' END AS note
FROM quotation_line l
JOIN quotation q ON q.id = l.quotation_id
JOIN product p   ON p.id = l.product_id
JOIN supplier s  ON s.id = l.supplier_id
WHERE q.order_id = 1
  AND q.status = 'confirmed'
GROUP BY s.name, p.code
ORDER BY s.name, p.code;

-- Query 6: line pricing and total of quotation 1
SELECT sort_order, unit_cost, quantity, sale_price, adjusted, line_total,
       resulting_margin, alert
FROM v_line_pricing
WHERE quotation_id = 1
ORDER BY sort_order;

SELECT quotation_id, SUM(line_total) AS quotation_total
FROM v_line_pricing
WHERE quotation_id = 1
GROUP BY quotation_id;