# Olist E-Commerce Sales & Delivery Performance (SQL + Power BI)

An end-to-end data analytics project built on the 9-table Brazilian E-Commerce (Olist) dataset, covering relational data cleaning and analytical querying in MySQL Workbench and executive visualization in Power BI.

![Dashboard Preview](olist-ecommerce%20Dashboard.png)

## Key Insights & Metrics
- **Delivered Revenue:** `13.22M`
- **Delivered Orders:** `96K`
- **Late Delivery Rate:** `7.99%`
- **Payment Mix:** Credit card leads with `78.46%` of total payment value (`12.1M`), followed by boleto (`17.96%` / `2.77M`).
- **Delivery Impact on Customer Satisfaction:** Average review scores drop sharply on late deliveries (`2.57`) compared to on-time/early deliveries (`4.29`).

## Technical Workflow
1. **Data Engineering & Cleaning (MySQL Workbench):**
   - Ingested 9 relational tables (`orders`, `order_items`, `customers`, `products`, `category_translation`, `order_reviews`, `order_payments`, `sellers`, `geolocation`).
   - Normalized string timestamps into `DATETIME` using `STR_TO_DATE`, handled safe-update constraints, and indexed join keys (`order_id`, `seller_id`) alongside CTE-based aggregations to resolve memory timeouts (`Error 2013`).
2. **SQL Analytical Queries (`olist_analysis.sql`):**
   - Monthly & cumulative revenue trends
   - Top 10 product categories by revenue
   - State-wise revenue distribution
   - Payment method breakdown & installment behavior
   - Top-performing sellers by revenue & order count
   - Delivery timeliness vs. average customer review score
3. **Power BI Dashboard (`olist_sales_delivery_dashboard.pbix`):**
   - Designed a 1-page executive dashboard combining KPI cards, line trends, ranked bar charts, and payment share visuals with Power Query ratio formatting.

## Repository Files
- `olist_analysis.sql` — Data cleaning, indexing, and analytical SQL queries
- `*.csv` — Exported query result datasets feeding the Power BI visuals
- `olist_sales_delivery_dashboard.pbix` — Interactive Power BI report
- `olist-ecommerce Dashboard.png` — Dashboard preview image
