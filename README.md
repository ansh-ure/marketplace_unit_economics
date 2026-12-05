# Marketplace Unit Economics & Profitability Optimization

An end-to-end **Business & Product Analytics** case study analyzing **98,199 valid marketplace order items** (R$ 13.49M GMV) built on the Brazilian E-Commerce (Olist) dataset. Using **Python**, **PostgreSQL**, and **Power BI**, this project models marketplace unit economics from GMV down to Contribution Profit, diagnoses margin leakage across categories, sellers, and promotional campaigns, and quantifies five commercial optimization levers.

![Executive Overview Dashboard](powerbi/01_executive_overview.png)

---

## Executive Summary & Key Findings

* **Baseline Marketplace Unit Economics:** Across **98,199 valid orders** (`R$ 13.49M` GMV, `R$ 137.42` AOV), total **Contribution Profit** reaches **`R$ 3.44M`** (`25.48%` contribution margin on GMV), after accounting for product COGS, customer discounts, shipping subsidies, and seller incentives.
* **Promotional Margin Dilution:** Heavy-discount acquisition campaigns (`CAMP_FLASH_SALE` and `CAMP_CATEGORY_BOOST`) drive volume (~15.8K orders each) but compress contribution margins significantly compared to organic orders (`NONE`) and loyalty campaigns (`CAMP_LOYALTY_VIP`).
* **Customer Retention Imbalance:** New buyers represent **94.38%** of net revenue (`92,070` unique buyers), whereas repeat buyers account for **5.62%** (`2,913` buyers)—indicating strong top-of-funnel acquisition alongside a major retention and repeat-monetization opportunity.
* **Category & Seller Concentration:** Top categories such as `watches_gifts`, `health_beauty`, and `bed_bath_table` anchor overall contribution profit, while a tail of high-volume, subsidy-heavy sellers erodes unit profitability.

---

## Strategic Recommendations & Scenario Impact

To move from diagnosis to action, `sql/05_scenario_analysis.sql` models five commercial interventions against the current baseline (`R$ 3,438,968` Contribution Profit; `25.48%` margin on GMV):

| Commercial Scenario | Contribution Profit (R$) | Profit Lift vs. Baseline (R$) | Margin on GMV (%) | Margin Lift (pp) |
| :--- | :---: | :---: | :---: | :---: |
| **0. Baseline (Current)** | 3,438,967.53 | 0.00 | 25.48% | 0.00 pp |
| **1. Cut Excess Discounts (-5 pp)** | 3,589,651.68 | **+150,684.15** | 26.60% | **+1.12 pp** |
| **2. Remove Subsidies on Bottom-30% Categories** | 3,474,978.51 | **+36,010.98** | 25.75% | **+0.27 pp** |
| **3. Targeted +3% Price Lift on Top 5 Categories** | 3,600,184.75 | **+161,217.22** | 26.68% | **+1.19 pp** |
| **4. Reallocate 25% of New-Buyer Promos to Repeat** | 3,576,545.27 | **+137,577.74** | 26.50% | **+1.02 pp** |

### Recommended Action Plan
1. **Implement Price & Take-Rate Optimization on Top Categories (+R$ 161.2K):** Test a controlled `+3%` price/take-rate adjustment on the top 5 profit-generating categories where price elasticity is lowest (`+1.19 pp` margin expansion).
2. **Tighten Flash-Sale Discount Caps (+R$ 150.7K):** Cap blanket discount depth by 5 percentage points on margin-dilutive campaigns while preserving conversion via minimum-basket thresholds.
3. **Shift Promotional Spend Toward Repeat Retention (+R$ 137.6K):** Reallocate 25% of first-order discount subsidies into targeted repeat-purchase incentives to improve customer lifetime value (LTV) and repeat order share.
4. **Rationalize Shipping Subsidies on Bottom-Decile Categories (+R$ 36.0K):** Eliminate marketplace-funded shipping subsidies on the bottom 30% of categories by contribution profit and enforce seller-shared freight thresholds.

---

## Dashboard Architecture (Power BI)

The interactive 5-page Power BI report (`powerbi/marketplace_unit_economics.pbix`) features global synced slicers (`order_date`, `category_name`, `customer_type`, `campaign_id`) and custom DAX measures:

1. **Executive Overview:** Top-line KPI cards, monthly Net Revenue vs. Contribution Margin trend, and a dynamic **GMV-to-Contribution Waterfall Bridge**.
2. **Product & Seller Analysis:** Top 15 categories by contribution profit, a Revenue vs. Margin quadrant scatter plot with benchmark reference lines, and a seller-level profitability table with conditional data bars.
3. **Promotion Analysis:** Organic vs. promoted performance comparison across `CAMP_FLASH_SALE`, `CAMP_CATEGORY_BOOST`, `CAMP_NEW_USER`, and `CAMP_LOYALTY_VIP`.
4. **Customer Segmentation:** New vs. Repeat buyer revenue/profit split and top 10 Brazilian states (`SP`, `RJ`, `MG`, etc.) by contribution profit.
5. **Scenario Analysis:** Side-by-side comparison of projected contribution profit and incremental profit lift across all five commercial scenarios.

### Additional Dashboard Views

| Product & Seller Analysis | Promotion Analysis |
| :---: | :---: |
| ![Product & Seller](powerbi/02_product_and_seller.png) | ![Promotion Analysis](powerbi/03_promotion_analysis.png) |

| Customer Segmentation | Scenario Analysis |
| :---: | :---: |
| ![Customer Segmentation](powerbi/04_customer_segmentation.png) | ![Scenario Analysis](powerbi/05_scenario_analysis.png) |

---

## Tech Stack & Repository Structure

* **Python (`pandas`, `numpy`):** Data cleaning, order validation (`delivered` status filtering), and unit-cost/subsidy modeling (`scripts/build_unit_economics.py`).
* **PostgreSQL:** Relational schema setup and modular analytical SQL queries (`sql/01` through `sql/05`) leveraging CTEs, window functions (`NTILE`, `ROW_NUMBER`), and scenario modeling.
* **Power BI:** Star-schema modeling, dynamic DAX measures, custom `UNION`/`ROW` waterfall bridge table, and synced multi-page filtering.

---

## How to Reproduce

1. **Data Preparation:** Place the raw Olist CSV files inside `data/raw/` and run `python scripts/build_unit_economics.py` to generate `data/processed/fact_order_items_valid.csv`.
2. **PostgreSQL Analysis:** Create a PostgreSQL database, import `fact_order_items_valid.csv`, and execute `sql/01_revenue_and_profitability.sql` through `sql/05_scenario_analysis.sql`.
3. **Power BI Report:** Open `powerbi/marketplace_unit_economics.pbix` in Power BI Desktop, update the data source path if prompted, and click **Home -> Refresh**.
