USE primeor_ecommerce_dw;

-- ============================================================================
-- 1. Top 10 profitable products
-- ============================================================================
WITH product_metrics AS (
    SELECT
        p.id AS product_id,
        p.product_sku,
        p.product_name,
        p.category,
        p.sub_category,
        SUM(oi.profit) AS total_profit,
        SUM(oi.sales) AS total_sales,
        SUM(oi.quantity) AS total_units
    FROM order_items oi
    JOIN products p ON p.id = oi.product_id
    GROUP BY p.id, p.product_sku, p.product_name, p.category, p.sub_category
)
SELECT
    product_sku,
    product_name,
    category,
    sub_category,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(total_sales, 2) AS total_sales,
    total_units
FROM product_metrics
ORDER BY total_profit DESC
LIMIT 10;


-- ============================================================================
-- 2. Top 10 customers by sales
-- ============================================================================
WITH customer_metrics AS (
    SELECT
        c.id AS customer_id,
        c.customer_name,
        c.segment,
        COUNT(DISTINCT o.id) AS total_orders,
        SUM(oi.sales) AS total_sales,
        SUM(oi.profit) AS total_profit
    FROM order_items oi
    JOIN orders o ON o.id = oi.order_id
    JOIN customers c ON c.id = o.customer_id
    GROUP BY c.id, c.customer_name, c.segment
)
SELECT
    customer_name,
    segment,
    total_orders,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit
FROM customer_metrics
ORDER BY total_sales DESC
LIMIT 10;


-- ============================================================================
-- 3. Region-wise total sales
-- ============================================================================
WITH region_sales AS (
    SELECT
        l.region,
        SUM(oi.sales) AS total_sales,
        SUM(oi.profit) AS total_profit,
        COUNT(DISTINCT o.id) AS total_orders
    FROM order_items oi
    JOIN orders o ON o.id = oi.order_id
    JOIN locations l ON l.id = o.location_id
    GROUP BY l.region
),
grand_total AS (
    SELECT SUM(total_sales) AS global_sales
    FROM region_sales
)
SELECT
    rs.region,
    rs.total_orders,
    ROUND(rs.total_sales, 2) AS total_sales,
    ROUND(rs.total_profit, 2) AS total_profit,
    ROUND((rs.total_sales / gt.global_sales) * 100, 2) AS sales_share_pct
FROM region_sales rs
CROSS JOIN grand_total gt
ORDER BY rs.total_sales DESC;


-- ============================================================================
-- 4. Category-wise average profit
-- ============================================================================
WITH category_profit AS (
    SELECT
        p.category,
        COUNT(*) AS line_items,
        AVG(oi.profit) AS avg_profit_per_item,
        SUM(oi.profit) AS total_profit,
        SUM(oi.sales) AS total_sales
    FROM order_items oi
    JOIN products p ON p.id = oi.product_id
    GROUP BY p.category
)
SELECT
    category,
    line_items,
    ROUND(avg_profit_per_item, 2) AS avg_profit_per_item,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(total_sales, 2) AS total_sales
FROM category_profit
ORDER BY avg_profit_per_item DESC;


-- ============================================================================
-- 5. Highest discount category
-- ============================================================================
WITH category_discounts AS (
    SELECT
        p.category,
        AVG(oi.discount) AS avg_discount,
        MAX(oi.discount) AS max_discount,
        COUNT(*) AS discounted_lines
    FROM order_items oi
    JOIN products p ON p.id = oi.product_id
    GROUP BY p.category
)
SELECT
    category,
    discounted_lines,
    ROUND(avg_discount * 100, 2) AS avg_discount_pct,
    ROUND(max_discount * 100, 2) AS max_discount_pct
FROM category_discounts
ORDER BY avg_discount DESC;


-- ============================================================================
-- 6. Orders with negative profit
-- ============================================================================
WITH order_profit_summary AS (
    SELECT
        o.id AS order_pk,
        o.order_code,
        o.order_date,
        c.customer_name,
        l.region,
        SUM(oi.sales) AS order_sales,
        SUM(oi.profit) AS order_profit,
        SUM(oi.discount) AS total_discount_sum
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    JOIN customers c ON c.id = o.customer_id
    JOIN locations l ON l.id = o.location_id
    GROUP BY o.id, o.order_code, o.order_date, c.customer_name, l.region
    HAVING SUM(oi.profit) < 0
)
SELECT
    order_code,
    order_date,
    customer_name,
    region,
    ROUND(order_sales, 2) AS order_sales,
    ROUND(order_profit, 2) AS order_profit
FROM order_profit_summary
ORDER BY order_profit ASC;


-- ============================================================================
-- 7. Monthly sales trend
-- ============================================================================
WITH monthly_agg AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS year_month_label,
        YEAR(o.order_date) AS order_year,
        MONTH(o.order_date) AS order_month,
        COUNT(DISTINCT o.id) AS total_orders,
        SUM(oi.sales) AS monthly_sales,
        SUM(oi.profit) AS monthly_profit
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    GROUP BY
        DATE_FORMAT(o.order_date, '%Y-%m'),
        YEAR(o.order_date),
        MONTH(o.order_date)
)
SELECT
    year_month_label,
    order_year,
    order_month,
    total_orders,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(monthly_profit, 2) AS monthly_profit,
    ROUND(
        monthly_sales - LAG(monthly_sales) OVER (ORDER BY order_year, order_month),
        2
    ) AS mom_sales_diff
FROM monthly_agg
ORDER BY order_year, order_month;


-- ============================================================================
-- 8. Market-wise revenue analysis
-- ============================================================================
WITH market_revenue AS (
    SELECT
        l.market,
        COUNT(DISTINCT o.id) AS total_orders,
        SUM(oi.quantity) AS total_units,
        SUM(oi.sales) AS total_revenue,
        SUM(oi.profit) AS total_profit,
        SUM(oi.shipping_cost) AS total_shipping_cost
    FROM order_items oi
    JOIN orders o ON o.id = oi.order_id
    JOIN locations l ON l.id = o.location_id
    GROUP BY l.market
),
total_rev AS (
    SELECT SUM(total_revenue) AS global_revenue
    FROM market_revenue
)
SELECT
    mr.market,
    mr.total_orders,
    mr.total_units,
    ROUND(mr.total_revenue, 2) AS total_revenue,
    ROUND(mr.total_profit, 2) AS total_profit,
    ROUND(mr.total_shipping_cost, 2) AS total_shipping_cost,
    ROUND((mr.total_revenue / tr.global_revenue) * 100, 2) AS revenue_share_pct
FROM market_revenue mr
CROSS JOIN total_rev tr
ORDER BY mr.total_revenue DESC;


-- ============================================================================
-- 9. Top-performing sub-categories
-- ============================================================================
WITH subcategory_perf AS (
    SELECT
        p.category,
        p.sub_category,
        SUM(oi.sales) AS total_sales,
        SUM(oi.profit) AS total_profit,
        SUM(oi.quantity) AS total_units
    FROM order_items oi
    JOIN products p ON p.id = oi.product_id
    GROUP BY p.category, p.sub_category
)
SELECT
    category,
    sub_category,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    total_units,
    ROUND(
        CASE WHEN total_sales > 0 THEN (total_profit / total_sales) * 100 ELSE 0 END,
        2
    ) AS profit_margin_pct
FROM subcategory_perf
ORDER BY total_sales DESC;


-- ============================================================================
-- 10. Ship mode usage analysis
-- ============================================================================
WITH ship_mode_stats AS (
    SELECT
        o.ship_mode,
        COUNT(DISTINCT o.id) AS order_count,
        COUNT(*) AS line_item_count,
        SUM(oi.sales) AS total_sales,
        SUM(oi.shipping_cost) AS total_shipping_cost,
        AVG(DATEDIFF(o.ship_date, o.order_date)) AS avg_shipping_days
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    GROUP BY o.ship_mode
),
ship_total AS (
    SELECT SUM(order_count) AS all_orders
    FROM ship_mode_stats
)
SELECT
    sms.ship_mode,
    sms.order_count,
    ROUND((sms.order_count / st.all_orders) * 100, 2) AS usage_share_pct,
    sms.line_item_count,
    ROUND(sms.avg_shipping_days, 1) AS avg_shipping_days,
    ROUND(sms.total_shipping_cost, 2) AS total_shipping_cost,
    ROUND(sms.total_sales, 2) AS total_sales
FROM ship_mode_stats sms
CROSS JOIN ship_total st
ORDER BY sms.order_count DESC;