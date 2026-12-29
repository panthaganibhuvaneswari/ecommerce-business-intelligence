
import mysql.connector
import pandas as pd
from getpass import getpass

# Read products CSV
df = pd.read_csv("data/raw/olist_products_dataset.csv")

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
INSERT INTO products (
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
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

print("Products import completed successfully!")
