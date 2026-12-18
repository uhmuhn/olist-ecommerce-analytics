# Olist E-Commerce Analytics

## Project Overview
An end-to-end e-commerce analytics project using the Olist Brazilian E-Commerce Public Dataset (2016–2018). The project explores sales performance, customer purchasing behaviour, product categories, and delivery operations using SQL and Power BI.

## Business Objectives
- Analyse overall sales and order trends.
- Identify top-performing product categories.
- Understand customer purchase frequency and repeat purchasing.
- Segment customers using RFM analysis.
- Evaluate delivery performance and delays.
- Identify opportunities to improve customer retention and business performance.

## Tools & Technologies
- **SQL Server:** Data querying, aggregations, joins, CTEs, window functions, and analytical views.
- **Power BI:** Interactive dashboards and business visualisations.
- **Python:** Data understanding and exploratory data analysis.
- **Excel:** Supporting data inspection and preparation.

## Dataset
Olist Brazilian E-Commerce Public Dataset.

The dataset contains information about orders, customers, products, sellers, payments, and reviews from Brazil's e-commerce marketplace.

## Project Structure
```text
Project_4_Olist_Ecommerce_Analytics/
│
├── create database.sql
├── README.md
├── data/
│   ├── raw/
│   └── processed/
├── notebooks/
├── sql/
│   ├── category_performance.sql
│   ├── customer_purchase_frequency.sql
│   ├── repeat_purchase_rate.sql
│   ├── delivery_performance.sql
│   └── delivery_status_breakdown.sql
└── powerbi/
    └── Olist_Ecommerce_Analytics.pbix
```

## Key Business Findings

- **Total Orders:** 99,441
- **Unique Customers:** 96,096
- **Delivered Orders:** 96,478
- **Merchandise Revenue:** R$13.59 million
- **Average Order Value:** R$137.75
- **Repeat Purchase Rate:** 3.12%
- **Average Delivery Time:** 12.50 days (SQL analysis)

### Product Performance
- Health & Beauty generated the highest merchandise revenue.
- Watches & Gifts recorded the highest average selling price.
- Bed & Bath Table recorded the highest number of items sold.
- The top 10 product categories contributed approximately 62.36% of merchandise revenue.

### Customer Intelligence
- 93,099 customers made only one purchase.
- 2,997 customers made repeat purchases.
- RFM analysis identified Champions, Loyal Customers, Potential Customers, and At Risk customers.
- Champions contributed approximately 39.33% of customer revenue in the RFM analysis.

### Delivery Performance
- 88,644 recorded deliveries were on time or early.
- 7,826 recorded deliveries were late.
- Approximately 91.9% of recorded deliveries were on time or early.

## Power BI Dashboard

The interactive dashboard contains three report pages:

1. **Business Overview:** Sales KPIs, monthly order trends, monthly revenue trends, and category revenue.
2. **Customer Intelligence:** Customer purchase frequency, repeat purchase rate, and customer distribution.
3. **Product & Operations:** Category revenue and delivery performance.

## Limitations
- The dataset represents historical transactions from 2016–2018 and does not reflect current marketplace performance.
- Merchandise revenue is calculated from item prices and excludes freight charges.
- RFM monetary values represent historical customer spending, not predicted lifetime value.
- Delivery performance figures are based on SQL calculations; a discrepancy with the initial Python analysis remains under investigation.

## Conclusion
This project demonstrates how SQL, Python, and Power BI can be combined to transform raw e-commerce data into actionable business insights, with a focus on sales performance, customer intelligence, and operational efficiency.