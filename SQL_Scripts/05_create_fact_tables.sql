USE olist_ecommerce;
GO

DROP TABLE IF EXISTS dbo.fact_cohort_base;
GO

SELECT
    *
INTO dbo.fact_cohort_base
FROM dbo.vw_cohort_base;
GO


DROP TABLE IF EXISTS dbo.fact_rfm_analysis;
GO

SELECT
    *
INTO dbo.fact_rfm_analysis
FROM dbo.vw_rfm_analysis;
GO


DROP TABLE IF EXISTS dbo.fact_sales_overview;
GO

SELECT
    *
INTO dbo.fact_sales_overview
FROM dbo.vw_order_analysis;
GO