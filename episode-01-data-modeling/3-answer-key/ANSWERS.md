# Answer key: GreenBox 2025

Your customer IDs may be different from ours. That is fine. The counts and the money must match.

**1. Grain.** One row = one plant in one order. The order date, the customer, the address and the order total repeat on every row of an order. The category repeats for every plant.

**2. The trap.** `SUM(order_total)` = **$38,256**. Wrong: an order with three plants has three rows, so its total is counted three times.

**3. The dirt.** The full list, row by row, is in the sheet `Cleaning_log` of `GreenBox_challenge_answers.xlsx`.

| Kind | Rows | What |
|---|---|---|
| Duplicate | 6 | the same row saved twice |
| Missing | 8 | 5 empty countries, 3 empty quantities |
| Wrong | 5 | 3 negative quantities, 2 prices typed ten times too high |
| Inconsistent | 52 | 14 countries (NZ, USA, UK ...), 12 prices with $, 10 dates, 10 plant names, 6 e-mails |
| Outdated | 25 | old addresses of Finn and Sam, who moved |

**4. The fixes.** Delete the 6 duplicates: 406 rows become 400. Find an empty country in the customer's other rows. Find an empty quantity with `order_total / unit_price`. After the fixes, the lines of every order add up to its `order_total`.

**5. The design.**

| Table | One row = | Primary key | Foreign keys |
|---|---|---|---|
| customers | one customer | customer_id | |
| products | one product | product_id | |
| orders | one order | order_id | customer_id |
| order_items | one plant line in an order | order_id + line_no | order_id, product_id |

`order_total` is not stored: we calculate it. `unit_price` stays in `order_items`, because three prices changed on 1 July 2025.

**6. The counts.** 40 customers, 12 products, 200 orders, 400 order lines.

**7. Revenue 2025 = $15,249.** The first number was $23,007 too high.

**8. Best sellers.** Best month: **December 2025, $2,631**.

| Product | Revenue |
|---|---|
| Monstera | $3,063 |
| Boston Fern | $2,176 |
| Snake Plant | $1,580 |
| Cactus Mini | $1,470 |
| Rubber Plant | $1,225 |

| Country | Revenue |
|---|---|
| New Zealand | $4,588 |
| Australia | $3,381 |
| United States | $2,430 |
| Canada | $1,773 |
| Germany | $1,753 |

*If you used the address written on each old order, New Zealand is $4,039. Finn and Sam moved, and their old orders moved with them. The total does not change.*

**9. Break it.** Second order 1001: PRIMARY KEY. Unknown plant: FOREIGN KEY. Quantity -2: CHECK. No country: NOT NULL.

**10. By hand or with AI?** There is no single right answer. Check the AI draft for the four mistakes from the video: `order_total` stored in orders, no `unit_price` on the order line, country in the orders table, and wrong types (money as FLOAT, the date as text).

**The decision (example).** "GreenBox sold $15,249 in 2025, and December was the best month. Monstera and Boston Fern bring in the most money, for the year and for October to December, so order more of both before the next season."
