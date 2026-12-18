USE OlistEcommerce;
GO


/* =========================================
   SECTION 1: DATABASE VERIFICATION
   ========================================= */

-- Check row counts of all eight tables
SELECT 'orders' AS TableName, COUNT(*) AS TotalRows FROM dbo.orders
UNION ALL
SELECT 'customers', COUNT(*) FROM dbo.customers
UNION ALL
SELECT 'order_items', COUNT(*) FROM dbo.order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM dbo.payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM dbo.reviews
UNION ALL
SELECT 'products', COUNT(*) FROM dbo.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM dbo.sellers
UNION ALL
SELECT 'category_translation', COUNT(*) FROM dbo.category_translation;
GO

/* =========================================
   SECTION 2: CATEGORY TABLE VALIDATION
   ========================================= */

-- Preview categories

SELECT TOP 5 *
FROM dbo.category_translation;

--Check the total and duplicate rows
SELECT COUNT(*) AS TotalRows,
       COUNT(DISTINCT product_category_name) AS UniqueCategories
FROM dbo.category_translation;


-- Check unwanted header row
SELECT *
FROM dbo.category_translation
WHERE product_category_name IS NULL
   OR product_category_name = ''
   OR product_category_name = 'product_category_name';

DELETE FROM dbo.category_translation
WHERE product_category_name = 'product_category_name';

-- Remove unwanted header row (already executed)
-- DELETE FROM dbo.category_translation
-- WHERE product_category_name = 'product_category_name';

-- Verify final row count

SELECT COUNT(*) AS TotalRows
FROM dbo.category_translation;



/* =========================================
   SECTION 3: ORDER STATUS ANALYSIS
   ========================================= */

-- Count orders by status
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM dbo.orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Step 49: Analyse monthly order trends

SELECT
    -- Extract the year from the purchase date
    YEAR(order_purchase_timestamp) AS order_year,

    -- Extract the month from the purchase date
    MONTH(order_purchase_timestamp) AS order_month,

    -- Count the total orders placed in each month
    COUNT(*) AS total_orders

FROM dbo.orders

-- Group orders by year and month
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp)

-- Arrange results from oldest to newest
ORDER BY
    order_year,
    order_month;

-- Step 50: Calculate monthly merchandise revenue

SELECT
    -- Extract the year from the purchase date
    YEAR(o.order_purchase_timestamp) AS order_year,

    -- Extract the month from the purchase date
    MONTH(o.order_purchase_timestamp) AS order_month,

    -- Calculate total merchandise revenue
    SUM(oi.price) AS monthly_revenue

FROM dbo.orders AS o

-- Connect each order with its purchased products
INNER JOIN dbo.order_items AS oi
    ON o.order_id = oi.order_id

-- Group revenue by year and month
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)

-- Display months in chronological order
ORDER BY
    order_year,
    order_month;

-- Step 51: Display monthly revenue with two decimal places

SELECT
    -- Extract the year from the order date
    YEAR(o.order_purchase_timestamp) AS order_year,

    -- Extract the month from the order date
    MONTH(o.order_purchase_timestamp) AS order_month,

    -- Calculate revenue and round it to two decimal places
    CAST(SUM(oi.price) AS DECIMAL(15, 2)) AS monthly_revenue

FROM dbo.orders AS o

-- Join orders with their purchased items
INNER JOIN dbo.order_items AS oi
    ON o.order_id = oi.order_id

-- Group revenue by year and month
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)

-- Sort results chronologically
ORDER BY
    order_year,
    order_month;



-- =====================================================
-- STEP 52: CALCULATE AVERAGE ORDER VALUE (AOV)
-- =====================================================

-- CONCEPT: CTE (COMMON TABLE EXPRESSION)
-- WITH creates a temporary named result that can be
-- used by the main query immediately after it.
-- Here, OrderRevenue stores the total revenue of each order.

WITH OrderRevenue AS (

    SELECT
        -- Select the unique order ID
        order_id,

        -- SUM() adds the prices of all products in each order
        -- This gives us the total merchandise value per order
        SUM(price) AS order_revenue

    FROM dbo.order_items

    -- GROUP BY combines all product rows belonging to the same order
    GROUP BY order_id

)

-- MAIN QUERY: Calculate the average value of all orders
SELECT

    -- AVG() calculates the mean order revenue
    -- CAST() converts the result into a decimal with 2 digits
    -- after the decimal point
    CAST(AVG(order_revenue) AS DECIMAL(10, 2))
        AS average_order_value

FROM OrderRevenue;

-- EXPECTED OUTPUT:
-- One value representing the average merchandise revenue per order.
-- Freight charges are excluded.


-- =====================================================
-- STEP 53: TOP 10 PRODUCT CATEGORIES BY REVENUE
-- =====================================================

-- CONCEPT: JOIN
-- JOIN combines rows from related tables using a common column.
-- Here, we connect order_items with products using product_id.

SELECT TOP 10

    -- Get the product category from the products table
    p.product_category_name,

    -- SUM() adds the prices of all items in each category
    -- CAST() formats the revenue to 2 decimal places
    CAST(SUM(oi.price) AS DECIMAL(15, 2)) AS total_revenue

FROM dbo.order_items AS oi

-- Connect each order item to its product details
INNER JOIN dbo.products AS p
    ON oi.product_id = p.product_id

-- GROUP BY combines products belonging to the same category
GROUP BY p.product_category_name

-- ORDER BY sorts categories from highest to lowest revenue
-- DESC means descending order
ORDER BY total_revenue DESC;

-- TOP 10 returns only the ten highest-revenue categories.
-- Revenue represents merchandise prices, excluding freight.


-- =====================================================
-- STEP 54: TOP 10 CATEGORIES WITH ENGLISH NAMES
-- =====================================================

-- CONCEPT: MULTIPLE JOINS
-- We can join more than two tables in one SQL query.
-- First, order_items connects to products through product_id.
-- Then, products connects to category_translation through
-- product_category_name.

SELECT TOP 10

    -- Display the English category name instead of Portuguese
    ct.product_category_name_english AS product_category,

    -- Calculate total merchandise revenue for each category
    CAST(SUM(oi.price) AS DECIMAL(15, 2)) AS total_revenue

FROM dbo.order_items AS oi

-- Get product details, including their category
INNER JOIN dbo.products AS p
    ON oi.product_id = p.product_id

-- Translate Portuguese category names into English
INNER JOIN dbo.category_translation AS ct
    ON p.product_category_name = ct.product_category_name

-- Combine all items belonging to the same English category
GROUP BY ct.product_category_name_english

-- Sort categories from highest to lowest revenue
ORDER BY total_revenue DESC;

-- TOP 10 displays only the ten highest-revenue categories.
-- INNER JOIN excludes products with missing or untranslated categories.


-- =====================================================
-- STEP 55: PAYMENT METHOD ANALYSIS
-- =====================================================

SELECT

    -- Display the payment method (credit card, boleto, etc.)
    payment_type,

    -- COUNT(*) counts the number of payment records
    -- An order can have multiple payment records
    COUNT(*) AS total_transactions,

    -- SUM() adds all payment values for each payment method
    -- CAST() formats the result to two decimal places
    CAST(SUM(payment_value) AS DECIMAL(15, 2)) AS total_payment_value,

    -- AVG() calculates the average value per payment record
    CAST(AVG(payment_value) AS DECIMAL(10, 2)) AS average_payment_value

FROM dbo.payments

-- GROUP BY combines payment records belonging to the same method
GROUP BY payment_type

-- Sort payment methods by total payment value, highest first
ORDER BY total_payment_value DESC;

-- IMPORTANT:
-- COUNT(*) represents payment records, not unique orders.
-- One order may have multiple payment records.
-- Payment value can include freight charges, unlike merchandise revenue.


-- =====================================================
-- STEP 56: DELIVERY PERFORMANCE ANALYSIS
-- =====================================================

SELECT

    -- COUNT(*) counts all successfully delivered orders
    COUNT(*) AS total_delivered_orders,

    -- DATEDIFF() calculates the number of days between
    -- purchase and actual delivery for each order.
    -- AVG() calculates the average delivery time.
    CAST(
        AVG(
            CAST(
                DATEDIFF(
                    DAY,
                    order_purchase_timestamp,
                    order_delivered_customer_date
                ) AS DECIMAL(10, 2)
            )
        ) AS DECIMAL(10, 2)
    ) AS average_delivery_days,

    -- CASE checks whether an order was delivered after
    -- its estimated delivery date.
    -- SUM() counts all orders where this condition is true.
    SUM(
        CASE
            WHEN order_delivered_customer_date >
                 order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_deliveries,

    -- Count orders delivered on or before the estimated date
    SUM(
        CASE
            WHEN order_delivered_customer_date <=
                 order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS on_time_or_early_deliveries

FROM dbo.orders

-- WHERE filters out cancelled, pending and undelivered orders.
-- Only orders with an actual delivery date are included.
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- DATEDIFF() measures the difference in calendar days.
-- CASE allows us to count records based on conditions.
-- ELSE 0 ensures that orders not matching a condition
-- do not contribute to that count.



-- =====================================================
-- STEP 57: CUSTOMER REPEAT-PURCHASE ANALYSIS
-- =====================================================

-- CONCEPT: CTE (COMMON TABLE EXPRESSION)
-- A CTE creates a temporary named result for the next query.
-- Here, CustomerOrders calculates how many orders each
-- unique customer placed during the dataset period.

WITH CustomerOrders AS (

    SELECT

        -- customer_unique_id identifies the actual customer
        -- across potentially different customer_id records.
        c.customer_unique_id,

        -- COUNT() calculates the number of orders per customer.
        COUNT(o.order_id) AS total_orders

    FROM dbo.customers AS c

    -- JOIN connects customer records to their orders.
    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    -- GROUP BY creates one row for each unique customer.
    GROUP BY c.customer_unique_id
)

-- MAIN QUERY: Divide customers into one-time and repeat buyers.
SELECT

    -- CASE checks whether a customer placed more than one order.
    -- Customers with more than one order are repeat customers.
    CASE
        WHEN total_orders > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS customer_type,

    -- COUNT(*) counts the number of customers in each group.
    COUNT(*) AS total_customers

-- Read the customer-level order counts from the CTE.
FROM CustomerOrders

-- GROUP BY combines customers into the two customer types.
GROUP BY
    CASE
        WHEN total_orders > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END

-- Display the larger customer group first.
ORDER BY total_customers DESC;

-- IMPORTANT:
-- We use customer_unique_id instead of customer_id because
-- customer_id can differ across orders belonging to the same person.
-- This measures repeat purchasing within the available dataset period,
-- not lifetime retention.



-- =====================================================
-- STEP 58: AVERAGE ORDERS PER CUSTOMER
-- =====================================================

-- CONCEPT: CTE (COMMON TABLE EXPRESSION)
-- First, calculate the total number of orders placed
-- by each unique customer.

WITH CustomerOrders AS (

    SELECT

        -- Identify each actual customer
        c.customer_unique_id,

        -- Count the orders placed by that customer
        COUNT(o.order_id) AS total_orders

    FROM dbo.customers AS c

    -- Connect customers to their orders using customer_id
    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    -- Create one record per unique customer
    GROUP BY c.customer_unique_id
)

-- MAIN QUERY: Calculate customer purchase frequency
SELECT

    -- Count the total number of unique customers
    COUNT(*) AS total_customers,

    -- Calculate the total number of orders across customers
    SUM(total_orders) AS total_orders,

    -- AVG() calculates the mean number of orders per customer
    -- CAST() formats the result to two decimal places
    CAST(AVG(CAST(total_orders AS DECIMAL(10, 2)))
         AS DECIMAL(10, 2)) AS average_orders_per_customer

-- Use the customer-level results generated by the CTE
FROM CustomerOrders;

-- EXPECTED OUTPUT:
-- One row containing total customers, total orders
-- and average orders per customer.




-- =====================================================
-- STEP 59: CUSTOMER ORDER FREQUENCY DISTRIBUTION
-- =====================================================

-- CTE: Calculate the number of orders per unique customer.
WITH CustomerOrders AS (

    SELECT
        c.customer_unique_id,

        -- Count how many orders each customer placed.
        COUNT(o.order_id) AS total_orders

    FROM dbo.customers AS c

    -- Connect each customer record to its orders.
    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    -- Combine records belonging to the same actual customer.
    GROUP BY c.customer_unique_id
)

-- Count how many customers fall into each order-frequency group.
SELECT
    total_orders AS orders_per_customer,

    -- Count customers who placed that number of orders.
    COUNT(*) AS total_customers

FROM CustomerOrders

-- Group customers by their number of orders.
GROUP BY total_orders

-- Show the most common purchase frequency first.
ORDER BY total_orders;



-- =====================================================
-- STEP 60: REPEAT PURCHASE RATE
-- =====================================================

-- CTE: Calculate the number of orders per unique customer.
WITH CustomerOrders AS (

    SELECT
        c.customer_unique_id,

        -- Count the orders placed by each customer.
        COUNT(o.order_id) AS total_orders

    FROM dbo.customers AS c

    -- Connect customer records with their orders.
    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    -- Create one record per actual customer.
    GROUP BY c.customer_unique_id
)

-- Calculate the percentage of repeat customers.
SELECT

    -- Count all unique customers.
    COUNT(*) AS total_customers,

    -- Count customers who placed more than one order.
    SUM(CASE
            WHEN total_orders > 1 THEN 1
            ELSE 0
        END) AS repeat_customers,

    -- Divide repeat customers by all customers.
    -- Multiply by 100 to convert the result into a percentage.
    CAST(
        100.0 * SUM(CASE
                        WHEN total_orders > 1 THEN 1
                        ELSE 0
                    END) / COUNT(*)
        AS DECIMAL(5, 2)
    ) AS repeat_purchase_rate

FROM CustomerOrders;


-- =====================================================
-- STEP 61: CUSTOMER-LEVEL REVENUE
-- =====================================================

-- CTE 1: Calculate the revenue generated by each order.
WITH OrderRevenue AS (

    SELECT
        order_id,

        -- Add item prices to calculate merchandise revenue.
        -- Freight charges are excluded.
        SUM(price) AS order_revenue

    FROM dbo.order_items

    -- Create one revenue total per order.
    GROUP BY order_id
),

-- CTE 2: Connect each order's revenue to its customer.
CustomerRevenue AS (

    SELECT
        c.customer_unique_id,

        -- Count the number of orders placed by each customer.
        COUNT(o.order_id) AS total_orders,

        -- Add the revenue from all their orders.
        SUM(r.order_revenue) AS total_revenue

    FROM dbo.customers AS c

    -- Connect customer records to orders.
    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    -- Connect each order to its calculated revenue.
    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    -- Combine orders belonging to the same actual customer.
    GROUP BY c.customer_unique_id
)

-- MAIN QUERY: Summarise customer revenue.
SELECT

    -- Count customers with recorded merchandise revenue.
    COUNT(*) AS total_customers,

    -- Calculate average historical revenue per customer.
    CAST(AVG(total_revenue) AS DECIMAL(12, 2))
        AS average_customer_revenue,

    -- Identify the highest revenue generated by one customer.
    CAST(MAX(total_revenue) AS DECIMAL(12, 2))
        AS highest_customer_revenue,

    -- Calculate total merchandise revenue across customers.
    CAST(SUM(total_revenue) AS DECIMAL(15, 2))
        AS total_customer_revenue

FROM CustomerRevenue;


-- =====================================================
-- STEP 62: CUSTOMER REVENUE SEGMENTATION
-- =====================================================

-- CTE 1: Calculate merchandise revenue for each order.
WITH OrderRevenue AS (

    SELECT
        order_id,

        -- Add item prices to calculate order merchandise revenue.
        SUM(price) AS order_revenue

    FROM dbo.order_items
    GROUP BY order_id
),

-- CTE 2: Calculate total revenue for each customer.
CustomerRevenue AS (

    SELECT
        c.customer_unique_id,

        -- Add revenue from all orders belonging to each customer.
        SUM(r.order_revenue) AS total_revenue

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    GROUP BY c.customer_unique_id
),

-- CTE 3: Divide customers into four revenue groups.
CustomerSegments AS (

    SELECT
        customer_unique_id,
        total_revenue,

        -- NTILE(4) divides customers into four ranked groups.
        -- ORDER BY revenue sorts customers from lowest to highest.
        NTILE(4) OVER (ORDER BY total_revenue) AS revenue_quartile

    FROM CustomerRevenue
)

-- MAIN QUERY: Summarise the four customer segments.
SELECT

    -- Display the revenue group.
    revenue_quartile,

    -- Count customers in each group.
    COUNT(*) AS total_customers,

    -- Calculate average revenue within each group.
    CAST(AVG(total_revenue) AS DECIMAL(12, 2))
        AS average_revenue,

    -- Find the highest customer revenue in each group.
    CAST(MAX(total_revenue) AS DECIMAL(12, 2))
        AS highest_revenue

FROM CustomerSegments

-- Combine customers belonging to the same quartile.
GROUP BY revenue_quartile

-- Display Q1 through Q4.
ORDER BY revenue_quartile;



-- =====================================================
-- STEP 63: REVENUE CONTRIBUTION BY CUSTOMER SEGMENT
-- =====================================================

-- CTE 1: Calculate merchandise revenue per order.
WITH OrderRevenue AS (

    SELECT
        order_id,

        -- Add product prices to calculate order revenue.
        SUM(price) AS order_revenue

    FROM dbo.order_items
    GROUP BY order_id
),

-- CTE 2: Calculate total revenue per unique customer.
CustomerRevenue AS (

    SELECT
        c.customer_unique_id,

        -- Add revenue from all orders placed by each customer.
        SUM(r.order_revenue) AS total_revenue

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    GROUP BY c.customer_unique_id
),

-- CTE 3: Assign customers to four revenue quartiles.
CustomerSegments AS (

    SELECT
        customer_unique_id,
        total_revenue,

        -- Divide customers into four equally sized groups.
        NTILE(4) OVER (ORDER BY total_revenue) AS revenue_quartile

    FROM CustomerRevenue
),

-- CTE 4: Calculate total revenue generated by each quartile.
SegmentRevenue AS (

    SELECT
        revenue_quartile,

        -- Add customer revenue within each segment.
        SUM(total_revenue) AS segment_revenue

    FROM CustomerSegments
    GROUP BY revenue_quartile
)

-- MAIN QUERY: Calculate each segment's revenue contribution.
SELECT
    revenue_quartile,

    -- Display total revenue generated by the segment.
    CAST(segment_revenue AS DECIMAL(15, 2))
        AS segment_revenue,

    -- Calculate the percentage of overall revenue.
    CAST(
        100.0 * segment_revenue / SUM(segment_revenue) OVER ()
        AS DECIMAL(5, 2)
    ) AS revenue_contribution_percentage

FROM SegmentRevenue

ORDER BY revenue_quartile;




-- =====================================================
-- STEP 64: CUSTOMER RECENCY ANALYSIS
-- =====================================================

-- CTE 1: Find the latest purchase date in the dataset.
WITH LatestDate AS (

    SELECT
        -- MAX() finds the most recent order purchase timestamp.
        MAX(order_purchase_timestamp) AS latest_purchase_date
    FROM dbo.orders
),

-- CTE 2: Find the latest purchase date for each customer.
CustomerLastPurchase AS (

    SELECT
        c.customer_unique_id,

        -- Find the most recent order date for each customer.
        MAX(o.order_purchase_timestamp) AS last_purchase_date

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    -- Create one record per unique customer.
    GROUP BY c.customer_unique_id
)

-- MAIN QUERY: Calculate recency for every customer.
SELECT TOP 10

    customer_unique_id,

    last_purchase_date,

    -- DATEDIFF() calculates the number of days
    -- between the customer's last purchase and dataset's latest date.
    DATEDIFF(
        DAY,
        last_purchase_date,
        (SELECT latest_purchase_date FROM LatestDate)
    ) AS recency_days

FROM CustomerLastPurchase

-- Show customers with the most recent purchases first.
ORDER BY recency_days ASC;

-- =====================================================
-- INTERPRETATION: CUSTOMER RECENCY ANALYSIS
-- =====================================================

-- The latest purchase in the dataset was on 17 October 2018.
-- Customers with lower recency values purchased more recently.
-- A recency of 0 means the customer purchased on the latest recorded date.
-- This helps identify recently active and potentially inactive customers.
-- The analysis uses the dataset's latest purchase date, not today's date.


-- =====================================================
-- STEP 65: CUSTOMER RECENCY AND FREQUENCY
-- =====================================================

-- CTE 1: Find the latest purchase date in the dataset.
WITH LatestDate AS (

    SELECT
        MAX(order_purchase_timestamp) AS latest_purchase_date
    FROM dbo.orders
),

-- CTE 2: Calculate recency and frequency for each customer.
CustomerRFM AS (

    SELECT
        c.customer_unique_id,

        -- Find the customer's most recent purchase date.
        MAX(o.order_purchase_timestamp) AS last_purchase_date,

        -- Count the total number of orders placed.
        COUNT(o.order_id) AS frequency

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    GROUP BY c.customer_unique_id
)

-- MAIN QUERY: Display recency and frequency.
SELECT TOP 20

    customer_unique_id,

    last_purchase_date,

    frequency,

    -- Calculate days since the customer's last purchase.
    DATEDIFF(
        DAY,
        last_purchase_date,
        (SELECT latest_purchase_date FROM LatestDate)
    ) AS recency_days

FROM CustomerRFM

-- Show customers with the most orders first.
ORDER BY frequency DESC, recency_days ASC;

-- =====================================================
-- INTERPRETATION: CUSTOMER RECENCY AND FREQUENCY
-- =====================================================

-- The highest-frequency customer placed 17 orders.
-- Several other customers placed between 5 and 9 orders.
-- Some frequent customers have high recency values,
-- indicating a gap since their most recent purchase.
-- These customers may be suitable for targeted re-engagement campaigns.



-- =====================================================
-- STEP 66: COMPLETE CUSTOMER RFM ANALYSIS
-- =====================================================

-- CTE 1: Find the latest purchase date in the dataset.
WITH LatestDate AS (

    SELECT
        MAX(order_purchase_timestamp) AS latest_purchase_date
    FROM dbo.orders
),

-- CTE 2: Calculate revenue for each order.
OrderRevenue AS (

    SELECT
        order_id,

        -- Add product prices to calculate merchandise revenue.
        SUM(price) AS order_revenue

    FROM dbo.order_items
    GROUP BY order_id
),

-- CTE 3: Calculate all three RFM metrics per customer.
CustomerRFM AS (

    SELECT
        c.customer_unique_id,

        -- R: Find the customer's most recent purchase.
        MAX(o.order_purchase_timestamp) AS last_purchase_date,

        -- F: Count the customer's total orders.
        COUNT(o.order_id) AS frequency,

        -- M: Add merchandise revenue across all orders.
        SUM(r.order_revenue) AS monetary

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    GROUP BY c.customer_unique_id
)

-- MAIN QUERY: Display the complete RFM metrics.
SELECT TOP 20

    customer_unique_id,

    -- Calculate recency in days.
    DATEDIFF(
        DAY,
        last_purchase_date,
        (SELECT latest_purchase_date FROM LatestDate)
    ) AS recency,

    frequency,

    -- Display total historical merchandise revenue.
    CAST(monetary AS DECIMAL(12, 2)) AS monetary

FROM CustomerRFM

-- Sort by monetary value to see the highest-revenue customers.
ORDER BY monetary DESC;

-- =====================================================
-- INTERPRETATION: CUSTOMER RFM ANALYSIS
-- =====================================================

-- The highest-revenue customer generated R$13,440 from one order.
-- Some high-revenue customers have purchased only once.
-- Several high-value customers also have high recency values.
-- This indicates that revenue and purchase frequency differ
-- across customers.
-- RFM analysis helps identify valuable customers and
-- customers who may need re-engagement.



-- =====================================================
-- STEP 67: RFM SCORING AND CUSTOMER SEGMENTATION
-- =====================================================

-- CTE 1: Find the latest purchase date.
WITH LatestDate AS (

    SELECT
        MAX(order_purchase_timestamp) AS latest_purchase_date
    FROM dbo.orders
),

-- CTE 2: Calculate revenue per order.
OrderRevenue AS (

    SELECT
        order_id,
        SUM(price) AS order_revenue
    FROM dbo.order_items
    GROUP BY order_id
),

-- CTE 3: Calculate RFM metrics for each customer.
CustomerRFM AS (

    SELECT
        c.customer_unique_id,

        -- Find each customer's most recent purchase.
        MAX(o.order_purchase_timestamp) AS last_purchase_date,

        -- Count the customer's total orders.
        COUNT(o.order_id) AS frequency,

        -- Calculate the customer's total merchandise revenue.
        SUM(r.order_revenue) AS monetary

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    GROUP BY c.customer_unique_id
),

-- CTE 4: Assign a score to each RFM metric.
RFMScoring AS (

    SELECT
        customer_unique_id,

        -- Lower recency is better, so reverse the ranking.
        NTILE(4) OVER (ORDER BY last_purchase_date DESC) AS R_score,

        -- Higher frequency is better.
        NTILE(4) OVER (ORDER BY frequency ASC) AS F_score,

        -- Higher monetary value is better.
        NTILE(4) OVER (ORDER BY monetary ASC) AS M_score

    FROM CustomerRFM
)

-- MAIN QUERY: Display the RFM scores.
SELECT TOP 20

    customer_unique_id,

    R_score,
    F_score,
    M_score,

    -- Add the three scores to create an overall RFM score.
    R_score + F_score + M_score AS total_rfm_score

FROM RFMScoring

-- Show customers with the highest combined scores first.
ORDER BY total_rfm_score DESC;

-- =====================================================
-- INTERPRETATION: RFM SCORING
-- =====================================================

-- RFM scoring divides customers into four groups
-- for recency, frequency and monetary value.
-- Each metric receives a score between 1 and 4.
-- A higher total score indicates stronger customer value
-- based on recent purchases, purchase frequency and spending.
-- The highest possible combined score is 12.



-- =====================================================
-- STEP 68: CUSTOMER SEGMENT CLASSIFICATION
-- =====================================================

-- CTE 1: Find the latest purchase date.
WITH LatestDate AS (

    SELECT
        MAX(order_purchase_timestamp) AS latest_purchase_date
    FROM dbo.orders
),

-- CTE 2: Calculate revenue per order.
OrderRevenue AS (

    SELECT
        order_id,
        SUM(price) AS order_revenue
    FROM dbo.order_items
    GROUP BY order_id
),

-- CTE 3: Calculate customer-level RFM metrics.
CustomerRFM AS (

    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(o.order_id) AS frequency,
        SUM(r.order_revenue) AS monetary

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    GROUP BY c.customer_unique_id
),

-- CTE 4: Calculate the three RFM scores.
RFMScoring AS (

    SELECT
        customer_unique_id,

        -- Higher score means more recent purchasing.
        NTILE(4) OVER (ORDER BY last_purchase_date DESC) AS R_score,

        -- Higher score means more frequent purchasing.
        NTILE(4) OVER (ORDER BY frequency ASC) AS F_score,

        -- Higher score means greater spending.
        NTILE(4) OVER (ORDER BY monetary ASC) AS M_score

    FROM CustomerRFM
),

-- CTE 5: Calculate the combined RFM score.
RFMTotal AS (

    SELECT
        customer_unique_id,
        R_score + F_score + M_score AS total_rfm_score
    FROM RFMScoring
)

-- MAIN QUERY: Assign a customer segment.
SELECT

    -- CASE assigns a business-friendly segment
    -- based on the combined RFM score.
    CASE
        WHEN total_rfm_score >= 10 THEN 'Champions'
        WHEN total_rfm_score >= 8 THEN 'Loyal Customers'
        WHEN total_rfm_score >= 5 THEN 'Potential Customers'
        ELSE 'At Risk'
    END AS customer_segment,

    -- Count customers belonging to each segment.
    COUNT(*) AS total_customers

FROM RFMTotal

-- Group customers by their assigned segment.
GROUP BY
    CASE
        WHEN total_rfm_score >= 10 THEN 'Champions'
        WHEN total_rfm_score >= 8 THEN 'Loyal Customers'
        WHEN total_rfm_score >= 5 THEN 'Potential Customers'
        ELSE 'At Risk'
    END

ORDER BY total_customers DESC;

-- =====================================================
-- INTERPRETATION: CUSTOMER SEGMENTATION
-- =====================================================

-- Potential Customers form the largest segment with 35,295 customers.
-- Champions account for 23,342 customers.
-- Loyal Customers account for 24,935 customers.
-- 11,848 customers fall into the At Risk segment.
-- The business can use these segments to design targeted
-- marketing, retention and customer engagement strategies.




-- =====================================================
-- STEP 69: REVENUE BY CUSTOMER SEGMENT
-- =====================================================

-- CTE 1: Find the latest purchase date in the dataset.
WITH LatestDate AS (

    SELECT
        MAX(order_purchase_timestamp) AS latest_purchase_date
    FROM dbo.orders
),

-- CTE 2: Calculate merchandise revenue per order.
OrderRevenue AS (

    SELECT
        order_id,
        SUM(price) AS order_revenue
    FROM dbo.order_items
    GROUP BY order_id
),

-- CTE 3: Calculate RFM metrics and revenue per customer.
CustomerRFM AS (

    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(o.order_id) AS frequency,
        SUM(r.order_revenue) AS monetary

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    INNER JOIN OrderRevenue AS r
        ON o.order_id = r.order_id

    GROUP BY c.customer_unique_id
),

-- CTE 4: Calculate RFM scores.
RFMScoring AS (

    SELECT
        customer_unique_id,
        monetary,

        -- More recent purchases receive higher scores.
        NTILE(4) OVER (ORDER BY last_purchase_date DESC) AS R_score,

        -- More orders receive higher scores.
        NTILE(4) OVER (ORDER BY frequency ASC) AS F_score,

        -- Higher spending receives higher scores.
        NTILE(4) OVER (ORDER BY monetary ASC) AS M_score

    FROM CustomerRFM
),

-- CTE 5: Assign customers to business segments.
CustomerSegments AS (

    SELECT
        customer_unique_id,
        monetary,

        -- Add the three RFM scores.
        R_score + F_score + M_score AS total_rfm_score

    FROM RFMScoring
),

-- CTE 6: Calculate revenue and customer count per segment.
SegmentRevenue AS (

    SELECT

        -- Classify customers using their combined RFM score.
        CASE
            WHEN total_rfm_score >= 10 THEN 'Champions'
            WHEN total_rfm_score >= 8 THEN 'Loyal Customers'
            WHEN total_rfm_score >= 5 THEN 'Potential Customers'
            ELSE 'At Risk'
        END AS customer_segment,

        -- Count customers in each segment.
        COUNT(*) AS total_customers,

        -- Add merchandise revenue generated by the segment.
        SUM(monetary) AS total_revenue,

        -- Calculate average revenue per customer.
        AVG(monetary) AS average_revenue

    FROM CustomerSegments

    GROUP BY
        CASE
            WHEN total_rfm_score >= 10 THEN 'Champions'
            WHEN total_rfm_score >= 8 THEN 'Loyal Customers'
            WHEN total_rfm_score >= 5 THEN 'Potential Customers'
            ELSE 'At Risk'
        END
)

-- MAIN QUERY: Compare revenue contribution by segment.
SELECT
    customer_segment,
    total_customers,

    -- Display total segment revenue.
    CAST(total_revenue AS DECIMAL(15, 2)) AS total_revenue,

    -- Display average revenue per customer.
    CAST(average_revenue AS DECIMAL(12, 2)) AS average_revenue,

    -- Calculate each segment's share of total revenue.
    CAST(
        100.0 * total_revenue / SUM(total_revenue) OVER ()
        AS DECIMAL(5, 2)
    ) AS revenue_contribution_percentage

FROM SegmentRevenue

ORDER BY total_revenue DESC;

-- =====================================================
-- INTERPRETATION: REVENUE BY CUSTOMER SEGMENT
-- =====================================================

-- Champions generate the highest revenue contribution at 39.33%.
-- Potential Customers form the largest segment and contribute 31.07%.
-- Loyal Customers contribute 25.51% of total revenue.
-- At Risk customers contribute only 4.09% of revenue.
-- The business should focus on retaining Champions and
-- encouraging Potential Customers to make repeat purchases.




-- =====================================================
-- STEP 70: PRODUCT CATEGORY PERFORMANCE
-- =====================================================

-- CTE: Combine product information with order items.
WITH CategorySales AS (

    SELECT
        -- Get the English category name.
        ct.product_category_name_english AS category_name,

        -- Count individual products sold in each category.
        COUNT(oi.order_item_id) AS units_sold,

        -- Calculate total merchandise revenue.
        SUM(oi.price) AS total_revenue

    FROM dbo.order_items AS oi

    -- Connect each order item to its product.
    INNER JOIN dbo.products AS p
        ON oi.product_id = p.product_id

    -- Translate Portuguese category names into English.
    LEFT JOIN dbo.category_translation AS ct
        ON p.product_category_name = ct.product_category_name

    -- Group sales by product category.
    GROUP BY ct.product_category_name_english
)

-- Display the top 10 categories by revenue.
SELECT TOP 10

    category_name,
    units_sold,

    -- Format revenue to two decimal places.
    CAST(total_revenue AS DECIMAL(15, 2)) AS total_revenue,

    -- Calculate average selling price per unit.
    CAST(total_revenue / units_sold AS DECIMAL(10, 2))
        AS average_selling_price

FROM CategorySales

-- Rank categories by revenue from highest to lowest.
ORDER BY total_revenue DESC;

-- INTERPRETATION:
-- Health & Beauty generated the highest revenue (R$1.26 million).
-- Bed, Bath & Table sold the highest number of units (11,115).
-- Watches & Gifts had the highest average selling price (R$201.14).
-- Revenue leadership and sales volume leadership differ by category.




-- =====================================================
-- STEP 71: CUSTOMER REVIEW ANALYSIS
-- =====================================================

SELECT
    -- Show the review score (1 to 5).
    review_score,

    -- Count how many reviews received each score.
    COUNT(*) AS total_reviews,

    -- Calculate the percentage of reviews for each score.
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(5, 2)
    ) AS percentage_of_reviews

FROM dbo.reviews

-- Group reviews by their score.
GROUP BY review_score

-- Display scores from lowest to highest.
ORDER BY review_score;

-- INTERPRETATION:
-- 57.78% of customers gave a 5-star rating.
-- 77.07% of reviews were positive (4 or 5 stars).
-- 14.69% of reviews were negative (1 or 2 stars).
-- Most customers were satisfied, but negative feedback
-- indicates opportunities to improve the customer experience.





-- =====================================================
-- STEP 72: TOP 10 SELLERS BY REVENUE
-- =====================================================

SELECT TOP 10

    -- Identify each seller.
    oi.seller_id,

    -- Count the number of product items sold.
    COUNT(oi.order_item_id) AS items_sold,

    -- Calculate total merchandise revenue generated.
    CAST(SUM(oi.price) AS DECIMAL(15, 2)) AS total_revenue

FROM dbo.order_items AS oi

-- Group sales by seller.
GROUP BY oi.seller_id

-- Rank sellers from highest to lowest revenue.
ORDER BY total_revenue DESC;

-- INTERPRETATION:
-- The highest-revenue seller generated R$229,472.63.
-- The second seller generated R$222,776.05 from only 410 items.
-- The third seller had the highest sales volume (1,987 items).
-- Sellers differ in both sales volume and revenue generation.






-- =====================================================
-- STEP 73: REVENUE BY CUSTOMER STATE
-- =====================================================

SELECT TOP 10

    -- Get the customer's state.
    c.customer_state,

    -- Count the number of orders from each state.
    COUNT(DISTINCT oi.order_id) AS total_orders,

    -- Calculate total merchandise revenue.
    CAST(SUM(oi.price) AS DECIMAL(15, 2)) AS total_revenue

FROM dbo.customers AS c

-- Connect customers to their orders.
INNER JOIN dbo.orders AS o
    ON c.customer_id = o.customer_id

-- Connect orders to their purchased items.
INNER JOIN dbo.order_items AS oi
    ON o.order_id = oi.order_id

-- Group results by customer state.
GROUP BY c.customer_state

-- Rank states by merchandise revenue.
ORDER BY total_revenue DESC;

-- INTERPRETATION:
-- São Paulo generated the highest revenue (R$5.20 million).
-- Rio de Janeiro and Minas Gerais ranked second and third.
-- São Paulo contributed approximately 38.3% of total revenue.
-- The top three states contributed approximately 63.4%.
-- Sales are heavily concentrated in Brazil's southeastern region.





-- =====================================================
-- STEP 74: MONTH-OVER-MONTH REVENUE GROWTH
-- =====================================================

-- First, calculate revenue for each month.
WITH MonthlyRevenue AS (

    SELECT
        -- Convert purchase timestamps into monthly periods.
        DATEFROMPARTS(
            YEAR(o.order_purchase_timestamp),
            MONTH(o.order_purchase_timestamp),
            1
        ) AS order_month,

        -- Calculate total merchandise revenue.
        SUM(oi.price) AS monthly_revenue

    FROM dbo.orders AS o

    -- Connect orders to their purchased items.
    INNER JOIN dbo.order_items AS oi
        ON o.order_id = oi.order_id

    -- Group revenue by month.
    GROUP BY
        YEAR(o.order_purchase_timestamp),
        MONTH(o.order_purchase_timestamp)
),

-- Use LAG to retrieve the previous month's revenue.
RevenueWithPreviousMonth AS (

    SELECT
        order_month,
        monthly_revenue,

        -- LAG returns the revenue from the previous row.
        LAG(monthly_revenue) OVER (
            ORDER BY order_month
        ) AS previous_month_revenue

    FROM MonthlyRevenue
)

-- Calculate month-over-month percentage growth.
SELECT
    order_month,

    CAST(monthly_revenue AS DECIMAL(15, 2))
        AS monthly_revenue,

    CAST(previous_month_revenue AS DECIMAL(15, 2))
        AS previous_month_revenue,

    CAST(
        (monthly_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0)
        AS DECIMAL(10, 2)
    ) AS growth_percentage

FROM RevenueWithPreviousMonth

-- Display months in chronological order.
ORDER BY order_month;

-- INTERPRETATION:
-- November 2017 recorded the highest monthly revenue.
-- Revenue increased by 52.10% in November 2017.
-- Revenue growth fluctuated throughout 2018.
-- September 2018 is incomplete and should not be compared
-- directly with full months.
-- Very small previous-month revenue can exaggerate growth rates.





-- =====================================================
-- STEP 75: DELIVERY PERFORMANCE VALIDATION
-- =====================================================

SELECT

    -- Count delivered orders with an available delivery date.
    COUNT(*) AS total_delivered_orders,

    -- Count orders delivered after the estimated timestamp.
    SUM(
        CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_deliveries,

    -- Count orders delivered on or before the estimated timestamp.
    SUM(
        CASE
            WHEN order_delivered_customer_date <= order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS on_time_or_early_deliveries

FROM dbo.orders

-- Consider only delivered orders with both dates available.
WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
    AND order_estimated_delivery_date IS NOT NULL;

-- INTERPRETATION:
-- 96,470 delivered orders had both delivery dates available.
-- 91.89% were delivered on time or early.
-- 8.11% were delivered later than estimated.
-- Delivery performance should be monitored to reduce delays.





-- =====================================================
-- STEP 77: OVERALL BUSINESS PERFORMANCE SUMMARY
-- =====================================================

SELECT

    -- Count all recorded orders.
    (SELECT COUNT(*) FROM dbo.orders) AS total_orders,

    -- Count distinct customers.
    (SELECT COUNT(DISTINCT customer_unique_id)
     FROM dbo.customers) AS unique_customers,

    -- Count orders with delivered status.
    (SELECT COUNT(*)
     FROM dbo.orders
     WHERE order_status = 'delivered') AS delivered_orders,

    -- Calculate total merchandise revenue, excluding freight.
    (SELECT CAST(SUM(price) AS DECIMAL(15, 2))
     FROM dbo.order_items) AS total_revenue,

    -- Calculate average order value using orders with items.
    (SELECT CAST(AVG(order_revenue) AS DECIMAL(10, 2))
     FROM (
         -- First calculate merchandise revenue per order.
         SELECT
             order_id,
             SUM(price) AS order_revenue
         FROM dbo.order_items
         GROUP BY order_id
     ) AS OrderValues) AS average_order_value,

    -- Count customers who placed more than one order.
    (SELECT COUNT(*)
     FROM (
         -- Count orders for each unique customer.
         SELECT c.customer_unique_id
         FROM dbo.customers AS c
         INNER JOIN dbo.orders AS o
             ON c.customer_id = o.customer_id
         GROUP BY c.customer_unique_id
         HAVING COUNT(DISTINCT o.order_id) > 1
     ) AS RepeatCustomers) AS repeat_customers;


-- INTERPRETATION:
-- The dataset contains 99,441 orders and 96,096 unique customers.
-- Total merchandise revenue was R$13.59 million.
-- Average order value was R$137.75.
-- Only 2,997 customers made repeat purchases.
-- Repeat purchasing is an important opportunity for improvement.









-- Create a view showing sales performance by category
CREATE VIEW dbo.vw_CategoryRevenue AS

SELECT
    -- Get the English category name where available
    COALESCE(ct.product_category_name_english,
             p.product_category_name) AS category_name,

    -- Count items sold
    COUNT(oi.order_item_id) AS units_sold,

    -- Calculate total revenue
    SUM(oi.price) AS total_revenue,

    -- Calculate average selling price
    AVG(oi.price) AS average_selling_price

FROM dbo.order_items oi

-- Connect order items to their products
INNER JOIN dbo.products p
    ON oi.product_id = p.product_id

-- Get English category names
LEFT JOIN dbo.category_translation ct
    ON p.product_category_name = ct.product_category_name

-- Group the results by category
GROUP BY
    COALESCE(ct.product_category_name_english,
             p.product_category_name);
