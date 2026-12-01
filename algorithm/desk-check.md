# Desk check: pricing algorithm

Steps to run [QuotationPricing.java](QuotationPricing.java) and check the results. With Java 11 or later, run `java QuotationPricing.java` in this folder and type each value when the program asks for it, in the order shown, using a dot as the decimal separator (`9.99`, not `9,99`).

<details>
<summary>Flowchart of the algorithm</summary>
<br>
<img src="../docs/diagrams/flowchart/flowchart-1-quotation-parameters.png" alt="Flowchart, part 1: quotation parameters" width="44%">
<img src="../docs/diagrams/flowchart/flowchart-2-line-pricing.png" alt="Flowchart, part 2: line pricing" width="50%">
</details>

## Run 1: happy path, with a foreign currency, rounding and manual adjustments

Inputs: `15, 20, N, 5, 5, 8, 10, N, 9.99, 3, N, 8, 5, Y, 1.9, 8, 5, Y, 1.8, 8, 2, Y, 1.5`

Minimum margin 15; margin 20; foreign currency; rate 5; 5 lines; then the cost, quantity and adjustment of each line.

| Line | Price | Total | Margin | Adjusted | Alert |
|---|---|---|---|---|---|
| 1 | 2.00 | 20.00 | 20.00% | no | no alert |
| 2 | 2.50 (2.4975 rounded) | 7.50 | 20.08% | no | no alert |
| 3 | 1.90 (manual) | 9.50 | 15.79% | yes | no alert |
| 4 | 1.80 (manual) | 9.00 | 11.11% | yes | margin below minimum |
| 5 | 1.50 (manual) | 3.00 | −6.67% | yes | below cost |

Quotation total: 49.00

## Run 2: base currency and invalid margin, number of lines, cost and quantity

Inputs: `15, 100, -5, 25, Y, 0, 51, 1, -3, 2, 30, -1, 30, 2, N`

- Margins 100 and −5 are rejected; margin 25 is accepted.
- In the base currency, the rate becomes 1 and is not asked for.
- Line counts 0 and 51 are rejected; 1 is accepted.
- Cost −3 and then quantity −1 are rejected; cost 30 and quantity 2 are accepted.

| Line | Price | Total | Margin | Adjusted | Alert |
|---|---|---|---|---|---|
| 1 | 40.00 | 80.00 | 25.00% | no | no alert |

Quotation total: 80.00

## Run 3: invalid rate and manual price

Inputs: `15, 25, N, 0, -2, 5.4, 1, 10, 7, Y, -10, 2.6`

- Rates 0 and −2 are rejected; 5.4 is accepted.
- Calculated price: 2.47 (10 ÷ 0.75 ÷ 5.4 = 2.469...).
- Manual price −10 is rejected; 2.60 is accepted.

| Line | Price | Total | Margin | Adjusted | Alert |
|---|---|---|---|---|---|
| 1 | 2.60 | 18.20 | 28.77% | yes | no alert |

Quotation total: 18.20
