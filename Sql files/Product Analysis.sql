SELECT * FROM dim_products
SELECT * FROM fact_orders
SELECT * from fact_order_items

-- Displaying the column names of the tables
select TABLE_NAME,COLUMN_NAME from INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'dim_products'
select TABLE_NAME,COLUMN_NAME from INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'fact_orders'
select TABLE_NAME,COLUMN_NAME from INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'fact_order_items'

--1. Top 10 Products By Revenue / Top 10 Best Selling Products
SELECT TOP 10 p.product_name, p.brand, 
SUM(oi.quantity) AS total_quantity, 
ROUND(SUM(oi.quantity * oi.unit_price),2) AS total_revenue
from dim_products p JOIN
fact_order_items oi ON p.product_id = oi.product_id
JOIN fact_orders o ON oi.order_id = o.order_id
GROUP BY p.product_name, p.brand
ORDER BY total_revenue DESC

--2. Total Revenue & Qty Sold by Product Category
SELECT p.category, 
SUM(oi.quantity) AS 'Total Quantity',
ROUND(SUM(oi.quantity * oi.unit_price),2) AS 'Total Revenue',
AVG(p.margin_percentage) AS 'Average Margin Percentage'
FROM dim_products p JOIN
fact_order_items oi ON p.product_id = oi.product_id
JOIN fact_orders o ON oi.order_id = o.order_id
GROUP BY p.category
ORDER BY 'Total Revenue' DESC

--3. Category Contribution to Total Revenue
WITH CategoryRevenue AS (
    -- Total Revenue by Category
    SELECT 
        p.category,
        ROUND(SUM(oi.quantity * oi.unit_price),2) AS category_revenue
    FROM fact_order_items oi
    JOIN dim_products p ON oi.product_id = p.product_id
    JOIN fact_orders o ON oi.order_id = o.order_id
    WHERE o.delivery_status != 'Cancelled'
    GROUP BY p.category
),
RevenueTotal AS(
    -- Total Revenue across all categories
    select ROUND(SUM(category_revenue),2) as total_revenue from CategoryRevenue
)
SELECT c.category, c.category_revenue,
ROUND((c.category_revenue / r.total_revenue * 100), 2) as 'Revenue Contribution (%)'
FROM CategoryRevenue c , RevenueTotal r
ORDER BY 'Revenue Contribution (%)' DESC

-- 4. Monthly Demand Trends by Product Category
    SELECT YEAR(o.order_date) AS demand_year,
        MONTH(o.order_date) AS demand_month,
        p.category,
        SUM(oi.quantity) AS total_quantity_demanded
    FROM fact_orders o
    JOIN fact_order_items oi ON o.order_id = oi.order_id
    JOIN dim_products p ON oi.product_id = p.product_id
    WHERE o.delivery_status != 'Cancelled' -- Exclude cancelled orders
    GROUP BY 
        YEAR(o.order_date), MONTH(o.order_date),
        p.category
    ORDER BY demand_month ASC

-- 5. Average & Max Basket Size (number of items per order)
WITH OrderBaskets AS (
    SELECT 
        order_id, 
        SUM(quantity) as total_items
    FROM fact_order_items
    GROUP BY order_id
)
SELECT 
    AVG(CAST(total_items AS FLOAT)) AS avg_basket_size,
    MAX(total_items) AS max_basket_size
FROM OrderBaskets;


