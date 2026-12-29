
import pandas as pd
import matplotlib.pyplot as plt

# LOAD DATASETS

order_items = pd.read_csv("data/raw/olist_order_items_dataset.csv")

sellers = pd.read_csv("data/raw/olist_sellers_dataset.csv")

# MERGE DATASETS

seller_sales = pd.merge(
    order_items,
    sellers,
    on="seller_id",
    how="left"
)

print("\n--- SELLER SALES DATASET ---")
print(seller_sales.shape)

# SELLER-WISE ANALYSIS

seller_analysis = (
    seller_sales.groupby("seller_id")
    .agg(
        total_revenue=("price", "sum"),
        total_orders=("order_id", "nunique"),
        total_items=("order_item_id", "count"),
        average_price=("price", "mean")
    )
    .reset_index()
)

# SORT BY REVENUE

seller_analysis = seller_analysis.sort_values(
    by="total_revenue",
    ascending=False
)

print("\n--- TOP 10 SELLERS BY REVENUE ---")
print(seller_analysis.head(10).round(2))

# SAVE ANALYSIS

seller_analysis.to_csv(
    "data/cleaned/seller_analysis.csv",
    index=False
)

# TOP 10 SELLERS CHART

top_10 = seller_analysis.head(10)

plt.figure(figsize=(12, 7))

plt.barh(
    top_10["seller_id"],
    top_10["total_revenue"]
)

plt.title("Top 10 Sellers by Revenue")
plt.xlabel("Revenue (R$)")
plt.ylabel("Seller ID")

plt.gca().invert_yaxis()

plt.tight_layout()

plt.savefig("reports/top_10_sellers_performance.png")

plt.show()
