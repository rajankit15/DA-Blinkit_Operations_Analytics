select * from dim_customers

select TABLE_NAME,COLUMN_NAME from INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'dim_customers'


-- 1. Customer Segmentation based on Frequency
WITH CustomerFrequency AS (
    SELECT c.customer_id, 
    COUNT(o.order_id) as Order_Count 
    FROM dim_customers c join fact_orders o on c.customer_id = o.customer_id
    WHERE o.delivery_status != 'Cancelled'
    GROUP BY c.customer_id
)
SELECT 
    *,
    CASE 
        WHEN Order_Count >= 10 THEN 'Highly Frequent(>=10)'
        WHEN Order_Count >= 5 THEN 'Regular(5-9)'
        WHEN Order_Count > 1 THEN 'Occasional(2-4)'
        ELSE 'One-Time Buyer(1)'
    END AS Customer_Frequency_Segment
FROM CustomerFrequency
ORDER BY Order_Count DESC


-- 2. Customer Segmentation based on Monetary Value
WITH CustomerMonetary AS (
    SELECT c.customer_id ,
    Round(SUM(o.order_total),2) as Total_Spend
    FROM
    dim_customers c join fact_orders o on c.customer_id = o.customer_id
    WHERE o.delivery_status != 'Cancelled'
    GROUP BY c.customer_id
)
SELECT 
    *,
    CASE 
        WHEN Total_Spend >= 10000 THEN 'Whale (>=10K)'
        WHEN Total_Spend >= 5000 THEN 'High Spender (5K-9,999)'
        WHEN Total_Spend > 1000 THEN 'Moderate Spender (1K-4,999)'
        ELSE 'Low Spender (< 1000)'
    END AS Customer_Monetary_Segment
FROM CustomerMonetary
ORDER BY Total_Spend DESC


-- 3. Customer Segmentation based on frequency and monetary value combined
WITH CustomerCombined AS (
    SELECT 
        c.customer_id,
        COUNT(o.order_id) AS total_orders,
        SUM(o.order_total) AS total_spend
    FROM dim_customers c
    JOIN fact_orders o ON c.customer_id = o.customer_id
    WHERE o.delivery_status != 'Cancelled'
    GROUP BY c.customer_id
)
SELECT 
    CASE 
        WHEN total_spend >= 5000 AND total_orders >= 5 THEN '1. Champions (High Value, Frequent)'
        WHEN total_spend >= 5000 AND total_orders < 5 THEN '2. Big Ticket (High Value, Infrequent)'
        WHEN total_spend < 5000 AND total_orders >= 5 THEN '3. Everyday Loyalists (Low Value, Frequent)'
        ELSE '4. Casuals (Low Value, Infrequent)'
    END AS combined_segment,
    COUNT(customer_id) AS total_customers,
    SUM(total_spend) AS segment_revenue,
    SUM(total_orders) AS segment_orders
FROM CustomerCombined
GROUP BY 
    CASE 
        WHEN total_spend >= 5000 AND total_orders >= 5 THEN '1. Champions (High Value, Frequent)'
        WHEN total_spend >= 5000 AND total_orders < 5 THEN '2. Big Ticket (High Value, Infrequent)'
        WHEN total_spend < 5000 AND total_orders >= 5 THEN '3. Everyday Loyalists (Low Value, Frequent)'
        ELSE '4. Casuals (Low Value, Infrequent)'
    END
ORDER BY combined_segment ASC


-- 4. Customer Segmentation based on Recency
WITH CustomerRecency AS (
    SELECT 
        c.customer_id,
        DATEDIFF(day, MAX(o.order_date), '2024-12-31 00:00:00') AS days_since_last_order
    FROM dim_customers c
    JOIN fact_orders o ON c.customer_id = o.customer_id
    WHERE o.delivery_status != 'Cancelled'
    GROUP BY c.customer_id
)
SELECT 
    CASE 
        WHEN days_since_last_order <= 30 THEN '1. Highly Active (0-30 days)'
        WHEN days_since_last_order <= 60 THEN '2. Active (31-60 days)'
        WHEN days_since_last_order <= 90 THEN '3. At Risk (61-90 days)'
        ELSE '4. Churned / Inactive (90+ days)'
    END AS recency_segment,
    COUNT(customer_id) AS total_customers,
    AVG(days_since_last_order) AS avg_days_since_last_order
FROM CustomerRecency
GROUP BY 
    CASE 
        WHEN days_since_last_order <= 30 THEN '1. Highly Active (0-30 days)'
        WHEN days_since_last_order <= 60 THEN '2. Active (31-60 days)'
        WHEN days_since_last_order <= 90 THEN '3. At Risk (61-90 days)'
        ELSE '4. Churned / Inactive (90+ days)'
    END
ORDER BY recency_segment asc


