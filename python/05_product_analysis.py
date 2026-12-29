
import pandas as pd
import matplotlib.pyplot as plt

# LOAD DATASETS

order_items = pd.read_csv("data/raw/olist_order_items_dataset.csv")

products = pd.read_csv("data/raw/olist_products_dataset.csv")

category_translation = pd.read_csv(
    "data/raw/product_category_name_translation.csv"
)

# MERGE ORDER ITEMS WITH PRODUCTS

product_sales = pd.merge(
    order_items,
    products,
    on="product_id",
    how="left"
)

# MERGE CATEGORY TRANSLATION

product_sales = pd.merge(
    product_sales,
    category_translation,
    on="product_category_name",
    how="left"
)

# HANDLE MISSING CATEGORY NAMES

product_sales["product_category_name_english"] = (
    product_sales["product_category_name_english"]
    .fillna("Unknown")
)

print("\n--- PRODUCT SALES DATASET ---")
print(product_sales.shape)

# CATEGORY-WISE ANALYSIS

category_analysis = (
    product_sales.groupby("product_category_name_english")
    .agg(
        total_revenue=("price", "sum"),
        total_orders=("order_id", "nunique"),
        total_items=("order_item_id", "count"),
        average_price=("price", "mean")
    )
    .reset_index()
)

# SORT BY REVENUE

category_analysis = category_analysis.sort_values(
    by="total_revenue",
    ascending=False
)

print("\n--- TOP 10 PRODUCT CATEGORIES BY REVENUE ---")
print(category_analysis.head(10).round(2))

# SAVE ANALYSIS

category_analysis.to_csv(
    "data/cleaned/category_analysis.csv",
    index=False
)

# TOP 10 CATEGORY REVENUE CHART

top_10 = category_analysis.head(10)

plt.figure(figsize=(12, 7))

plt.barh(
    top_10["product_category_name_english"],
    top_10["total_revenue"]
)

plt.title("Top 10 Product Categories by Revenue")
plt.xlabel("Revenue (R$)")
plt.ylabel("Product Category")

plt.gca().invert_yaxis()

plt.tight_layout()

plt.savefig("reports/top_10_product_categories.png")

plt.show()
