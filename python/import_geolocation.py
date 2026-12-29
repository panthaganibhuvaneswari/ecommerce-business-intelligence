
import mysql.connector
import pandas as pd
from getpass import getpass

# Read geolocation CSV
file_path = "data/raw/olist_geolocation_dataset.csv"

print("Reading geolocation CSV...")

df = pd.read_csv(file_path)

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
INSERT INTO geolocation (
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
)
VALUES (%s, %s, %s, %s, %s)
"""

# Insert records in batches
batch_size = 10000
total_inserted = 0

for start in range(0, len(df), batch_size):
    batch = df.iloc[start:start + batch_size]

    data = [
        tuple(None if pd.isna(value) else value for value in row)
        for row in batch.itertuples(index=False, name=None)
    ]

    cursor.executemany(sql, data)
    connection.commit()

    total_inserted += cursor.rowcount

    print(f"Inserted: {total_inserted} / {len(df)}")

cursor.close()
connection.close()

print("Total inserted rows:", total_inserted)
print("Geolocation import completed successfully!")
