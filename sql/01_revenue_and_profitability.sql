-- Purpose: Overall unit KPIs, monthly trend, and category margin

-- 1. Overall market place unit economics summary
WITH order_level AS (
	SELECT
		order_id,
		SUM(gmv) AS order_gmv
	FROM fact_order_items_valid
	GROUP BY order_id
)
SELECT
    COUNT(DISTINCT f.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(AVG(o.order_gmv), 2) AS avg_order_value_gmv,
    ROUND(SUM(f.gmv), 2) AS total_gmv,
    ROUND(SUM(f.discount_amount), 2) AS total_discounts,
    ROUND(SUM(f.net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(f.cogs), 2) AS total_cogs,
    ROUND(SUM(f.gross_profit), 2) AS total_gross_profit,
    ROUND(100.0 * SUM(f.gross_profit) / NULLIF(SUM(f.net_revenue), 0), 2) AS gross_margin_pct,
    ROUND(SUM(f.shipping_subsidy), 2) AS total_shipping_subsidy,
    ROUND(SUM(f.seller_incentive), 2) AS total_seller_incentive,
    ROUND(SUM(f.contribution_profit), 2) AS total_contribution_profit,
    ROUND(100.0 * SUM(f.contribution_profit) / NULLIF(SUM(f.net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid f
LEFT JOIN order_level o ON f.order_id = o.order_id;



-- 2. Monthly Revenue, Discounts, Subsidies & Contribution margin trend
SELECT
    order_month,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(gmv), 2) AS gmv,
    ROUND(SUM(discount_amount), 2) AS discounts,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(shipping_subsidy + seller_incentive), 2) AS promo_and_subsidy_cost,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
WHERE order_month IS NOT NULL
GROUP BY order_month
ORDER BY order_month;



-- 3. Profitability by Product Category (Limiting to top 15)
SELECT
    category_name,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(gmv), 2) AS gmv,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(gross_profit), 2) AS gross_profit,
    ROUND(100.0 * SUM(gross_profit) / NULLIF(SUM(net_revenue), 0), 2) AS gross_margin_pct,
    ROUND(SUM(shipping_subsidy), 2) AS shipping_subsidy,
    ROUND(SUM(seller_incentive), 2) AS seller_incentive,
    ROUND(SUM(contribution_profit), 2) AS contribution_profit,
    ROUND(100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0), 2) AS contribution_margin_pct
FROM fact_order_items_valid
GROUP BY category_name
ORDER BY net_revenue DESC
LIMIT 15;