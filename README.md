# Sample Sales Data Analysis

I built this to practice the workflow I'd use as an analyst: take raw data, clean and reshape it, answer questions in SQL and Python, and show the results in a dashboard. The data is the Kaggle dataset [Sample Sales Data](https://www.kaggle.com/datasets/kyanyoga/sample-sales-data), which has 2,823 order lines covering 307 orders, 92 customers, 109 products, and 19 countries. Orders run from January 2003 to May 2005, so 2005 only has five months and shouldn't be compared directly to the full years.

I kept the raw CSV exactly as downloaded and did all the cleaning in code. The file is one flat table, so I split it into four (customers, products, orders, and order lines) to have something real to join. From there I wrote four SQL queries in DuckDB, answered the same four questions in pandas, and built a Tableau dashboard. Every pandas result matches the SQL output, which was my main check that both were right.

## Data issues

These took more time than the analysis itself, and none of them show up until you actually check.

My first load failed on a Swedish street address. The file is saved in cp850, an old DOS format. UTF-8 can't read it at all, and Latin-1 reads it but garbles names like "Martín" and "Berguvsvägen", so I load it with `encoding="cp850"`.

My first count of missing values flagged 1,074 blank territories, and every one was a USA or Canada row. "NA" in that column means North America, but pandas treats that text as missing by default. Setting `keep_default_na=False` fixes it.

I assumed SALES would equal quantity times price. On 1,304 of 2,823 rows it's higher, and it's never lower. The gap runs from under $1 to about $7,537. Nothing in the data explains it, so I use SALES as reported and flag it here rather than change numbers I can't verify.

Totals include every order status. Cancelled, disputed, on hold, in process, and resolved orders are 7.4% of sales. I left them in so my totals tie back to the raw file, but someone could reasonably exclude them.

## Findings

- 2004 sales were 34.3% higher than 2003 ($4.72M vs. $3.52M).
- Sales are seasonal. Q4 was the biggest quarter in both full years, at 52.9% of 2003 sales and 42.6% of 2004 sales.
- Classic Cars is the largest product line by far at $3.92M, 39.1% of all sales. One product, S18_3232 (a classic car), was the top seller in every year.
- A few customers matter a lot. Euro Shopping Channel ($912K) and Mini Gifts Distributors ($655K) are 15.6% of sales between them, and only 6 of 92 customers placed 5 or more orders.
- The USA is the biggest market at 36.2% of sales, followed by Spain and France.

## SQL and Python

`sql/00_setup.sql` builds the four tables and `sql/01_checks.sql` makes sure the split didn't lose or duplicate anything. Joining the tables back together gives the same 2,823 rows and $10,032,628.85 in total sales as the raw file.

`sql/02_queries.sql` has the four analysis queries:

1. Sales from any product line containing "classic" (case-insensitive `ILIKE`)
2. Sales by product line and year (three-table join with `GROUP BY`)
3. Customers with 5 or more orders (`GROUP BY` with `HAVING`)
4. Top 3 products in each year (a CTE with `RANK()`)

`python/analysis.ipynb` answers the same four questions in pandas, using `merge` for the joins and `groupby` and `rank` for the rest. The SALES check uses a small function with list comprehensions, and Q2 counts distinct orders with a lambda. The last cell saves the joined table to `data/processed/sales_clean.csv`, which is what Tableau reads.

## Tableau

![Dashboard](dashboard/dashboard.png)

The workbook is `dashboard/sales_dashboard.twbx`.

The Top 10 chart is where I learned why filter order matters. With a normal year filter set to 2005, the chart only showed 6 customers. Tableau had picked the top 10 across all years and then dropped anyone with no 2005 sales. Adding the year filter to context makes it apply first, so the top 10 is calculated within 2005 and all 10 customers show up. That's also why both dashboard filters are context filters on that sheet.

Before (normal filter, 6 customers):

![Before](dashboard/context_filter_before.png)

After (context filter, 10 customers):

![After](dashboard/context_filter_after.png)

## Running it

```
python3 -m venv .venv
source .venv/bin/activate
pip install duckdb pandas jupyter ipykernel
python load_and_run.py
python run_queries.py
```

`load_and_run.py` builds the database and runs the checks, and `run_queries.py` prints the four query results. Then open the notebook and run all cells.

## Next steps

If I kept going, I'd rerun the findings using only shipped orders to see how much the other 7.4% changes them, try to figure out where the SALES gap comes from, and redo the main aggregations in PySpark.
