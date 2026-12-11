# Quotabits

**English** | [Português](README.pt-BR.md)

For companies that quote long product lists across many suppliers: every price stays on record, and every quote goes out faster, with the margin under control.

This is the public page of the project. The source code and the specification are kept in a private repository.

## Status

Early development, started in December 2026. The application skeleton and the first database migration are in place, and the first version is being built.

## Technologies

Java 25 · Spring Boot 4.2 · Spring MVC · Spring Data JPA · PostgreSQL · Flyway · Maven · JUnit

## Architecture

A single Spring Boot application backed by PostgreSQL. The schema evolves through versioned Flyway migrations, the database guarantees data integrity, and the application holds the business behavior.

## How it is built

- Requirements come first: a vision and scope document and a software requirements specification, written before the code and kept private.
- The product grows version by version, and each version is delivered in vertical slices, from the database to the screen.
- The work is planned on a Kanban board in Jira, with study notes and weekly goals in Confluence.
- Commits follow [Conventional Commits](https://www.conventionalcommits.org/).

## About the code

The code is private because Quotabits is meant to become a commercial product. If you are evaluating my work, I will be glad to walk you through it in a call.

## Author

William Corrêa Lucas
