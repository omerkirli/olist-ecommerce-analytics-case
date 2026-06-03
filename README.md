# Olist E-Commerce Analytics Case Study (SQL & Power BI)

## Project Overview

This project is an end-to-end e-commerce analytics case study built with **SQL Server** and **Power BI** using the Olist Brazilian E-commerce dataset.

The goal was to analyze sales performance, customer behavior, customer segmentation, and retention.

Instead of loading raw tables directly into Power BI, I first prepared the data in SQL Server. I created analysis views, customer-level RFM segmentation, cohort retention logic, fact tables, and validation queries before building the final dashboard.

## Live Dashboard

Power BI Dashboard: [View Live Dashboard](https://app.powerbi.com/view?r=eyJrIjoiZDY2MGJlYTAtN2Y0Ny00ODJjLTg2NWMtOWI0ZmRhZjQzYmFjIiwidCI6IjgxYWMzZmNiLTBlMzQtNDJmNS1iZThlLTdiOGQyMjg2MGUxYiIsImMiOjl9)

## Key Metrics & Data Note

The dashboard uses the imported numeric scale from the dataset and Power BI local display units.

* **Total Revenue:** 1.32B
* **Total Orders:** 96,478
* **Unique Customers:** 93,358
* **Average Order Value:** 13,704
* **Orders per Customer:** 1.03

> **Data Note:** Monetary values are kept in the imported reporting scale used in the dashboard. The main focus of this case study is not financial normalization, but the full analytics workflow: SQL modeling, validation, customer segmentation, cohort retention analysis, and business insight generation.
>
> The screenshots were exported from a Turkish Power BI environment, so some display unit labels are localized. For example, `B` means `bin` / thousand and `mlr` means billion.

## Dataset

The project uses the Olist Brazilian E-commerce public dataset.

Main tables used:

* orders
* customers
* order_items
* products
* payments
* category_translation

The dataset contains marketplace order, customer, product, payment, and category information.

## Tools Used

* SQL Server
* SQL Server Management Studio
* Power BI
* DAX
* Data modeling
* RFM analysis
* Cohort analysis
* Retention analysis

## SQL Workflow & Data Preparation

The SQL scripts were created to clean, aggregate, and structure the data into analysis-ready tables before moving to Power BI.

### `01_create_vw_order_analysis.sql`

Builds the main sales analysis layer by combining orders, customers, products, order items, category translations, and payments.

Payments were summarized at the order level before joining to reduce row duplication risk and avoid artificial revenue inflation.

This view is the main source for sales, revenue, order, customer, category, state, and payment analysis.

### `02_create_vw_rfm_analysis.sql`

Builds customer-level RFM metrics using `customer_unique_id`.

RFM means:

* Recency: how recently a customer purchased
* Frequency: how many times a customer purchased
* Monetary: how much the customer spent

Since around 97% of customers purchased only once, standard NTILE scoring for Frequency would be misleading. For this reason, Frequency scoring was created with business rules instead of forcing an even statistical distribution.

### `03_create_vw_cohort_base.sql`

Builds the base table for cohort and retention analysis.

This view identifies each customer's first purchase month and tracks future activity by `month_number`.

This structure makes it possible to analyze whether customers return after their first purchase month.

### `04_create_vw_cohort_summary.sql`

Builds a SQL-level summary of the cohort analysis.

This view calculates cohort size, active customers, and retention rate by cohort month and month number.

It was used to validate the cohort logic before building the Power BI visuals.

### `05_create_fact_tables.sql`

Creates physical fact tables from the analysis views.

The main reason was to make the Power BI model faster and more stable.

Fact tables created:

* fact_sales_overview
* fact_rfm_analysis
* fact_cohort_base

### `06_validation_checks.sql`

Contains validation queries for the main dashboard metrics and analysis outputs.

This file checks:

* revenue
* order count
* customer count
* average order value
* RFM frequency distribution
* RFM segment distribution
* cohort activity by month number

The purpose was to validate consistency between the final analysis tables and the Power BI dashboard KPIs.

## Power BI Modeling Notes

The report was built around three main analytical views:

* Executive performance
* Customer segmentation
* Retention and cohort behavior

Key modeling decisions:

* Used `DISTINCTCOUNT` for orders and customers to avoid overcounting in item-level sales data.
* Used RFM segments to create customer health and risk views.
* Used cohort month and month number logic to analyze retention over time.
* Used slicers such as customer state and payment type to make the dashboard interactive.
* Used validation queries before finalizing dashboard KPIs.

## Dashboard Pages

### 1. Executive Overview

This page gives a high-level view of business performance.

It includes:

* revenue
* orders
* customers
* average order value
* orders per customer
* monthly revenue and order trend
* top categories by revenue
* top states by revenue
* revenue by payment type

![Executive Overview](Dashboard_Screenshots/01_executive_overview.png)

### 2. Customer Segmentation & Health

This page focuses on customer value and customer health using RFM segmentation.

It includes:

* customer count by segment
* revenue by segment
* average monetary value
* average frequency
* average recency
* customer risk levels
* recommended customer actions

![Customer Segmentation & Health](Dashboard_Screenshots/02_customer_segmentation_health.png)

### 3. Retention & Cohort Analysis

This page analyzes customer retention over time.

It includes:

* cohort retention heatmap
* active customers by month number
* cohort size
* month 1, month 3, and month 6 retention
* retention trend by cohort

![Retention & Cohort Analysis](Dashboard_Screenshots/03_retention_cohort_analysis.png)

## Key Insights

* Most customers purchased only once, which shows a weak repeat purchase pattern.
* Frequency distribution was highly concentrated, with around 97% of customers having only one purchase.
* RFM segmentation helped separate new customers, high-value customers, repeat buyers, and at-risk customers.
* Cohort analysis showed that customer retention drops quickly after the first purchase month.
* The business has a strong need for retention, reactivation, and repeat purchase strategies.

## Business Recommendations

Based on the analysis:

* Create repeat purchase campaigns for one-time customers.
* Build reactivation campaigns for at-risk and hibernating customer segments.
* Focus on high-value new customers before they become inactive.
* Monitor customer retention by cohort instead of only tracking total revenue.
* Use RFM segments to create different marketing actions for different customer groups.

## Folder Structure

```text
olist-ecommerce-analytics-case/
│
├── README.md
│
├── SQL_Scripts/
│   ├── 01_create_vw_order_analysis.sql
│   ├── 02_create_vw_rfm_analysis.sql
│   ├── 03_create_vw_cohort_base.sql
│   ├── 04_create_vw_cohort_summary.sql
│   ├── 05_create_fact_tables.sql
│   └── 06_validation_checks.sql
│
├── Dashboard_Screenshots/
│   ├── 01_executive_overview.png
│   ├── 02_customer_segmentation_health.png
│   └── 03_retention_cohort_analysis.png
│
└── PowerBI/
    ├── Olist_Ecommerce_Analytics.pbix
    └── PowerBI_Dashboard_Link.txt
```

## Project Purpose

This project was created as a portfolio case study for data analytics, marketing analytics, growth, performance marketing, BI, and e-commerce analyst roles.

The main focus was not only to create a dashboard, but also to show the full process:

Raw data → SQL modeling → validation → Power BI dashboard → business insights.
