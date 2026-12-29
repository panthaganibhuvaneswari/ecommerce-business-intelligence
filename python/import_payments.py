
import mysql.connector
import pandas as pd
from getpass import getpass

# Read payments CSV
df = pd.read_csv("data/raw/olist_order_payments_dataset.csv")

print("CSV Records:", len(df))

# Connect to MySQL
connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Enter MySQL password: "),
    database="ecommerce_analytics"
)

cursor = connection.cursor()

sql = """
INSERT INTO payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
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

print("Payments import completed successfully!")
