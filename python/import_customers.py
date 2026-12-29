import mysql.connector
import pandas as pd
from getpass import getpass

df = pd.read_csv("data/raw/olist_customers_dataset.csv")

print("CSV Records:", len(df))

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Enter MySQL password: "),
    database="ecommerce_analytics"
)

cursor = connection.cursor()

sql = """
INSERT INTO customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
VALUES (%s, %s, %s, %s, %s)
"""

data = [
    tuple(None if pd.isna(value) else value for value in row)
    for row in df.itertuples(index=False, name=None)
]

cursor.executemany(sql, data)
connection.commit()

print("Inserted rows:", cursor.rowcount)

cursor.close()
connection.close()

print("Customer import completed successfully!")