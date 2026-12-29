
import pandas as pd
import numpy as np

# LOAD DATASETS

orders = pd.read_csv("data/raw/olist_orders_dataset.csv")

order_items = pd.read_csv("data/raw/olist_order_items_dataset.csv")

# CONVERT PURCHASE DATE

orders["order_purchase_timestamp"] = pd.to_datetime(
    orders["order_purchase_timestamp"],
    errors="coerce"
)

print("\n--- ORDERS DATASET ---")
print(orders.shape)

print("\n--- ORDER ITEMS DATASET ---")
print(order_items.shape)

# MERGE DATASETS

sales = pd.merge(
    orders,
    order_items,
    on="order_id",
    how="inner"
)

# LOAD CUSTOMERS DATASET

customers = pd.read_csv(
    "data/raw/olist_customers_dataset.csv"
)

# MERGE CUSTOMER INFORMATION

sales = pd.merge(
    sales,
    customers[["customer_id", "customer_unique_id"]],
    on="customer_id",
    how="left"
)

print("\n--- CUSTOMER MERGE ---")
print(sales.shape)
print("Missing Unique Customer IDs:",
      sales["customer_unique_id"].isnull().sum())


print("\n--- MERGED DATASET ---")
print(sales.shape)

print("\n--- FIRST 5 RECORDS ---")
print(sales.head())

print("\n--- MISSING VALUES ---")
print(sales.isnull().sum())

# CUSTOMER COHORT ANALYSIS

# Extract purchase month
sales["order_month"] = (
    sales["order_purchase_timestamp"].dt.to_period("M")
)

# Find each customer's first purchase month
sales["cohort_month"] = (
    sales.groupby("customer_unique_id")["order_month"]
    .transform("min")
)

# Calculate cohort index
sales["cohort_index"] = (
    (sales["order_month"].dt.year - sales["cohort_month"].dt.year) * 12
    + (sales["order_month"].dt.month - sales["cohort_month"].dt.month)
    + 1
)

# Create cohort table
cohort_data = (
    sales.groupby(["cohort_month", "cohort_index"])
    ["customer_unique_id"]
    .nunique()
    .reset_index()
)

cohort_table = cohort_data.pivot(
    index="cohort_month",
    columns="cohort_index",
    values="customer_unique_id"
)

print("\n--- CUSTOMER COHORT TABLE ---")
print(cohort_table)

# CUSTOMER RETENTION ANALYSIS

cohort_sizes = cohort_table.iloc[:, 0]

retention_table = cohort_table.divide(
    cohort_sizes,
    axis=0
) * 100

print("\n--- CUSTOMER RETENTION TABLE (%) ---")
print(retention_table.round(2))

# CUSTOMER RETENTION HEATMAP

import seaborn as sns
import matplotlib.pyplot as plt

plt.figure(figsize=(16, 9))

sns.heatmap(
    retention_table,
    annot=True,
    fmt=".2f",
    cmap="YlGnBu",
    linewidths=0.5
)

plt.title("Customer Retention Cohort Analysis")
plt.xlabel("Cohort Index (Months)")
plt.ylabel("First Purchase Month")

plt.tight_layout()

plt.savefig("reports/customer_retention_heatmap.png")

plt.show()

# MONTHLY SALES REVENUE ANALYSIS

sales["order_month"] = (
    sales["order_purchase_timestamp"].dt.to_period("M")
)

monthly_revenue = (
    sales.groupby("order_month")
    .agg(
        total_revenue=("price", "sum"),
        total_orders=("order_id", "nunique")
    )
    .reset_index()
)

monthly_revenue["average_order_value"] = (
    monthly_revenue["total_revenue"] /
    monthly_revenue["total_orders"]
)

print("\n--- MONTHLY SALES REVENUE ---")
print(monthly_revenue.to_string(index=False))


import matplotlib.pyplot as plt

# MONTHLY REVENUE TREND CHART

# REPEAT CUSTOMER ANALYSIS

customer_orders = (
    sales.groupby("customer_unique_id")["order_id"]
    .nunique()
)

total_customers = customer_orders.count()

one_time_customers = (customer_orders == 1).sum()

repeat_customers = (customer_orders > 1).sum()

repeat_customer_rate = (
    repeat_customers / total_customers
) * 100

print("\n--- REPEAT CUSTOMER ANALYSIS ---")
print("Total Unique Customers:", total_customers)
print("One-Time Customers:", one_time_customers)
print("Repeat Customers:", repeat_customers)
print("Repeat Customer Rate:", round(repeat_customer_rate, 2), "%")

plt.figure(figsize=(14, 6))

plt.plot(
    monthly_revenue["order_month"].astype(str),
    monthly_revenue["total_revenue"],
    marker="o"
)

plt.title("Monthly Sales Revenue Trend")
plt.xlabel("Month")
plt.ylabel("Revenue (Brazilian Real)")
plt.xticks(rotation=90)
plt.grid(True)

plt.tight_layout()

plt.savefig("reports/monthly_sales_revenue.png")

plt.show()


# REPEAT CUSTOMER ANALYSIS

customer_orders = (
    sales.groupby("customer_unique_id")
    ["order_id"]
    .nunique()
)

total_customers = customer_orders.count()

one_time_customers = (customer_orders == 1).sum()

repeat_customers = (customer_orders > 1).sum()

repeat_customer_rate = (
    repeat_customers / total_customers
) * 100

print("\n--- REPEAT CUSTOMER ANALYSIS ---")

print("Total Unique Customers:", total_customers)

print("One-Time Customers:", one_time_customers)

print("Repeat Customers:", repeat_customers)

print("Repeat Customer Rate:", round(repeat_customer_rate, 2), "%")

# REPEAT CUSTOMER ANALYSIS

customer_orders = (
    sales.groupby("customer_unique_id")
    ["order_id"]
    .nunique()
)

total_customers = customer_orders.count()

one_time_customers = (customer_orders == 1).sum()

repeat_customers = (customer_orders > 1).sum()

repeat_customer_rate = (
    repeat_customers / total_customers
) * 100

print("\n--- REPEAT CUSTOMER ANALYSIS ---")

print("Total Unique Customers:", total_customers)
print("One-Time Customers:", one_time_customers)
print("Repeat Customers:", repeat_customers)
print("Repeat Customer Rate:",
      round(repeat_customer_rate, 2), "%")


# REPEAT CUSTOMER ANALYSIS

customer_orders = (
    sales.groupby("customer_unique_id")["order_id"]
    .nunique()
)

total_customers = customer_orders.count()

one_time_customers = (customer_orders == 1).sum()

repeat_customers = (customer_orders > 1).sum()

repeat_customer_rate = (
    repeat_customers / total_customers
) * 100

print("\n--- REPEAT CUSTOMER ANALYSIS ---")

print("Total Unique Customers:", total_customers)
print("One-Time Customers:", one_time_customers)
print("Repeat Customers:", repeat_customers)

print(
    "Repeat Customer Rate:",
    round(repeat_customer_rate, 2),
    "%"
)
