# E-Commerce Business Intelligence & Customer Analytics

## Project Overview
This project analyzes the Brazilian E-Commerce Public Dataset by Olist to understand business performance, customer behavior, sales trends, product performance, seller performance, payment methods, delivery performance, and customer satisfaction.

The goal is to transform raw e-commerce data into meaningful business insights using Python, SQL, Excel, and Tableau.

## Tools & Technologies
- Python – Data cleaning, analysis, and visualization
- Pandas & NumPy – Data manipulation
- Matplotlib & Seaborn – Data visualization
- MySQL – Data storage and SQL analysis
- Microsoft Excel – PivotTables, KPI calculations, and dashboard
- Tableau – Interactive business intelligence dashboard
- Git & GitHub – Version control

## Dataset
**Source:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)

The dataset contains information about customers, orders, order items, products, sellers, payments, reviews, and geolocation.

**Analysis Period:** September 2016 – October 2018

## Project Analysis

### 1. Customer Analysis
- Analyzed customer distribution across Brazilian states and cities.
- Identified states with the highest customer concentration.
- Examined customer purchasing patterns.

### 2. Order Analysis
- Analyzed order status and monthly order trends.
- Evaluated delivery performance.
- Identified early, late, and on-time deliveries.

### 3. Sales Analysis
- Calculated total revenue and Average Order Value (AOV).
- Identified monthly sales trends.
- Analyzed repeat customers and customer retention.

### 4. Product Analysis
- Identified top-performing product categories.
- Compared category revenue, order volume, and average item price.

### 5. Seller Analysis
- Evaluated seller performance based on revenue, orders, and items sold.
- Identified top-performing sellers.

### 6. Payment Analysis
- Analyzed payment methods and transaction values.
- Examined installment payment patterns.

### 7. Review Analysis
- Analyzed customer review scores.
- Evaluated customer satisfaction and monthly rating trends.

## Key Business Insights

- Total revenue generated: **R$13.59 Million**
- Total unique orders: **98,666**
- Average Order Value: **R$137.75**
- Average customer review rating: **4.09 / 5**
- November 2017 recorded the highest monthly revenue.
- Health & Beauty was the highest-revenue product category.
- Credit card was the most frequently used payment method.
- Approximately 91.89% of orders with valid delivery dates were delivered early.

## Dashboards

### Excel Dashboard
The Excel dashboard presents key performance indicators and business analysis through charts and summary metrics.

### Tableau Dashboard
The Tableau dashboard includes:
- Total Revenue
- Total Orders
- Average Order Value
- Average Customer Rating
- Monthly Revenue Trend
- Monthly Orders Trend
- Top 10 Product Categories
- Top 10 Sellers
- Customer Review Distribution

## Dashboard Screenshots

### Excel Dashboard

![Excel Dashboard](reports/Ecommerce_Business_Intelligence_Dashboard.png)

### Tableau Dashboard

![Tableau Dashboard](reports/E-Commerce%20Business%20Intelligence%20Dashboard.png)

## Project Structure

```text
ecommerce_analytics/
│
├── data/
│   ├── raw/
│   └── cleaned/
│
├── python/
│
├── sql/
│
├── excel/
│   ├── raw/
│   ├── cleaned/
│   └── dashboard/
│
├── tableau/
│
├── reports/
│
└── README.md

## Important Metric Definitions

- **Revenue:** Sum of order item prices; excludes freight charges.
- **AOV:** Total item revenue divided by unique orders.
- **Repeat Customer Rate:** Percentage of customers who placed more than one order.
- **Delivery Performance:** Calculated using the difference between actual delivery date and estimated delivery date.

## Conclusion

This project demonstrates an end-to-end data analytics workflow, from raw data exploration and cleaning to SQL analysis, Excel reporting, and Tableau dashboard development. It highlights how data can support business decisions related to sales, customers, products, sellers, and customer satisfaction.

## Author

**Panthagani Bhuvaneswari**
