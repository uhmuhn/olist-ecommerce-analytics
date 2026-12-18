
-- Display delivery performance metrics
SELECT *
FROM dbo.vw_DeliveryPerformance;


-- INTERPRETATION:
-- 96,470 delivered orders had recorded delivery dates.
-- Average delivery time was 12.50 days.
-- 7,826 orders were delivered late.
-- 88,644 orders arrived on time or early.
-- Delivery performance can be improved by reducing late deliveries.