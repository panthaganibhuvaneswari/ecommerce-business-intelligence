import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# Load review dataset
reviews = pd.read_csv("data/raw/olist_order_reviews_dataset.csv")

# Display basic information
print("CUSTOMER REVIEW ANALYSIS")

print("\nDataset Shape:")
print(reviews.shape)

print("\nDataset Columns:")
print(reviews.columns)

print("\nFirst 5 Records:")
print(reviews.head())

print("\nMissing Values:")
print(reviews.isnull().sum())

print("\nReview Score Distribution:")
print(reviews["review_score"].value_counts().sort_index())

# CUSTOMER SATISFACTION KPIs

total_reviews = len(reviews)

average_rating = reviews["review_score"].mean()

positive_reviews = reviews[reviews["review_score"].isin([4, 5])].shape[0]

negative_reviews = reviews[reviews["review_score"].isin([1, 2])].shape[0]

neutral_reviews = reviews[reviews["review_score"] == 3].shape[0]

positive_percentage = (positive_reviews / total_reviews) * 100
negative_percentage = (negative_reviews / total_reviews) * 100
neutral_percentage = (neutral_reviews / total_reviews) * 100

print("\nCUSTOMER SATISFACTION KPIs")

print("Total Reviews:", total_reviews)
print("Average Rating:", round(average_rating, 2))

print("\nPositive Reviews (4-5):", positive_reviews)
print("Positive Review Percentage:", round(positive_percentage, 2), "%")

print("\nNegative Reviews (1-2):", negative_reviews)
print("Negative Review Percentage:", round(negative_percentage, 2), "%")

print("\nNeutral Reviews (3):", neutral_reviews)
print("Neutral Review Percentage:", round(neutral_percentage, 2), "%")

# REVIEW SCORE DISTRIBUTION CHART

score_counts = reviews["review_score"].value_counts().sort_index()

plt.figure(figsize=(8, 5))

sns.barplot(
    x=score_counts.index,
    y=score_counts.values
)

plt.title("Customer Review Score Distribution")
plt.xlabel("Review Score")
plt.ylabel("Number of Reviews")

plt.tight_layout()

plt.savefig("reports/review_score_distribution.png")

plt.close()

# MONTHLY REVIEW TREND ANALYSIS

reviews["review_creation_date"] = pd.to_datetime(
    reviews["review_creation_date"]
)

reviews["review_month"] = (
    reviews["review_creation_date"].dt.to_period("M")
)

monthly_reviews = (
    reviews.groupby("review_month")
    .size()
    .reset_index(name="total_reviews")
)

print("\nMONTHLY REVIEW TREND")
print(monthly_reviews)

# Monthly average rating
monthly_rating = (
    reviews.groupby("review_month")["review_score"]
    .mean()
    .reset_index(name="average_rating")
)

print("\nMONTHLY AVERAGE RATING")
print(monthly_rating)

# MONTHLY REVIEW TREND CHART

plt.figure(figsize=(12, 6))

plt.plot(
    monthly_reviews["review_month"].astype(str),
    monthly_reviews["total_reviews"],
    marker="o"
)

plt.title("Monthly Customer Review Trend")
plt.xlabel("Month")
plt.ylabel("Total Reviews")

plt.xticks(rotation=45)

plt.tight_layout()

plt.savefig("reports/monthly_review_trend.png")

plt.close()

# MONTHLY AVERAGE RATING CHART

plt.figure(figsize=(12, 6))

plt.plot(
    monthly_rating["review_month"].astype(str),
    monthly_rating["average_rating"],
    marker="o"
)

plt.title("Monthly Average Customer Rating")
plt.xlabel("Month")
plt.ylabel("Average Rating")

plt.ylim(1, 5)
plt.xticks(rotation=45)

plt.tight_layout()

plt.savefig("reports/monthly_average_rating.png")

plt.close()

# EXPORT REVIEW ANALYSIS RESULTS TO CSV

# 1. Review score distribution
score_distribution = (
    score_counts
    .rename_axis("review_score")
    .reset_index(name="total_reviews")
)

score_distribution.to_csv(
    "data/cleaned/review_score_distribution.csv",
    index=False
)

# 2. Monthly review count
monthly_reviews_export = monthly_reviews.copy()
monthly_reviews_export["review_month"] = (
    monthly_reviews_export["review_month"].astype(str)
)

monthly_reviews_export.to_csv(
    "data/cleaned/monthly_reviews.csv",
    index=False
)

# 3. Monthly average rating
monthly_rating_export = monthly_rating.copy()
monthly_rating_export["review_month"] = (
    monthly_rating_export["review_month"].astype(str)
)

monthly_rating_export.to_csv(
    "data/cleaned/monthly_average_rating.csv",
    index=False
)

# 4. Customer satisfaction KPI summary
review_kpis = pd.DataFrame({
    "Metric": [
        "Total Reviews",
        "Average Rating",
        "Positive Reviews",
        "Positive Review Percentage",
        "Negative Reviews",
        "Negative Review Percentage",
        "Neutral Reviews",
        "Neutral Review Percentage"
    ],
    "Value": [
        total_reviews,
        round(average_rating, 2),
        positive_reviews,
        round(positive_percentage, 2),
        negative_reviews,
        round(negative_percentage, 2),
        neutral_reviews,
        round(neutral_percentage, 2)
    ]
})

review_kpis.to_csv(
    "data/cleaned/review_kpis.csv",
    index=False
)

print("\nREVIEW ANALYSIS CSV EXPORT COMPLETED!")