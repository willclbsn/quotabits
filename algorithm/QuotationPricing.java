import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Locale;
import java.util.Scanner;

public class QuotationPricing {

    private static final int MAX_LINES = 50;
    private static final BigDecimal HUNDRED = BigDecimal.valueOf(100);

    private static BigDecimal calculateSalePrice(BigDecimal unitCost,
            BigDecimal margin,
            BigDecimal exchangeRate) {
        BigDecimal divisor = BigDecimal.ONE.subtract(margin.divide(HUNDRED))
                .multiply(exchangeRate);
        return unitCost.divide(divisor, 2, RoundingMode.HALF_UP);
    }

    private static BigDecimal calculateResultingMargin(BigDecimal unitCost,
            BigDecimal price,
            BigDecimal exchangeRate) {
        BigDecimal saleInBase = price.multiply(exchangeRate);
        if (saleInBase.signum() <= 0) {
            return BigDecimal.ZERO;
        }
        return saleInBase.subtract(unitCost).multiply(HUNDRED)
                .divide(saleInBase, 2, RoundingMode.HALF_UP);
    }

    private static String twoDecimals(BigDecimal value) {
        return value.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    public static void main(String[] args) {
        Scanner in = new Scanner(System.in).useLocale(Locale.ROOT);
        char answer;

        System.out.print("Company's minimum reference margin (%): ");
        BigDecimal minMargin = in.nextBigDecimal();

        System.out.print("Quotation margin (%): ");
        BigDecimal margin = in.nextBigDecimal();
        while (margin.signum() < 0 || margin.compareTo(HUNDRED) >= 0) {
            System.out.print("Invalid margin. Enter a value from 0 to less than 100: ");
            margin = in.nextBigDecimal();
        }

        BigDecimal exchangeRate;
        System.out.print("Is the quotation currency the base currency? (Y/N): ");
        answer = in.next().charAt(0);
        if (answer == 'Y' || answer == 'y') {
            exchangeRate = BigDecimal.ONE;
        } else {
            System.out.print("Exchange rate "
                    + "(base currency per unit of the quotation currency): ");
            exchangeRate = in.nextBigDecimal();
            while (exchangeRate.signum() <= 0) {
                System.out.print("Invalid rate. Enter a value greater than zero: ");
                exchangeRate = in.nextBigDecimal();
            }
        }

        System.out.print("Number of quotation lines (1 to " + MAX_LINES + "): ");
        int lineCount = in.nextInt();
        while (lineCount < 1 || lineCount > MAX_LINES) {
            System.out.print("Invalid number. Enter a value from 1 to " + MAX_LINES + ": ");
            lineCount = in.nextInt();
        }

        BigDecimal[] unitCosts = new BigDecimal[lineCount];
        BigDecimal[] quantities = new BigDecimal[lineCount];
        BigDecimal[] prices = new BigDecimal[lineCount];
        BigDecimal[] lineTotals = new BigDecimal[lineCount];
        BigDecimal[] lineMargins = new BigDecimal[lineCount];
        String[] adjusted = new String[lineCount];
        String[] alerts = new String[lineCount];
        BigDecimal quotationTotal = BigDecimal.ZERO;

        for (int i = 0; i < lineCount; i++) {
            System.out.print("\nLine " + (i + 1) + "\nUnit cost in base currency: ");
            unitCosts[i] = in.nextBigDecimal();
            System.out.print("Quantity: ");
            quantities[i] = in.nextBigDecimal();
            while (unitCosts[i].signum() < 0 || quantities[i].signum() < 0) {
                System.out.println("Cost and quantity cannot be negative.");
                System.out.print("Unit cost in base currency: ");
                unitCosts[i] = in.nextBigDecimal();
                System.out.print("Quantity: ");
                quantities[i] = in.nextBigDecimal();
            }

            prices[i] = calculateSalePrice(unitCosts[i], margin, exchangeRate);
            adjusted[i] = "no";
            alerts[i] = "-";
            System.out.print("Calculated price: " + twoDecimals(prices[i])
                    + ". Adjust manually? (Y/N): ");
            answer = in.next().charAt(0);
            if (answer == 'Y' || answer == 'y') {
                System.out.print("Manual price: ");
                prices[i] = in.nextBigDecimal();
                while (prices[i].signum() < 0) {
                    System.out.print("Invalid price. Enter a non-negative value: ");
                    prices[i] = in.nextBigDecimal();
                }
                adjusted[i] = "yes";
            }

            lineTotals[i] = prices[i].multiply(quantities[i])
                    .setScale(2, RoundingMode.HALF_UP);
            quotationTotal = quotationTotal.add(lineTotals[i]);

            lineMargins[i] = calculateResultingMargin(unitCosts[i], prices[i],
                    exchangeRate);
            if (prices[i].multiply(exchangeRate).compareTo(unitCosts[i]) < 0) {
                alerts[i] = "below cost";
            } else if (lineMargins[i].compareTo(minMargin) < 0) {
                alerts[i] = "margin below minimum";
            }
        }
        in.close();

        System.out.println("\nLine | Price | Total | Margin (%) | Adjusted | Alert");
        for (int i = 0; i < lineCount; i++) {
            System.out.println((i + 1) + " | " + twoDecimals(prices[i]) + " | "
                    + twoDecimals(lineTotals[i]) + " | " + twoDecimals(lineMargins[i])
                    + " | " + adjusted[i] + " | " + alerts[i]);
        }
        System.out.println("Quotation total: " + twoDecimals(quotationTotal));
    }
}