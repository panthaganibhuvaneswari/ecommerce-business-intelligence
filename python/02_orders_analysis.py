import pandas as pd
import numpy as np

# Load orders dataset
df = pd.read_csv("data/raw/olist_orders_dataset.csv")

# First 5 records
print("\nFIRST 5 RECORDS")
print(df.head())

# Dataset shape
print("\nDATASET SHAPE")
print(df.shape)

# Dataset information
print("\nDATASET INFORMATION")
df.info()

# Missing values
print("\nMISSING VALUES")
print(df.isnull().sum())

# Order status count
print("\nORDER STATUS")
print(df["order_status"].value_counts())

# Unique order count
print("\nTOTAL ORDERS")
print(df["order_id"].nunique())

# Duplicate records
print("\nDUPLICATE RECORDS")
print(df.duplicated().sum())

# INVESTIGATE MISSING VALUES BY ORDER STATUS

print("\n--- MISSING VALUES BY ORDER STATUS ---")

missing_analysis = df.groupby("order_status").agg(
    total_orders=("order_id", "count"),
    missing_approval=("order_approved_at",
                      lambda x: x.isnull().sum()),
    missing_carrier_date=("order_delivered_carrier_date",
                          lambda x: x.isnull().sum()),
    missing_delivery_date=("order_delivered_customer_date",
                           lambda x: x.isnull().sum())
)

print(missing_analysis)

# INVESTIGATE DELIVERED ORDERS WITH MISSING DELIVERY DATES

print("\n--- DELIVERED ORDERS WITH MISSING DELIVERY DATES ---")

delivered_missing = df[
    (df["order_status"] == "delivered") &
    (df["order_delivered_customer_date"].isnull())
]

print(delivered_missing[
    [
        "order_id",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date"
    ]
])

print("\nTOTAL DELIVERED ORDERS WITH MISSING DELIVERY DATE:")
print(len(delivered_missing))

# CONVERT STRING COLUMNS TO DATETIME

date_columns = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date"
]

for column in date_columns:
    df[column] = pd.to_datetime(df[column], errors="coerce")

# Check updated data types
print("\n--- UPDATED DATA TYPES ---")
print(df[date_columns].dtypes)

# Check missing dates after conversion
print("\n--- MISSING DATES AFTER CONVERSION ---")
print(df[date_columns].isnull().sum())

# Check purchase date range
print("\n--- ORDER PURCHASE DATE RANGE ---")
print("First Order:", df["order_purchase_timestamp"].min())
print("Last Order:", df["order_purchase_timestamp"].max())

# DELIVERY PERFORMANCE ANALYSIS

# Select delivered orders with valid delivery dates
delivered_df = df[
    (df["order_status"] == "delivered") &
    (df["order_delivered_customer_date"].notna())
].copy()

# Compare calendar dates, ignoring time of day
actual_date = delivered_df[
    "order_delivered_customer_date"
].dt.normalize()

estimated_date = delivered_df[
    "order_estimated_delivery_date"
].dt.normalize()

# Calculate delivery delay in days
delivered_df["delivery_delay_days"] = (
    actual_date - estimated_date
).dt.days

# Classify delivery performance
delivered_df["delivery_performance"] = np.select(
    [
        delivered_df["delivery_delay_days"] < 0,
        delivered_df["delivery_delay_days"] == 0,
        delivered_df["delivery_delay_days"] > 0
    ],
    [
        "Early",
        "On Time",
        "Late"
    ],
    default="Unknown"
)

# Count delivery performance
print("\n--- DELIVERY PERFORMANCE ---")
print(delivered_df["delivery_performance"].value_counts())

# Calculate percentages
print("\n--- DELIVERY PERFORMANCE PERCENTAGE ---")
print(
    (delivered_df["delivery_performance"]
     .value_counts(normalize=True) * 100).round(2)
)

# Average delivery time
delivered_df["delivery_days"] = (
    delivered_df["order_delivered_customer_date"] -
    delivered_df["order_purchase_timestamp"]
).dt.total_seconds() / (24 * 60 * 60)

print("\n--- AVERAGE DELIVERY TIME ---")
print(round(delivered_df["delivery_days"].mean(), 2), "days")

# LATE DELIVERY ANALYSIS

late_orders = delivered_df[
    delivered_df["delivery_delay_days"] > 0
]

print("\n--- LATE DELIVERY ANALYSIS ---")

print("Total Late Orders:", len(late_orders))

print(
    "Average Delay:",
    round(late_orders["delivery_delay_days"].mean(), 2),
    "days"
)

print(
    "Maximum Delay:",
    late_orders["delivery_delay_days"].max(),
    "days"
)

print(
    "Minimum Delay:",
    late_orders["delivery_delay_days"].min(),
    "days"
)

# MONTHLY ORDER TREND ANALYSIS

print("\n--- MONTHLY ORDER TREND ---")

# Extract year and month from purchase timestamp
df["order_month"] = (
    df["order_purchase_timestamp"].dt.to_period("M")
)

# Count orders month-wise
monthly_orders = (
    df.groupby("order_month")["order_id"]
    .nunique()
)

print(monthly_orders)

# Identify highest and lowest order months
print("\n--- HIGHEST ORDER MONTH ---")
print(monthly_orders.idxmax(), "-", monthly_orders.max(), "orders")

print("\n--- LOWEST ORDER MONTH ---")
print(monthly_orders.idxmin(), "-", monthly_orders.min(), "orders")

# MONTHLY ORDER TREND VISUALIZATION

import matplotlib.pyplot as plt

# Fill missing months with zero orders
monthly_orders = monthly_orders.reindex(
    pd.period_range(
        start=monthly_orders.index.min(),
        end=monthly_orders.index.max(),
        freq="M"
    ),
    fill_value=0
)

plt.figure(figsize=(14, 6))

monthly_orders.plot(kind="line", marker="o")

plt.title("Monthly Order Trend")
plt.xlabel("Month")
plt.ylabel("Number of Orders")
plt.xticks(rotation=45)
plt.grid(True)

plt.tight_layout()

plt.savefig("reports/monthly_order_trend.png")

#plt.show()

# ORDER STATUS ANALYSIS

print("\n--- ORDER STATUS ANALYSIS ---")

status_counts = df["order_status"].value_counts()

print(status_counts)

print("\n--- ORDER STATUS PERCENTAGE ---")

status_percentage = (
    df["order_status"].value_counts(normalize=True) * 100
)

print(status_percentage.round(2))

# Calculate cancellation rate
cancellation_rate = (
    (df["order_status"] == "canceled").sum()
    / len(df)
) * 100

print("\n--- CANCELLATION RATE ---")
print(round(cancellation_rate, 2), "%")

# ORDER STATUS PIE CHART

plt.figure(figsize=(9, 7))

status_counts.plot(
    kind="pie",
    autopct="%1.1f%%",
    startangle=90
)

plt.title("Order Status Distribution")
plt.ylabel("")

plt.tight_layout()

plt.savefig("reports/order_status_distribution.png")

# DISPLAY GRAPH AT THE END
plt.show()
