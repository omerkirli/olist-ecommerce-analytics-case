USE [olist_ecommerce]
GO

/****** Nesnesi: View [dbo].[vw_cohort_summary] Betik Tarihi: 2.06.2026 11:53:08 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE or alter  VIEW [dbo].[vw_cohort_summary] AS
WITH cohort_size AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS cohort_customers
    FROM vw_cohort_base
    WHERE month_number = 0
    GROUP BY cohort_month
),

cohort_activity AS (
    SELECT
        cohort_month,
        order_month,
        month_number,
        COUNT(DISTINCT customer_unique_id) AS active_customers
    FROM vw_cohort_base
    GROUP BY
        cohort_month,
        order_month,
        month_number
)

SELECT
    ca.cohort_month,
    ca.order_month,
    ca.month_number,
    cs.cohort_customers,
    ca.active_customers,
    CAST(
        ca.active_customers * 1.0 / cs.cohort_customers
        AS DECIMAL(10,4)
    ) AS retention_rate
FROM cohort_activity AS ca
INNER JOIN cohort_size AS cs
    ON cs.cohort_month = ca.cohort_month;
GO


