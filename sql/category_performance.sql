
-- Check the 10 highest-revenue product categories
SELECT TOP 10
    category_name,
    units_sold,
    total_revenue,
    average_selling_price
FROM dbo.vw_CategoryRevenue
ORDER BY total_revenue DESC;


-- INTERPRETATION:
-- Health & Beauty generated the highest revenue (R$1.26 million).
-- Watches & Gifts ranked second (R$1.21 million).
-- Bed & Bath Table sold the highest number of items (11,115).
-- Watches & Gifts had the highest average selling price (R$201.14).
-- These 10 categories represent approximately 62.36% of total revenue.