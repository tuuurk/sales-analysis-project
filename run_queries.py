import duckdb

# Connect to the database built by load_and_run.py
con = duckdb.connect("sales.duckdb")

# Run each query in sql/02_queries.sql and print its result.
# (Queries are split on ";" -- so never put a semicolon inside a comment.)
sql_text = open("sql/02_queries.sql").read()
for i, query in enumerate(q for q in sql_text.split(";") if "SELECT" in q):
    print(f"\n===== Q{i + 1} =====")
    con.sql(query).show(max_rows=100)