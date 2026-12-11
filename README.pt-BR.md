# Quotabits

[English](README.md) | **Português**

Para empresas que cotam listas longas de produtos com vários fornecedores: cada preço fica registrado, e cada cotação sai mais rápido, com a margem sob controle.

Esta é a página pública do projeto. O código-fonte e a especificação ficam em um repositório privado.

## Situação

Em desenvolvimento, desde dezembro de 2026. O esqueleto da aplicação e a primeira migration do banco já estão prontos, e a primeira versão está sendo construída.

## Tecnologias

Java 25 · Spring Boot 4.2 · Spring MVC · Spring Data JPA · PostgreSQL · Flyway · Maven · JUnit

## Arquitetura

Uma única aplicação Spring Boot com banco PostgreSQL. O esquema evolui por migrations versionadas do Flyway, o banco garante a integridade dos dados e a aplicação concentra o comportamento do negócio.

## Como o projeto é feito

- Os requisitos vêm primeiro: um documento de visão e escopo e uma especificação de requisitos de software, escritos antes do código e mantidos privados.
- O produto cresce versão por versão, e cada versão é entregue em fatias verticais, do banco à tela.
- O trabalho é planejado num quadro Kanban no Jira, com anotações de estudo e metas semanais no Confluence.
- Os commits seguem o padrão [Conventional Commits](https://www.conventionalcommits.org/pt-br/).

## Sobre o código

O código é privado porque o Quotabits deve se tornar um produto comercial. Se você está avaliando o meu trabalho, mostro o código com prazer numa conversa.

## Autor

William Corrêa Lucas
