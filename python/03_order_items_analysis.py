
import pandas as pd
import numpy as np

# LOAD ORDER ITEMS DATASET
df = pd.read_csv("data/raw/olist_order_items_dataset.csv")


# CONVERT SHIPPING DATE TO DATETIME

df["shipping_limit_date"] = pd.to_datetime(
    df["shipping_limit_date"],
    errors="coerce"
)

print("\n--- SHIPPING DATE RANGE ---")
print("First Date:", df["shipping_limit_date"].min())
print("Last Date:", df["shipping_limit_date"].max())


# DISPLAY FIRST 5 RECORDS
print("\n--- FIRST 5 RECORDS ---")
print(df.head())

# DATASET SHAPE
print("\n--- DATASET SHAPE ---")
print(df.shape)

# COLUMN INFORMATION
print("\n--- COLUMN INFORMATION ---")
df.info()

# MISSING VALUES
print("\n--- MISSING VALUES ---")
print(df.isnull().sum())

# DUPLICATE RECORDS
print("\n--- DUPLICATE RECORDS ---")
print(df.duplicated().sum())

# STATISTICAL SUMMARY
print("\n--- NUMERICAL SUMMARY ---")
print(df.describe())


# =====================================
# ORDER ITEMS BUSINESS ANALYSIS
# =====================================

print("\n--- BUSINESS ANALYSIS ---")

# Total order items
total_items = len(df)
print("Total Order Items:", total_items)

# Unique orders
total_orders = df["order_id"].nunique()
print("Total Unique Orders:", total_orders)

# Unique products
total_products = df["product_id"].nunique()
print("Total Unique Products:", total_products)

# Unique sellers
total_sellers = df["seller_id"].nunique()
print("Total Unique Sellers:", total_sellers)

# Total sales revenue (product prices)
total_revenue = df["price"].sum()
print("Total Sales Revenue: R$", round(total_revenue, 2))

# Total freight charges
total_freight = df["freight_value"].sum()
print("Total Freight Charges: R$", round(total_freight, 2))

# Average product price
avg_price = df["price"].mean()
print("Average Product Price: R$", round(avg_price, 2))

# Average freight charge
avg_freight = df["freight_value"].mean()
print("Average Freight Charge: R$", round(avg_freight, 2))

# Average items per order
avg_items = total_items / total_orders
print("Average Items Per Order:", round(avg_items, 2))

# Highest priced product item
print("\n--- HIGHEST PRICED ITEM ---")
print(df.loc[df["price"].idxmax(),
             ["product_id", "price", "freight_value"]])


# TOP 10 PRODUCTS BY REVENUE

print("\n--- TOP 10 PRODUCTS BY REVENUE ---")

top_products = (
    df.groupby("product_id")
    .agg(
        total_quantity=("order_id", "count"),
        total_revenue=("price", "sum")
    )
    .sort_values(
        by="total_revenue",
        ascending=False
    )
    .head(10)
)

print(top_products.round(2))


# TOP 10 SELLERS BY REVENUE

print("\n--- TOP 10 SELLERS BY REVENUE ---")

top_sellers = (
    df.groupby("seller_id")
    .agg(
        total_items=("order_id", "count"),
        total_revenue=("price", "sum"),
        total_freight=("freight_value", "sum")
    )
    .sort_values(
        by="total_revenue",
        ascending=False
    )
    .head(10)
)

print(top_sellers.round(2))


# TOP 10 PRODUCTS REVENUE CHART

import matplotlib.pyplot as plt

plt.figure(figsize=(12, 6))

top_products["total_revenue"].sort_values().plot(
    kind="barh"
)

plt.title("Top 10 Products by Revenue")
plt.xlabel("Revenue (R$)")
plt.ylabel("Product ID")

plt.tight_layout()

plt.savefig("reports/top_10_products_revenue.png")

plt.show()


# TOP 10 SELLERS REVENUE CHART

plt.figure(figsize=(12, 6))

top_sellers["total_revenue"].sort_values().plot(
    kind="barh"
)

plt.title("Top 10 Sellers by Revenue")
plt.xlabel("Revenue (R$)")
plt.ylabel("Seller ID")

plt.tight_layout()

plt.savefig("reports/top_10_sellers_revenue.png")

plt.show()

# CONVERT SHIPPING DATE TO DATETIME

df["shipping_limit_date"] = pd.to_datetime(
    df["shipping_limit_date"],
    errors="coerce"
)

print("\n--- SHIPPING DATE RANGE ---")
print("First Date:", df["shipping_limit_date"].min())
print("Last Date:", df["shipping_limit_date"].max())