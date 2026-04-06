
-- 1. Overall Delivery SLA Compliance
SELECT 
    delivery_status,
    COUNT(order_id) AS total_orders,
    ROUND((COUNT(order_id) * 100.0 / (SELECT COUNT(*) FROM fact_orders)), 2) AS status_percentage
FROM fact_orders
GROUP BY delivery_status
ORDER BY total_orders DESC;

-- 2. Peak Operational Hours (Order Volume by Hour of Day)
SELECT 
    DATEPART(HOUR, order_date) AS order_hour,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(CAST(DATEDIFF(MINUTE, order_date, actual_delivery_time) AS FLOAT)), 2) AS avg_delivery_time_minutes
FROM fact_orders
WHERE delivery_status != 'Cancelled'
GROUP BY DATEPART(HOUR, order_date)
ORDER BY total_orders DESC;