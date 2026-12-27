# Practice challenge: GreenBox 2025

**Your job:** the manager of GreenBox asks one question: *"How much did we sell in 2025, and what should we order more of next year?"*
You have one messy export. Give the right answer.

**File:** `greenbox_2025_messy_export.csv` · 406 rows · 11 columns · about 200 orders
**Tools:** Excel, SQL, or both. **Time:** 60 to 90 minutes.

**What you can trust:** `order_total` comes from the payment system. It is always correct, but it is the total of the *whole order*, and it is repeated on every row of that order.
In a correct export, one row = one plant in one order, and the same plant is never listed twice in one order.

> Keep the original file. Work on a copy.

## Level 1: look first
1. **Grain.** One row = one what? Which columns repeat the same fact again and again?
2. **The trap.** Sum the `order_total` column. Write the number down. Why is it wrong?

## Level 2: clean
3. **Find the dirt.** Find all five kinds from the video: duplicate, missing, wrong, inconsistent, outdated. How many of each?
4. **Fix it.** Write down every change: row, before, after, why.
   *Hint 1: two customers can have the same first name. The e-mail tells them apart.*
   *Hint 2: `order_total` helps you find a missing or wrong quantity or price.*
   *Hint 3: two customers moved during the year. For the customers table, keep the address of the latest order.*

## Level 3: design and build
5. **Four tables.** Split the data into `customers`, `products`, `orders` and `order_items`. Choose a primary key and the foreign keys for each table. Which table needs a key made of two columns?
6. **Build and count.** Build the tables in Excel (Ctrl+T and Data Validation) or in SQL (CREATE TABLE). How many rows does each table have?

## Level 4: answer the manager
7. **Revenue.** What is the correct revenue for 2025? How far off was your number from question 2?
8. **Best sellers.** Which month, which product and which country brought in the most money?
   *For the country, use the address in your customers table.*

## Level 5: think like a designer
9. **Break it.** Try to add a second order 1001, an unknown plant, a quantity of -2, and a customer with no country. What stops each one?
10. **By hand or with AI?** Give an AI assistant only the column names and five *invented* rows, and ask it to design the tables. Never paste real names or e-mails. Compare its design with yours. Look for the four mistakes from the video.

**The decision:** write two sentences for the manager: the number, and what to order more of.

When you finish, open the folder `3-answer-key`.
