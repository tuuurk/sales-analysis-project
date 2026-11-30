import duckdb
import pandas as pd

# 1. Load the raw CSV without changing it
raw = pd.read_csv(
    "data/raw/sales_data_sample.csv",
    encoding="cp850",        # the file's real encoding (keeps ä, í, ñ correct)
    dtype=str,               # read everything as text; SQL casts types
    keep_default_na=False,   # 'NA' stays 'NA' (North America), not missing
    na_values=[""],          # only empty cells become NULL
)

# 2. Connect to a database file and store the raw table
con = duckdb.connect("sales.duckdb")
con.execute("CREATE OR REPLACE TABLE raw_sales AS SELECT * FROM raw")

# 3. Run the setup script, then the checks
con.execute(open("sql/00_setup.sql").read())
for q in open("sql/01_checks.sql").read().split(";"):
    if "SELECT" in q:
        print(con.sql(q))
