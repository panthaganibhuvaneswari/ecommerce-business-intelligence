
import pandas as pd
import matplotlib.pyplot as plt

# LOAD PAYMENT DATASET

payments = pd.read_csv(
    "data/raw/olist_order_payments_dataset.csv"
)

print("\n--- PAYMENT DATASET ---")
print(payments.shape)

print("\n--- FIRST 5 RECORDS ---")
print(payments.head())

print("\n--- MISSING VALUES ---")
print(payments.isnull().sum())

# PAYMENT TYPE ANALYSIS

payment_analysis = (
    payments.groupby("payment_type")
    .agg(
        total_transactions=("order_id", "count"),
        total_orders=("order_id", "nunique"),
        total_payment=("payment_value", "sum"),
        average_payment=("payment_value", "mean")
    )
    .reset_index()
)

payment_analysis = payment_analysis.sort_values(
    by="total_payment",
    ascending=False
)

print("\n--- PAYMENT TYPE ANALYSIS ---")
print(payment_analysis.round(2))

# INSTALLMENT ANALYSIS

installment_analysis = (
    payments.groupby("payment_installments")
    .agg(
        total_transactions=("order_id", "count"),
        total_payment=("payment_value", "sum")
    )
    .reset_index()
    .sort_values("payment_installments")
)

print("\n--- INSTALLMENT ANALYSIS ---")
print(installment_analysis)

# SAVE RESULTS

payment_analysis.to_csv(
    "data/cleaned/payment_analysis.csv",
    index=False
)

installment_analysis.to_csv(
    "data/cleaned/installment_analysis.csv",
    index=False
)

# PAYMENT METHOD CHART

plt.figure(figsize=(10, 6))

plt.bar(
    payment_analysis["payment_type"],
    payment_analysis["total_payment"]
)

plt.title("Total Payment Value by Payment Type")
plt.xlabel("Payment Type")
plt.ylabel("Total Payment Value (R$)")

plt.tight_layout()

plt.savefig("reports/payment_type_analysis.png")

plt.show()
