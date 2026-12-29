
import mysql.connector
import pandas as pd
from getpass import getpass

# Read orders CSV
df = pd.read_csv("data/raw/olist_orders_dataset.csv")

print("CSV Records:", len(df))

# Convert date columns
date_columns = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date"
]

for column in date_columns:
    df[column] = pd.to_datetime(df[column], errors="coerce")

# Connect to MySQL
connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Enter MySQL password: "),
    database="ecommerce_analytics"
)

cursor = connection.cursor()

sql = """
INSERT INTO orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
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

print("Orders import completed successfully!")
