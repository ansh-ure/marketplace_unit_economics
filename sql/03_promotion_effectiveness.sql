-- Purpose : Evaluate promo vs organic performance and margin ending campaigns

-- 1. Promoted vs non promoted orders comparison
WITH order_promo AS (
    SELECT
        order_id,
        MAX(CASE WHEN discount_pct > 0 OR campaign_id <> 'NONE' THEN 1 ELSE 0 END) AS is_promoted,
        SUM(gmv) AS order_gmv,
        SUM(discount_amount) AS order_discount,
        SUM(net_revenue) AS order_net_revenue,
        SUM(contribution_profit) AS order_contribution_profit
    FROM fact_order_items_valid
    GROUP BY order_id
)
SELECT
    CASE WHEN is_promoted = 1 THEN 'Promoted' ELSE 'Non-Promoted (Organic)' END AS promo_status,
    COUNT(order_id) AS orders,
    ROUND(AVG(order_gmv), 2) AS avg_order_gmv,
    ROUND(SUM(order_gmv), 2) AS total_gmv,
    ROUND(SUM(order_discount), 2) AS total_discounts,
    ROUND(100.0 * SUM(order_discount) / NULLIF(SUM(order_gmv), 0), 2) AS effective_discount_pct,
    ROUND(SUM(order_net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(order_contribution_profit), 2) AS total_contribution_profit,
    ROUND(100.0 * SUM(order_contribution_profit) / NULLIF(SUM(order_net_revenue), 0), 2) AS contribution_margin_pct
FROM order_promo
GROUP BY is_promoted
ORDER BY is_promoted DESC;



-- 2. Campaign level performance and margin erosion check
SELECT
    campaign_id,
    promo_type,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(100.0 * AVG(discount_pct), 2) AS avg_discount_pct,
    ROUND(SUM(gmv), 2) AS total_gmv,
    ROUND(SUM(discount_amount), 2) AS total_discounts,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(shipping_subsidy), 2) AS shipping_subsidy,
    ROUND(SUM(seller_incentive), 2) AS seller_incentive,
    ROUND(SUM(contribution_profit), 2) AS total_contribution_profit,
    ROUND(AVG(contribution_profit), 2) AS avg_contribution_per_item,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
GROUP BY campaign_id, promo_type
ORDER BY contribution_margin_pct ASC;



-- 3. Discount Depth Buckets vs volume and contribution margin
SELECT
    CASE
        WHEN discount_pct = 0 THEN '0% (No Discount)'
        WHEN discount_pct <= 0.10 THEN '0.1% - 10%'
        WHEN discount_pct <= 0.16 THEN '10.1% - 16%'
        ELSE '> 16%'
    END AS discount_tier,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(discount_amount), 2) AS discount_cost,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
GROUP BY 1
ORDER BY MIN(discount_pct);