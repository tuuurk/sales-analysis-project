# Sample Sales Data Analysis

A practice project covering SQL, Python (pandas), Tableau, and Git, built on the Kaggle dataset [Sample Sales Data](https://www.kaggle.com/datasets/kyanyoga/sample-sales-data).

## What I did

1. Loaded the raw CSV without editing it and split it into four tables: customers, products, orders, and order lines.
2. Answered four questions in SQL using DuckDB.
3. Answered the same four questions in pandas and confirmed every result matches the SQL output exactly.
4. Built a Tableau dashboard showing sales by product line, sales by quarter, and the top 10 customers, with filters for product line and year.

## The data

2,823 order lines covering 307 orders, 92 customers, 109 products, and 19 countries. Orders run from January 2003 to May 2005, so 2005 is a partial year.

## Data issues I found

- **Encoding.** The file is saved in cp850, an old DOS format. Reading it as UTF-8 fails, and reading it as Latin-1 garbles names like "Martín" and "Berguvsvägen". I load it with `encoding="cp850"`.
- **"NA" is a real value.** In the Territory column, "NA" means North America (USA and Canada, 1,074 rows). Pandas treats "NA" as missing by default, so I turn that off with `keep_default_na=False`.
- **SALES does not equal quantity times price.** On 1,304 of 2,823 rows, SALES is higher than quantity times price. It is never lower. The gap ranges from under $1 to about $7,537. Nothing in the data explains it, so I use SALES as reported and flag the issue instead of changing it.
- **Totals include every order status.** Cancelled, disputed, on hold, in process, and resolved orders make up 7.4% of sales. I kept them in the totals.

## Findings

- Sales grew 34.3% from 2003 ($3.52M) to 2004 ($4.72M).
- Q4 was the strongest quarter in both full years: 52.9% of 2003 sales and 42.6% of 2004 sales.
- Classic Cars is the largest product line at $3.92M, or 39.1% of all sales. Product S18_3232, a classic car, was the top seller in every year.
- Sales are concentrated in a few customers. Euro Shopping Channel ($912K) and Mini Gifts Distributors ($655K) account for 15.6% of all sales. Only 6 of 92 customers placed 5 or more orders.
- The USA is the largest market at 36.2% of sales, followed by Spain and France.

## SQL

`sql/00_setup.sql` builds the four tables, and `sql/01_checks.sql` confirms nothing was lost or duplicated. `sql/02_queries.sql` holds the analysis:

| Query | Question | Technique |
|---|---|---|
| Q1 | Sales from any product line containing "classic" | `WHERE` with case-insensitive `ILIKE` |
| Q2 | Sales by product line and year | Three-table `JOIN` with `GROUP BY` |
| Q3 | Customers with 5 or more orders | `GROUP BY` with `HAVING` |
| Q4 | Top 3 products in each year | CTE with a `RANK()` window function |

## Python

`python/analysis.ipynb` repeats the same work in pandas: rebuilding the tables, joining them with `merge`, and answering Q1 through Q4 with `groupby` and `rank`. It also uses a custom function and list comprehensions for the SALES check, and a lambda inside an aggregation. The notebook saves the cleaned, joined table to `data/processed/sales_clean.csv`, which feeds the dashboard.

## Tableau

![Dashboard](dashboard/dashboard.png)

The packaged workbook is `dashboard/sales_dashboard.twbx`.

**Context filters.** The top 10 customers chart shows why filter order matters. With a normal year filter set to 2005, the chart showed only 6 customers. Tableau picked the top 10 across all years and then removed anyone with no 2005 sales. Adding the year filter to context makes it run first, so the top 10 is calculated within 2005 and all 10 customers appear.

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