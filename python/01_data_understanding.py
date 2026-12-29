
import pandas as pd
import numpy as np

# Load customers dataset
df = pd.read_csv("data/raw/olist_customers_dataset.csv")

# Display first 5 records
print("FIRST 5 RECORDS")
print(df.head())

# Display number of rows and columns
print("\nDATASET SHAPE")
print(df.shape)

# Display column names
print("\nCOLUMN NAMES")
print(df.columns)

# Display dataset information
print("\nDATASET INFORMATION")
df.info()

# Check missing values
print("\nMISSING VALUES")
print(df.isnull().sum())

# Check duplicate records
print("\nDUPLICATE RECORDS")
print(df.duplicated().sum())


# BUSINESS ANALYSIS

print("\n--- TOTAL CUSTOMER RECORDS ---")
print(df["customer_id"].count())

print("\n--- UNIQUE CUSTOMERS ---")
print(df["customer_unique_id"].nunique())

print("\n--- UNIQUE STATES ---")
print(df["customer_state"].nunique())

print("\n--- TOP 10 STATES BY CUSTOMER RECORDS ---")
print(df["customer_state"].value_counts().head(10))

print("\n--- TOP 10 CITIES BY CUSTOMER RECORDS ---")
print(df["customer_city"].value_counts().head(10))

print("\n--- CUSTOMER ID DUPLICATES ---")
print(df["customer_id"].duplicated().sum())

print("\n--- UNIQUE CUSTOMER ID DUPLICATES ---")
print(df["customer_unique_id"].duplicated().sum())

