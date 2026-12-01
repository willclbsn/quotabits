# Quotabits

**English** | [Português](README.pt-BR.md)

A quotation management system for companies that serve customers from product lists, with ship chandling as the reference case.

This repository brings together the modeling and the implementation of the database in MySQL. The work was developed in 2026 as the capstone project of the Systems Development technical program at Senac Rio Grande. The project was originally documented in Portuguese; this repository presents it in English.

## The problem

At the ship chandling company where I worked, the lists sent by vessels were retyped into spreadsheets, supplier prices were not recorded for later reference, quotations had no validity control, and purchase lists and invoices were put together by hand. The result was rework, typing and pricing errors, and information lost between steps.

## The solution

Quotabits puts the database at the center: each item, price and change is recorded once and reused in the following steps, and the business rules are enforced by MySQL constraints, not only by the attention of whoever uses the system.

- A relational model with 22 tables in third normal form, normalized from the spreadsheet used at the company.
- 44 of the 53 business rules enforced by the database itself, with 40 foreign keys, 21 CHECK constraints and 9 alternate keys.
- 11 tests that try to violate the constraints and record MySQL's rejection.
- A pricing view that reaches the same result as the desk check of the pricing algorithm.
- A composite index that cut the latest price lookup from 5.33 ms to 0.06 ms, on a test database with 1 million price records.
- An application user with minimal privileges, who cannot change or delete history records, and a daily backup with a restore test.

## Repository structure

```
quotabits/
├── algorithm/      pricing algorithm in Java and desk check
├── database/       SQL scripts and backup routine
└── docs/           data model
    └── diagrams/   entity-relationship and flowchart diagrams
```

## Documentation

- [Data model](docs/data-model.md): design decisions, entity-relationship diagrams and normalization.

The full specification, with the business rules, requirements and use cases, is kept private.

## Data model

![Entity-relationship diagram: orders and quotations](docs/diagrams/entity-relationship/er-3-orders-and-quotations.png)

The model is split into four areas: [account and access](docs/diagrams/entity-relationship/er-1-account-and-access.png), [master data and prices](docs/diagrams/entity-relationship/er-2-master-data-and-prices.png), [orders and quotations](docs/diagrams/entity-relationship/er-3-orders-and-quotations.png) and [invoices](docs/diagrams/entity-relationship/er-4-invoices.png). The diagrams use crow's foot notation. The authorship foreign keys, such as `created_by` and `recorded_by`, are left out of the drawings to keep them clean, but they are in the script.

## How to run

Requirement: MySQL 8.0.16 or later. In earlier versions, CHECK constraints are accepted by the syntax but ignored.

> **Warning:** the script drops and recreates the `quotabits` database. Use it in a test environment.

```bash
# creates the database, the tables, the index, the view, the sample data and the users
mysql -u root -p < database/quotabits.sql

# sample queries: simple, with joins, with a subquery, with grouping and with the view
mysql -u root -p quotabits < database/queries.sql

# constraint tests: each statement must be rejected, except T7
mysql --force -u root -p quotabits < database/constraint_tests.sql
```

The commands above work in the Linux and macOS terminal and in the Windows Command Prompt. In PowerShell, open the client with `mysql -u root -p` and run each file with `SOURCE database/quotabits.sql;`.

The tests run in a transaction that is rolled back at the end, without changing the sample data. The passwords of the users created by the script are examples and must be changed in a real installation.

## Algorithm

The central rule of the system, quotation pricing, is in [algorithm/QuotationPricing.java](algorithm/QuotationPricing.java). It was first written as pseudocode in Portugol and then ported to Java. With Java 11 or later, run `java QuotationPricing.java` in the algorithm folder. The [desk check](algorithm/desk-check.md) lists the inputs and the expected results of each run, and the [flowchart](docs/diagrams/flowchart) shows the same logic as a diagram.

## Status

Design stage: specification, modeling and database. The application will be developed in the future.

## Technologies

MySQL 8 · SQL · Java · Lucidchart

## Author

William Corrêa Lucas, Systems Development technical program, Senac Rio Grande, Rio Grande do Sul, Brazil.

## Use of AI

A generative artificial intelligence tool, Claude, by Anthropic, was used in the preparation of this work under the author's direction. Decisions about the system, such as the scope, the business rules and the user roles, were made by the author, who reviewed the content produced and is responsible for it.