USE [olist_ecommerce]
GO

/****** Nesnesi: View [dbo].[vw_cohort_base] Betik Tarihi: 2.06.2026 11:49:33 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER  VIEW [dbo].[vw_cohort_base] AS
WITH order_level AS (
    SELECT
        order_id,
        customer_unique_id,
        customer_state,
        customer_city,
        order_date,
        order_month,
        main_payment_type,
        SUM(price) AS order_revenue
    FROM vw_order_analysis
    WHERE customer_unique_id IS NOT NULL
    GROUP BY
        order_id,
        customer_unique_id,
        customer_state,
        customer_city,
        order_date,
        order_month,
        main_payment_type
),

customer_first_order AS (
    SELECT
        customer_unique_id,
        MIN(order_month) AS cohort_month
    FROM order_level
    GROUP BY customer_unique_id
)

SELECT
    ol.order_id,
    ol.customer_unique_id,
    ol.customer_state,
    ol.customer_city,
    ol.order_date,
    ol.order_month,
    cfo.cohort_month,

    DATEDIFF(
        MONTH,
        cfo.cohort_month,
        ol.order_month
    ) AS month_number,

    ol.main_payment_type,
    ol.order_revenue
FROM order_level AS ol
INNER JOIN customer_first_order AS cfo
    ON cfo.customer_unique_id = ol.customer_unique_id;
GO


