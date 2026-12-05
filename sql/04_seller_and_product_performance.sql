-- Purpose : Seller profitability, high revenue/low margin categories and quality signals

-- 1. Most profitable sellers (min 50 items sold, top 15)
SELECT
    seller_id,
    seller_state,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(seller_incentive), 2) AS seller_incentive_cost,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
WHERE seller_id IS NOT NULL
GROUP BY seller_id, seller_state
HAVING COUNT(*) >= 50
ORDER BY contribution_profit DESC
LIMIT 15;



-- 2. Least profitable / margin destroying sellers (min 50 items sold, top 15)
SELECT
    seller_id,
    seller_state,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(seller_incentive), 2) AS seller_incentive_cost,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
WHERE seller_id IS NOT NULL
GROUP BY seller_id, seller_state
HAVING COUNT(*) >= 50
ORDER BY contribution_profit ASC
LIMIT 15;



-- 3. High revenue but weak margin categories (Top 20 by net revenue)
WITH cat_perf AS (
    SELECT
        category_name,
        COUNT(*) AS items_sold,
        ROUND(SUM(net_revenue), 2) AS net_revenue,
        ROUND(SUM(gross_profit), 2) AS gross_profit,
        ROUND(SUM(shipping_subsidy), 2) AS shipping_subsidy,
        ROUND(SUM(contribution_profit), 2) AS contribution_profit,
        ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct,
        ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
        ROUND(AVG(review_score), 2) AS avg_review_score
    FROM fact_order_items_valid
    GROUP BY category_name
)
SELECT *
FROM cat_perf
ORDER BY net_revenue DESC
LIMIT 20;


-- 4. Order Status Breakdown (including cancelled/unavailable if you inspect fact_order_items_all)
-- Since cancelled/unavailable orders are filtered out earlier so the fact_order_items_valid does not include them 
-- this query checks remaining statuses and delivery/review friction by status.
SELECT
    order_status,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(gmv), 2) AS gmv,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM fact_order_items_valid
GROUP BY order_status
ORDER BY orders DESC;


