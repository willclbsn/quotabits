# Data model

22 tables in third normal form, normalized from the quotation spreadsheet used at a ship chandler and extended with the business rules. The schema is in [quotabits.sql](../database/quotabits.sql).

## Design decisions

- Lowercase snake_case names, with tables in the singular.
- Surrogate `id` keys; `currency` uses its ISO 4217 code, and associative tables use their two foreign keys.
- Business identifiers, such as the product code within a company, are unique through alternate keys.
- Money in `DECIMAL`: four decimal places for costs, two for prices.
- `company_id` only in tables owned directly by a company; the others reach it through foreign keys.
- Traceability: authorship columns, deactivation instead of deletion, and history tables that are never overwritten.

## Diagrams

Crow's foot notation. Gray headers are tables from another area. The authorship foreign keys, such as `created_by` and `recorded_by`, are in the script but not drawn.

### Account and access

![Entity-relationship diagram: account and access](diagrams/entity-relationship/er-1-account-and-access.png)

### Master data and prices

![Entity-relationship diagram: master data and prices](diagrams/entity-relationship/er-2-master-data-and-prices.png)

### Orders and quotations

![Entity-relationship diagram: orders and quotations](diagrams/entity-relationship/er-3-orders-and-quotations.png)

### Invoices

![Entity-relationship diagram: invoices](diagrams/entity-relationship/er-4-invoices.png)

## Normalization

| Step | What changed |
|---|---|
| Spreadsheet | One sheet per quotation: header data plus a repeating group of item lines. |
| 1NF | Item lines moved to their own table, remarks were split into customer and company remarks, and the currency became a value. |
| 2NF | The product description moved to `product`, since it depends only on the code. |
| 3NF | Vessel and port moved to `customer` and `customer_order`, the currency got its own table, and the sale price is no longer stored, since it comes from cost, margin and exchange rate. |

In the final model, quotation lines and products get surrogate keys, only manually entered prices are stored, and the version tables copy data on purpose, to keep each version as it was.
