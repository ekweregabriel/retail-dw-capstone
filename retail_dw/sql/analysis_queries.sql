-- 1. Revenue and order volume over time (monthly)
-- Replace [marts_schema], [order_created_at], and [line_revenue] with your exact mart schema and column names.
SELECT
    DATE_TRUNC('month', [order_created_at]) AS order_month,
    COUNT(DISTINCT order_id) AS order_count,
    SUM([line_revenue]) AS total_revenue
FROM [marts_schema].fct_order_items
GROUP BY 1
ORDER BY 1;
-- Interpretation: Tracks monthly order volume and revenue trends so seasonal peaks or slowdowns stand out.

-- 2. Top-performing product categories by revenue
SELECT
    dp.category_name,
    SUM(foi.quantity) AS total_units_sold,
    SUM(foi.[line_revenue]) AS total_revenue
FROM [marts_schema].fct_order_items foi
LEFT JOIN [marts_schema].dim_products dp
    ON foi.product_id = dp.product_id
GROUP BY 1
ORDER BY total_revenue DESC;
-- Interpretation: Shows which categories bring in the most revenue and unit volume across orders.

-- 3. Top customers by total spend
SELECT
    dc.customer_id,
    dc.customer_name,
    COUNT(DISTINCT fo.order_id) AS orders_placed,
    SUM(fo.[order_total]) AS total_spend
FROM [marts_schema].fct_orders fo
LEFT JOIN [marts_schema].dim_customers dc
    ON fo.customer_id = dc.customer_id
GROUP BY 1, 2
ORDER BY total_spend DESC
LIMIT 10;
-- Interpretation: Highlights the highest-spending customers so repeat-purchase value can be reviewed.

-- 4. Order status breakdown
SELECT
    order_status,
    COUNT(*) AS orders_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM [marts_schema].fct_orders
GROUP BY 1
ORDER BY orders_count DESC;
-- Interpretation: Breaks down how many orders complete versus get cancelled, refunded, or left pending.

-- 5. Average order value (AOV)
SELECT
    COUNT(order_id) AS total_orders,
    SUM([order_total]) AS total_order_amount,
    ROUND(AVG([order_total]), 2) AS average_order_value
FROM [marts_schema].fct_orders;
-- Interpretation: Gives the overall average order value across orders as a baseline for pricing and promotions.