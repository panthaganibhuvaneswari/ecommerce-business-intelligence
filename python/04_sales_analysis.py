import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path

# CREATE OUTPUT FOLDERS
Path("data/cleaned").mkdir(parents=True, exist_ok=True)
Path("reports").mkdir(parents=True, exist_ok=True)

# LOAD DATASETS
orders = pd.read_csv("data/raw/olist_orders_dataset.csv")
order_items = pd.read_csv("data/raw/olist_order_items_dataset.csv")
customers = pd.read_csv("data/raw/olist_customers_dataset.csv")

# CONVERT PURCHASE DATE
orders["order_purchase_timestamp"] = pd.to_datetime(
    orders["order_purchase_timestamp"], errors="coerce"
)

# MERGE DATASETS
sales = pd.merge(orders, order_items, on="order_id", how="inner")

sales = pd.merge(
    sales,
    customers[["customer_id", "customer_unique_id"]],
    on="customer_id",
    how="left"
)

sales = sales.dropna(subset=["order_purchase_timestamp", "customer_unique_id"])

print("Merged sales shape:", sales.shape)

# MONTHLY SALES ANALYSIS
sales["order_month"] = sales["order_purchase_timestamp"].dt.to_period("M")

monthly_sales = (
    sales.groupby("order_month")
    .agg(
        total_revenue=("price", "sum"),
        total_orders=("order_id", "nunique"),
        total_items=("order_item_id", "count"),
        unique_customers=("customer_unique_id", "nunique")
    )
    .reset_index()
)

monthly_sales["average_order_value"] = (
    monthly_sales["total_revenue"] / monthly_sales["total_orders"]
)

monthly_sales["order_month"] = monthly_sales["order_month"].astype(str)

monthly_sales.to_csv(
    "data/cleaned/monthly_sales.csv", index=False
)

print("\nMONTHLY SALES")
print(monthly_sales.head())

# CUSTOMER ACQUISITION
customer_first_purchase = (
    sales.groupby("customer_unique_id")["order_purchase_timestamp"]
    .min()
    .reset_index()
)

customer_first_purchase["acquisition_month"] = (
    customer_first_purchase["order_purchase_timestamp"].dt.to_period("M").astype(str)
)

monthly_acquisition = (
    customer_first_purchase.groupby("acquisition_month")
    .agg(new_customers=("customer_unique_id", "nunique"))
    .reset_index()
)

monthly_acquisition.to_csv(
    "data/cleaned/monthly_customer_acquisition.csv", index=False
)

print("\nMONTHLY CUSTOMER ACQUISITION")
print(monthly_acquisition.head())

# REPEAT CUSTOMER ANALYSIS
customer_orders = (
    sales.groupby("customer_unique_id")["order_id"]
    .nunique()
)

repeat_summary = pd.DataFrame({
    "customer_type": ["One-Time Customers", "Repeat Customers"],
    "total_customers": [
        int((customer_orders == 1).sum()),
        int((customer_orders > 1).sum())
    ]
})

repeat_summary["percentage"] = (
    repeat_summary["total_customers"] / customer_orders.count() * 100
)

repeat_summary.to_csv(
    "data/cleaned/repeat_customer_analysis.csv", index=False
)

print("\nREPEAT CUSTOMER ANALYSIS")
print(repeat_summary)

# COHORT ANALYSIS
sales["cohort_month"] = (
    sales.groupby("customer_unique_id")["order_month"].transform("min")
)

sales["cohort_index"] = (
    (sales["order_month"].dt.year - sales["cohort_month"].dt.year) * 12
    + sales["order_month"].dt.month
    - sales["cohort_month"].dt.month
    + 1
)

cohort_data = (
    sales.groupby(["cohort_month", "cohort_index"])["customer_unique_id"]
    .nunique()
    .reset_index()
)

cohort_table = cohort_data.pivot(
    index="cohort_month",
    columns="cohort_index",
    values="customer_unique_id"
)

cohort_table.to_csv("data/cleaned/customer_cohort.csv")

retention_table = cohort_table.divide(
    cohort_table.iloc[:, 0], axis=0
) * 100

retention_table.to_csv(
    "data/cleaned/customer_retention.csv"
)

print("\nCOHORT TABLE")
print(cohort_table.head())

print("\nRETENTION TABLE (%)")
print(retention_table.head().round(2))

# RETENTION HEATMAP
plt.figure(figsize=(16, 9))

sns.heatmap(
    retention_table,
    annot=True,
    fmt=".1f",
    cmap="YlGnBu",
    linewidths=0.5
)

plt.title("Customer Retention Cohort Analysis")
plt.xlabel("Cohort Index (Months)")
plt.ylabel("First Purchase Month")
plt.tight_layout()

plt.savefig("reports/customer_retention_heatmap.png")
plt.close()

# MONTHLY REVENUE CHART
plt.figure(figsize=(14, 6))

plt.plot(
    monthly_sales["order_month"],
    monthly_sales["total_revenue"],
    marker="o"
)

plt.title("Monthly Sales Revenue Trend")
plt.xlabel("Month")
plt.ylabel("Revenue (BRL)")
plt.xticks(rotation=90)
plt.grid(True)
plt.tight_layout()

plt.savefig("reports/monthly_sales_revenue.png")
plt.close()

print("\nSales analysis and Excel CSV exports completed successfully.")
