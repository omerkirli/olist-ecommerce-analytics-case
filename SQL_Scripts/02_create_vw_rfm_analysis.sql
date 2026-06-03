USE [olist_ecommerce]
GO

/****** Nesnesi: View [dbo].[vw_rfm_analysis] Betik Tarihi: 2.06.2026 11:54:14 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE  or alter VIEW [dbo].[vw_rfm_analysis] AS
WITH order_level AS (
    SELECT
        order_id,
        customer_unique_id,
        customer_state,
        customer_city,
        main_payment_type,
        order_date,
        SUM(price) AS order_revenue
    FROM dbo.vw_order_analysis
    WHERE customer_unique_id IS NOT NULL
    GROUP BY
        order_id,
        customer_unique_id,
        customer_state,
        customer_city,
        main_payment_type,
        order_date
),

customer_rfm AS (
    SELECT
        customer_unique_id,

        MAX(order_date) AS last_order_date,

        DATEDIFF(
            DAY,
            MAX(order_date),
            (SELECT MAX(order_date) FROM order_level)
        ) AS recency_days,

        COUNT(DISTINCT order_id) AS frequency,

        SUM(order_revenue) AS monetary
    FROM order_level
    GROUP BY customer_unique_id
),

latest_customer_info AS (
    SELECT
        customer_unique_id,
        customer_state,
        customer_city,
        main_payment_type
    FROM (
        SELECT
            customer_unique_id,
            customer_state,
            customer_city,
            main_payment_type,
            order_date,
            order_id,
            ROW_NUMBER() OVER (
                PARTITION BY customer_unique_id
                ORDER BY order_date DESC, order_id DESC
            ) AS rn
        FROM order_level
    ) x
    WHERE rn = 1
),

rfm_scores AS (
    SELECT
        r.customer_unique_id,
        i.customer_state,
        i.customer_city,
        i.main_payment_type,
        r.last_order_date,
        r.recency_days,
        r.frequency,
        r.monetary,

        NTILE(5) OVER (ORDER BY r.recency_days DESC) AS r_score,

        CASE
            WHEN r.frequency = 1 THEN 1
            WHEN r.frequency = 2 THEN 3
            WHEN r.frequency >= 3 THEN 5
        END AS f_score,

        NTILE(5) OVER (ORDER BY r.monetary ASC) AS m_score
    FROM customer_rfm r
    LEFT JOIN latest_customer_info i
        ON r.customer_unique_id = i.customer_unique_id
)

SELECT
    customer_unique_id,
    customer_state,
    customer_city,
    main_payment_type,
    last_order_date,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CONCAT(r_score, f_score, m_score) AS rfm_cell,

    CASE
    WHEN r_score >= 4 AND f_score >= 3 AND m_score >= 4
        THEN 'Champions'

    WHEN r_score >= 3 AND f_score >= 3
        THEN 'Loyal / Repeat Buyers'

    WHEN r_score >= 4 AND f_score = 1 AND m_score >= 4
        THEN 'High Value New Customers'

    WHEN r_score >= 4 AND f_score = 1
        THEN 'New Customers'

    WHEN r_score = 3 AND f_score = 1 AND m_score >= 3
        THEN 'Promising One-Time Buyers'

    WHEN r_score BETWEEN 2 AND 3 AND f_score = 1 AND m_score >= 4
        THEN 'Need Activation - High Value'

    WHEN r_score BETWEEN 2 AND 3
        THEN 'Need Activation'

    WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 4
        THEN 'At Risk Valuable Customers'

    WHEN r_score <= 2 AND f_score >= 3
        THEN 'At Risk Repeat Buyers'

    WHEN r_score <= 2 AND f_score = 1 AND m_score >= 4
        THEN 'High Value One-Time Buyers'

    ELSE 'Hibernating One-Time Buyers'
END AS rfm_segment
FROM rfm_scores;
GO


