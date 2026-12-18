
-- Check the one-time and repeat customer summary
SELECT
    customer_type,
    total_customers
FROM dbo.vw_CustomerType
ORDER BY total_customers DESC;


-- INTERPRETATION:
-- 93,099 customers (96.88%) made only one purchase.
-- 2,997 customers (3.12%) made repeat purchases.
-- Repeat purchasing is relatively low.
-- This indicates an opportunity to improve customer retention.