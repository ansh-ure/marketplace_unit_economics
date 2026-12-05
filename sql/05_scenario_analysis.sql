-- Purpose : Quantify profitability & margin impact of commercial scenarios

WITH category_margins AS (
    SELECT
        category_name,
        100.0 * SUM(contribution_profit) / NULLIF(SUM(net_revenue), 0) AS base_contrib_margin_pct,
        SUM(net_revenue) AS base_cat_net_revenue
    FROM fact_order_items_valid
    GROUP BY category_name
),
top_categories AS (
    SELECT category_name
    FROM category_margins
    ORDER BY base_cat_net_revenue DESC
    LIMIT 5
),
base_rows AS (
    SELECT
        f.*,
        cm.base_contrib_margin_pct,
        CASE WHEN tc.category_name IS NOT NULL THEN 1 ELSE 0 END AS is_top_cat
    FROM fact_order_items_valid f
    LEFT JOIN category_margins cm ON f.category_name = cm.category_name
    LEFT JOIN top_categories tc ON f.category_name = tc.category_name
),
scenarios AS (
    -- 0. Baseline
    SELECT
        '0_Baseline_Current' AS scenario_name,
        SUM(net_revenue) AS total_net_revenue,
        SUM(contribution_profit) AS total_contribution_profit
    FROM base_rows

    UNION ALL

    -- 1. Reduce discount_pct by 5 percentage points (floored at 0)
    SELECT
        '1_Cut_Discounts_5pp' AS scenario_name,
        SUM(gmv * (1.0 - GREATEST(discount_pct - 0.05, 0.0))) AS total_net_revenue,
        SUM(
            (gmv * (1.0 - GREATEST(discount_pct - 0.05, 0.0)))
            - (cogs + shipping_subsidy + seller_incentive)
        ) AS total_contribution_profit
    FROM base_rows

    UNION ALL

    -- 2. Remove shipping subsidies on categories with baseline contribution margin < 10%
    SELECT
        '2_No_Subsidy_Low_Margin_Cats' AS scenario_name,
        SUM(net_revenue) AS total_net_revenue,
        SUM(
            net_revenue - (
                cogs
                + CASE WHEN COALESCE(base_contrib_margin_pct, 0) < 10.0 THEN 0.0 ELSE shipping_subsidy END
                + seller_incentive
            )
        ) AS total_contribution_profit
    FROM base_rows

    UNION ALL

    -- 3. +3% price increase on Top 5 categories by net revenue (holding unit COGS & discount_pct constant)
    SELECT
        '3_Plus_3pct_Price_Top5_Cats' AS scenario_name,
        SUM(
            CASE
                WHEN is_top_cat = 1 THEN (gmv * 1.03) * (1.0 - discount_pct)
                ELSE net_revenue
            END
        ) AS total_net_revenue,
        SUM(
            CASE
                WHEN is_top_cat = 1 THEN ((gmv * 1.03) * (1.0 - discount_pct)) - (cogs + shipping_subsidy + seller_incentive)
                ELSE contribution_profit
            END
        ) AS total_contribution_profit
    FROM base_rows

    UNION ALL

    -- 4. Reallocate 25% of discount spend on New/Single-order buyers toward Repeat buyers (same total discount pool)
    SELECT
        '4_Redirect_Promos_To_Repeat_Buyers' AS scenario_name,
        SUM(
            CASE
                WHEN customer_type = 'New' THEN gmv * (1.0 - discount_pct * 0.75)
                ELSE gmv * (1.0 - discount_pct)
            END
        ) AS total_net_revenue,
        SUM(
            CASE
                WHEN customer_type = 'New' THEN (gmv * (1.0 - discount_pct * 0.75)) - (cogs + shipping_subsidy + seller_incentive)
                ELSE contribution_profit
            END
        ) AS total_contribution_profit
    FROM base_rows
),
baseline_ref AS (
    SELECT
        total_net_revenue AS base_rev,
        total_contribution_profit AS base_cp
    FROM scenarios
    WHERE scenario_name = '0_Baseline_Current'
)
SELECT
    s.scenario_name,
    ROUND(s.total_net_revenue, 2) AS net_revenue,
    ROUND(s.total_contribution_profit, 2) AS contribution_profit,
    ROUND(100.0 * s.total_contribution_profit / NULLIF(s.total_net_revenue, 0), 2) AS contribution_margin_pct,
    ROUND(s.total_contribution_profit - b.base_cp, 2) AS delta_contribution_vs_base,
    ROUND(
        (100.0 * s.total_contribution_profit / NULLIF(s.total_net_revenue, 0))
        - (100.0 * b.base_cp / NULLIF(b.base_rev, 0)),
        2
    ) AS delta_margin_pp
FROM scenarios s
CROSS JOIN baseline_ref b
ORDER BY s.scenario_name;