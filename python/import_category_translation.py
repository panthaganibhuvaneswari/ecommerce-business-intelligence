
import mysql.connector
import pandas as pd
from getpass import getpass

# Read category translation CSV
df = pd.read_csv(
    "data/raw/product_category_name_translation.csv"
)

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
INSERT INTO category_translation (
    product_category_name,
    product_category_name_english
)
VALUES (%s, %s)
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

print("Category Translation import completed successfully!")
