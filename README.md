# Sample Sales Data Analysis

I built this to practice the workflow I'd use as an analyst: take raw data, clean and reshape it, answer questions in SQL and Python, and show the results in a dashboard. The data is the Kaggle dataset [Sample Sales Data](https://www.kaggle.com/datasets/kyanyoga/sample-sales-data), order-level sales across seven product lines like classic cars, motorcycles, planes, and ships.

## What I did

1. Kept the raw CSV exactly as downloaded and did all cleaning in code. The file is one flat table, so I split it into four (customers, products, orders, and order lines) to have something real to join.
2. Wrote four SQL queries in DuckDB, which runs locally with no database server to set up.
3. Answered the same four questions again in pandas. Every number matches the SQL output, which was my main check that both were right.
4. Built a Tableau dashboard with sales by product line, sales by quarter, and the top 10 customers, filterable by product line and year.

## The data

2,823 order lines covering 307 orders, 92 customers, 109 products, and 19 countries. Orders run from January 2003 to May 2005, so 2005 only has five months and shouldn't be compared directly to the full years.

## Data issues I found

- **Encoding.** My first load failed on a Swedish street address. The file is saved in cp850, an old DOS format. UTF-8 can't read it at all, and Latin-1 reads it but garbles names like "Martín" and "Berguvsvägen". Loading with `encoding="cp850"` fixes it.
- **"NA" is not missing.** My first count of missing values flagged 1,074 blank territories, and every one was a USA or Canada row. "NA" means North America, but pandas treats that text as missing by default. I turn that off with `keep_default_na=False`.
- **SALES does not equal quantity times price.** I assumed SALES would be quantity × price. On 1,304 of 2,823 rows it's higher, and it's never lower. The gap runs from under $1 to about $7,537. Nothing in the data explains it, so I use SALES as reported and flag it here rather than change numbers I can't verify.
- **Totals include every order status.** Cancelled, disputed, on hold, in process, and resolved orders are 7.4% of sales. I left them in so my totals tie back to the raw file, but it's a judgment call and someone could reasonably exclude them.

## Findings

- 2004 sales were 34.3% higher than 2003 ($4.72M vs. $3.52M).
- Sales are seasonal. Q4 was the biggest quarter in both full years: 52.9% of 2003 sales and 42.6% of 2004 sales.
- Classic Cars is the largest product line by far at $3.92M, 39.1% of all sales. One product, S18_3232 (a classic car), was the top seller in every year.
- A few customers matter a lot. Euro Shopping Channel ($912K) and Mini Gifts Distributors ($655K) are 15.6% of sales between them, and only 6 of 92 customers placed 5 or more orders.
- The USA is the biggest market at 36.2% of sales, followed by Spain and France.

## SQL

`sql/00_setup.sql` builds the four tables. `sql/01_checks.sql` makes sure the split didn't lose or duplicate anything: joining the tables back together gives the same 2,823 rows and $10,032,628.85 in total sales as the raw file. The analysis is in `sql/02_queries.sql`:

| Query | Question | Technique |
|---|---|---|
| Q1 | Sales from any product line containing "classic" | `WHERE` with case-insensitive `ILIKE` |
| Q2 | Sales by product line and year | Three-table `JOIN` with `GROUP BY` |
| Q3 | Customers with 5 or more orders | `GROUP BY` with `HAVING` |
| Q4 | Top 3 products in each year | CTE with a `RANK()` window function |

## Python

`python/analysis.ipynb` answers Q1 through Q4 again in pandas, using `merge` for the joins and `groupby` and `rank` for the rest. The SALES check uses a small custom function with list comprehensions, and Q2 counts distinct orders with a lambda. The last cell saves the joined table to `data/processed/sales_clean.csv`, which is what Tableau reads.

## Tableau

![Dashboard](dashboard/dashboard.png)

The packaged workbook is `dashboard/sales_dashboard.twbx`.

**Context filters.** The Top 10 chart is where I learned why filter order matters. With a normal year filter set to 2005, the chart only showed 6 customers. Tableau had picked the top 10 across all years and then dropped anyone with no 2005 sales. Adding the year filter to context makes it apply first, so the top 10 is calculated within 2005 and all 10 customers show up. That's also why both dashboard filters are set as context filters on that sheet.

| Normal filter (6 customers) | Context filter (10 customers) |
|---|---|
| ![Before](dashboard/context_filter_before.png) | ![After](dashboard/context_filter_after.png) |

## How to run it

```
python3 -m venv .venv
source .venv/bin/activate
pip install duckdb pandas jupyter ipykernel
python load_and_run.py     # builds sales.duckdb and runs the checks
python run_queries.py      # runs the four SQL queries
```

Then open `python/analysis.ipynb` and run all cells.

## If I kept going

- Rerun the findings using only shipped orders to see how much the other 7.4% changes them.
- Try to figure out where the SALES gap comes from.
- Redo the main aggregations in PySpark.

## Repo layout

```
├── data/raw/            original Kaggle CSV, unedited
├── data/processed/      cleaned table written by the notebook
├── sql/                 setup, checks, and analysis queries
├── python/              pandas notebook
├── dashboard/           Tableau workbook and screenshots
├── load_and_run.py      loads the CSV and builds the database
└── run_queries.py       runs the SQL analysis queries
```
