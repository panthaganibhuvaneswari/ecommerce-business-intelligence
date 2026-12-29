
import mysql.connector
import pandas as pd
from getpass import getpass

# Read order items CSV
df = pd.read_csv("data/raw/olist_order_items_dataset.csv")

print("CSV Records:", len(df))

# Convert shipping date
df["shipping_limit_date"] = pd.to_datetime(
    df["shipping_limit_date"], errors="coerce"
)

# Connect to MySQL
connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Enter MySQL password: "),
    database="ecommerce_analytics"
)

cursor = connection.cursor()

sql = """
INSERT INTO order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
VALUES (%s, %s, %s, %s, %s, %s, %s)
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

print("Order Items import completed successfully!")
