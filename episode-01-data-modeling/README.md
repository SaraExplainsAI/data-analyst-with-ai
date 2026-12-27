# Episode 1 · Data modeling: tables, keys and normalization

| Folder | What is inside | When to use it |
|---|---|---|
| `1-follow-the-video` | the Excel file, the SQL file and the CSV files from the video (8 orders) | while you watch |
| `2-practice-challenge` | a bigger messy export (406 rows) and 10 exercises | after the video |
| `3-answer-key` | all answers: text, Excel, SQL and clean CSV files | after you try |

## Which file do I need?
- **Excel (.xlsx):** the full practice file with rules, checks and the AI prompt.
- **SQL (.sql):** creates the four tables with keys and fills them. Works as written in SQLite, for example on https://sqliteonline.com
- **CSV (.csv):** plain data only. No keys, no rules, no formulas. Use it to practise importing.

## Import the CSV files
**Excel:** Data > From Text/CSV > choose the file > Load.

**SQL:**
1. Run only the `CREATE TABLE` part of the SQL file, not the `INSERT` part.
2. Import the CSV files with the import tool of your database.
3. Keep this order: `customers`, `products`, `orders`, `order_items`. A foreign key needs its parent row first.
4. Count the rows. Video files: 5, 4, 8, 11. Answer key: 40, 12, 200, 400.
