USE olist_ecommerce;
GO

/* =========================================================
   01. FINAL VIEW CHECK
   Purpose:
   Validate the main analysis view used for reporting.
========================================================= */

SELECT
    COUNT(*) AS total_view_rows,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(DISTINCT customer_unique_id) AS distinct_customers,
    SUM(price) AS final_view_revenue
FROM dbo.vw_order_analysis;
GO


/* =========================================================
   02. FACT SALES OVERVIEW CHECK
   Purpose:
   Validate the table used in Power BI Executive Overview.
========================================================= */

SELECT
    COUNT(*) AS total_fact_rows,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(DISTINCT customer_unique_id) AS distinct_customers,
    SUM(price) AS fact_sales_revenue
FROM dbo.fact_sales_overview;
GO


/* =========================================================
   03. FINAL POWER BI KPI CHECK
   Purpose:
   Validate the core dashboard KPIs.
========================================================= */

SELECT
    SUM(price) AS revenue,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(DISTINCT customer_unique_id) AS customers,
    SUM(price) / COUNT(DISTINCT order_id) AS aov,
    CAST(COUNT(DISTINCT order_id) AS FLOAT) 
        / COUNT(DISTINCT customer_unique_id) AS orders_per_customer
FROM dbo.fact_sales_overview;
GO


/* =========================================================
   04. RFM FREQUENCY DISTRIBUTION CHECK
   Purpose:
   Validate customer purchase frequency distribution.
========================================================= */

SELECT
    frequency,
    COUNT(*) AS customer_count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS customer_percentage
FROM dbo.vw_rfm_analysis
GROUP BY frequency
ORDER BY frequency;
GO


/* =========================================================
   05. RFM SEGMENT DISTRIBUTION CHECK
   Purpose:
   Validate customer segment sizes and value.
========================================================= */

SELECT
    rfm_segment,
    COUNT(DISTINCT customer_unique_id) AS customer_count,
    SUM(monetary) AS segment_monetary,
    AVG(monetary) AS avg_monetary,
    AVG(CAST(frequency AS FLOAT)) AS avg_frequency,
    AVG(CAST(recency_days AS FLOAT)) AS avg_recency
FROM dbo.vw_rfm_analysis
GROUP BY rfm_segment
ORDER BY segment_monetary DESC;
GO


/* =========================================================
   06. COHORT RETENTION CHECK
   Purpose:
   Validate active customers by cohort and month number.
========================================================= */

SELECT TOP 50
    cohort_month,
    month_number,
    COUNT(DISTINCT customer_unique_id) AS active_customers
FROM dbo.fact_cohort_base
GROUP BY
    cohort_month,
    month_number
ORDER BY
    cohort_month,
    month_number;
GO