# Quotabits

[English](README.md) | **Português**

Sistema de gestão de cotações para empresas que atendem clientes a partir de listas de produtos, tendo o ship chandling como caso de referência.

Este repositório reúne a modelagem e a implementação do banco de dados em MySQL. O trabalho foi desenvolvido em 2026 como Projeto Integrador do curso Técnico em Desenvolvimento de Sistemas do Senac Rio Grande. O projeto foi documentado originalmente em português; neste repositório, o código e a documentação estão em inglês.

## O problema

Na empresa de ship chandling onde trabalhei, as listas enviadas pelos navios eram redigitadas em planilhas, os preços dos fornecedores não ficavam registrados para consulta posterior, as cotações não tinham controle de validade, e as listas de compras e as invoices eram montadas à mão. O resultado era retrabalho, erros de digitação e de precificação, e informação perdida entre uma etapa e outra.

## A solução

O Quotabits coloca o banco de dados no centro: cada item, preço e alteração é registrado uma vez e reaproveitado nas etapas seguintes, e as regras de negócio são garantidas por restrições do MySQL, e não só pela atenção de quem usa o sistema.

- Modelo relacional com 22 tabelas na terceira forma normal, normalizado a partir da planilha usada na empresa.
- 44 das 53 regras de negócio garantidas pelo próprio banco, com 40 chaves estrangeiras, 21 restrições CHECK e 9 chaves alternativas.
- 11 testes que tentam violar as restrições e registram a recusa do MySQL.
- View de precificação que chega ao mesmo resultado do teste de mesa do algoritmo de precificação.
- Índice composto que reduziu a consulta do último preço de 5,33 ms para 0,06 ms, numa base de teste com 1 milhão de registros de preço.
- Usuário de aplicação com privilégios mínimos, que não consegue alterar nem apagar registros de histórico, e backup diário com teste de restauração.

## Estrutura do repositório

```
quotabits/
├── algorithm/      algoritmo de precificação em Java e teste de mesa
├── database/       scripts SQL e rotina de backup
└── docs/           modelo de dados
    └── diagrams/   diagramas entidade-relacionamento e fluxograma
```

## Documentação

- [Modelo de dados](docs/data-model.md): decisões de projeto, diagramas entidade-relacionamento e normalização.

A especificação completa, com as regras de negócio, os requisitos e os casos de uso, é mantida privada.

## Modelo de dados

![Diagrama entidade-relacionamento: pedidos e cotações](docs/diagrams/entity-relationship/er-3-orders-and-quotations.png)

O modelo é dividido em quatro áreas: [conta e acesso](docs/diagrams/entity-relationship/er-1-account-and-access.png), [cadastros e preços](docs/diagrams/entity-relationship/er-2-master-data-and-prices.png), [pedidos e cotações](docs/diagrams/entity-relationship/er-3-orders-and-quotations.png) e [invoices](docs/diagrams/entity-relationship/er-4-invoices.png). Os diagramas usam a notação pé de galinha. As chaves estrangeiras de autoria, como `created_by` e `recorded_by`, ficaram de fora dos desenhos para não sobrecarregá-los, mas estão no script.

## Como executar

Requisito: MySQL 8.0.16 ou superior. Nas versões anteriores, as restrições CHECK são aceitas na sintaxe, mas ignoradas.

> **Atenção:** o script apaga e recria o banco `quotabits`. Use em um ambiente de teste.

```bash
# cria o banco, as tabelas, o índice, a view, os dados de exemplo e os usuários
mysql -u root -p < database/quotabits.sql

# consultas de exemplo: simples, com junções, com subconsulta, com agrupamento e com a view
mysql -u root -p quotabits < database/queries.sql

# testes de restrição: cada comando deve ser recusado, exceto o T7
mysql --force -u root -p quotabits < database/constraint_tests.sql
```

Os comandos acima funcionam no terminal do Linux e do macOS e no Prompt de Comando do Windows. No PowerShell, abra o cliente com `mysql -u root -p` e execute cada arquivo com `SOURCE database/quotabits.sql;`.

Os testes rodam dentro de uma transação que é desfeita no final, sem alterar os dados de exemplo. As senhas dos usuários criados pelo script são exemplos e devem ser trocadas numa instalação real.

## Algoritmo

A regra central do sistema, a precificação da cotação, está em [algorithm/QuotationPricing.java](algorithm/QuotationPricing.java). Ela foi escrita primeiro em pseudocódigo, no Portugol, e depois portada para Java. Com o Java 11 ou superior, execute `java QuotationPricing.java` na pasta algorithm. O [teste de mesa](algorithm/desk-check.md) lista as entradas e os resultados esperados de cada execução, e o [fluxograma](docs/diagrams/flowchart) mostra a mesma lógica em forma de diagrama.

## Status

Fase de projeto: especificação, modelagem e banco de dados. A aplicação será desenvolvida no futuro.

## Tecnologias

MySQL 8 · SQL · Java · Lucidchart

## Autor

William Corrêa Lucas, curso Técnico em Desenvolvimento de Sistemas, Senac Rio Grande, Rio Grande do Sul, Brasil.

## Uso de IA

Na elaboração deste trabalho, foi utilizada uma ferramenta de inteligência artificial generativa, o Claude, da Anthropic, sob a orientação do autor. As decisões sobre o sistema, como o escopo, as regras de negócio e os perfis de usuário, foram tomadas pelo autor, que revisou o conteúdo produzido e responde por ele.
