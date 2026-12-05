-- Purpose : New vs repeat customers, order frequency, and value segmentation

-- 1. New vs Repeat Customer revenue & contribution
SELECT
    customer_type,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(gmv), 2) AS gmv,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(discount_amount), 2) AS discounts_given,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
GROUP BY customer_type
ORDER BY net_revenue DESC;



-- 2. Customer purchase frequency distribution
WITH buyer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS order_count,
        SUM(net_revenue) AS buyer_net_revenue,
        SUM(contribution_profit) AS buyer_contribution_profit
    FROM fact_order_items_valid
    WHERE customer_unique_id IS NOT NULL
    GROUP BY customer_unique_id
)
SELECT
    CASE
        WHEN order_count = 1 THEN '1 Order'
        WHEN order_count = 2 THEN '2 Orders'
        WHEN order_count BETWEEN 3 AND 5 THEN '3-5 Orders'
        ELSE '6+ Orders'
    END AS frequency_bucket,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(SUM(buyer_net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(buyer_contribution_profit), 2) AS total_contribution_profit
FROM buyer_orders
GROUP BY 1
ORDER BY MIN(order_count);


-- 3. High Value vs Low Value customer tiers
WITH buyer_summary AS (
    SELECT
        customer_unique_id,
        customer_type,
        COUNT(DISTINCT order_id) AS orders,
        SUM(net_revenue) AS net_revenue,
        SUM(discount_amount) AS discounts,
        SUM(contribution_profit) AS contribution_profit
    FROM fact_order_items_valid
    WHERE customer_unique_id IS NOT NULL
    GROUP BY customer_unique_id, customer_type
),
tiered_buyers AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY net_revenue DESC) AS rev_quartile
    FROM buyer_summary
)
SELECT
    CASE
        WHEN rev_quartile = 1 THEN 'High-Value (Top 25%)'
        WHEN rev_quartile = 2 THEN 'Upper-Mid (25%-50%)'
        WHEN rev_quartile = 3 THEN 'Lower-Mid (50%-75%)'
        ELSE 'Low-Value (Bottom 25%)'
    END AS value_segment,
    COUNT(*) AS customers,
    ROUND(AVG(orders), 2) AS avg_orders_per_customer,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(discounts), 2) AS discounts,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM tiered_buyers
GROUP BY rev_quartile
ORDER BY rev_quartile;