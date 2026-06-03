USE [olist_ecommerce]
GO

/****** Nesnesi: View [dbo].[vw_order_analysis] Betik Tarihi: 2.06.2026 11:53:42 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE or alter  VIEW [dbo].[vw_order_analysis] AS
WITH payment_summary AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value,
        COUNT(*) AS payment_count,
        MAX(payment_type) AS main_payment_type,
        MAX(payment_installments) AS max_payment_installments
    FROM payments
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,

    oi.order_item_id,
    oi.product_id,
    oi.price,
    oi.freight_value,

    p.product_category_name,
    ct.product_category_name_english,

    c.customer_unique_id,
    c.customer_state,
    c.customer_city,

    ps.total_payment_value,
    ps.payment_count,
    ps.main_payment_type,
    ps.max_payment_installments,

    CAST(o.order_purchase_timestamp AS date) AS order_date,

    DATEFROMPARTS(
        YEAR(o.order_purchase_timestamp),
        MONTH(o.order_purchase_timestamp),
        1
    ) AS order_month
FROM orders AS o
LEFT JOIN customers AS c
    ON c.customer_id = o.customer_id
LEFT JOIN order_items AS oi
    ON oi.order_id = o.order_id
LEFT JOIN products AS p
    ON p.product_id = oi.product_id
LEFT JOIN category_translation AS ct
    ON ct.product_category_name = p.product_category_name
LEFT JOIN payment_summary AS ps
    ON ps.order_id = o.order_id
WHERE o.order_status = 'delivered';
GO


