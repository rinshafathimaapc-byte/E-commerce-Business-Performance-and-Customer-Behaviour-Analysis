# E-commerce Business Performance and Customer Behaviour Analysis

**Maven Fuzzy Factory | AnalystLab Africa Experience Lab, Week 2 (Track 1: Data Analytics)**

An end-to-end analysis of an e-commerce company's website traffic, orders, products and refunds, using **MySQL**, **Power Query** and **Microsoft Power BI**. The project answers ten business questions with SQL, builds a two-page interactive dashboard, and ends with seven business insights and recommendations.

---

## Business Problem

Maven Fuzzy Factory wants to understand how its website performs, how customers interact with its products, which marketing channels generate sales, and how it can improve revenue and customer conversion. Management supplied historical website session, pageview, order, product and refund data.

**Objective:** use data to identify business performance gaps, understand customer behaviour and recommend ways to improve e-commerce performance.

## Tools Used

| Area | Tool |
|---|---|
| Data storage and analysis | MySQL (MySQL Workbench) |
| Data cleaning and modelling | Power Query, Power BI data model |
| Dashboard | Microsoft Power BI (DAX measures, slicers) |
| Reporting | PDF analytical report |

## Dataset

Six tables plus a data dictionary:

| Table | Description | Primary key |
|---|---|---|
| `website_sessions` | One row per website visit: traffic source, campaign, device type, referer, repeat-session flag | `website_session_id` |
| `website_pageviews` | One row per page viewed in a session | `website_pageview_id` |
| `orders_mav` | One row per order: price, cost of goods sold, items purchased | `order_id` |
| `order_items` | One row per item in an order | `order_item_id` |
| `order_item_refunds` | One row per refunded item with the refund amount | `order_item_refund_id` |
| `products` | One row per product (4 products) | `product_id` |

**Relationships used in the Power BI model**

- `website_sessions` 1 : 1 `orders_mav` on `website_session_id`
- `orders_mav` 1 : many `order_items` on `order_id`
- `products` 1 : many `order_items` on `product_id`
- `order_items` 1 : 1 `order_item_refunds` on `order_item_id`
- `website_sessions` 1 : many `website_pageviews` on `website_session_id`

> The raw CSV files are not included in this repository because of their size. Add them locally to reproduce the analysis.

## Data Cleaning and Preparation

1. Imported the CSV files into MySQL (`LOAD DATA LOCAL INFILE`).
2. Fixed the first column name in every table (the CSV files carried a hidden byte-order mark).
3. Renamed the refunds key column to match the data dictionary.
4. Converted `created_at` from text to `DATETIME` in every table (new column, `STR_TO_DATE`, drop the old column, rename).
5. In Power Query: removed an accidental filter, cleaned the hidden carriage return in `http_referer`, replaced `NULL` with `Direct`, and created a `marketing_channel` column (Direct, Organic Search, Paid + source).
6. In the Power BI model: removed the redundant refunds-to-orders relationship (it created ambiguous filter paths) and activated orders to order items.

Blank `utm_*` fields are not errors. They mean the session did not come from a paid campaign, so these rows were kept and labelled instead of deleted.

The full MySQL script is in [`sql/data_preparation_steps.sql`](sql/data_preparation_steps.sql).

## SQL Business Analysis

| # | Question | Result |
|---|---|---|
| 1 | Total number of unique orders | **32,313** |
| 2 | Total revenue | **$1,938,509.75** |
| 3 | Top products by revenue | The Original Mr. Fuzzy ($1,211,057.74), The Forever Love Bear ($347,702.04), The Birthday Sugar Panda ($229,260.15), The Hudson River Mini bear ($150,489.82) |
| 4 | Best-performing product types | The Original Mr. Fuzzy (24,226 orders) |
| 5 | Marketing source with most sessions | **gsearch** (316,035 sessions) |
| 6 | Device with most traffic | **Desktop** (327,027 vs 145,844 mobile) |
| 7 | Session-to-order conversion rate | **6.83%** |
| 8 | Number and value of refunds | **1,731 refunds, $85,338.69** |
| 9 | Highest and lowest revenue months | **December** ($228,380.56) and **April** ($112,258.91) |
| 10 | Average order value | **$59.99** |

All queries are in the [`sql/`](sql/) folder, and screenshots of each query and result are in the report.

## Power BI Dashboard

**Page 1: Business Performance Overview**

- KPI cards: Total Orders, Total Revenue, Total Refunds, Average Order Value, Website Sessions, Conversion Rate
- Visuals: revenue over time, revenue by product, items sold by product, sessions by marketing channel, sessions by device type
- Slicers: year, product, traffic source, device type

**Page 2: Refund Analysis**

- KPI cards: Total Refund Amount, Number of Refunds, Refund Rate, Average Refund Amount, Refund % of Revenue, Net Revenue
- Visuals: refunds by month, refund amount and refund rate by product, refund rate by calendar month, product summary table

![Dashboard page 1](screenshots/dashboard_page1.png)
![Dashboard page 2](screenshots/dashboard_page2.png)

**Key DAX measures**

```DAX
Total Revenue       = SUM('order_items'[price_usd])
Conversion Rate     = DIVIDE([Total Orders], [Total Sessions], 0)
Refund Rate         = DIVIDE([Number of Refunds], [Items Sold], 0)
Refund % of Revenue = DIVIDE([Total Refund Amount], [Total Revenue], 0)
Net Revenue         = [Total Revenue] - [Total Refund Amount]
```

## Key Insights and Recommendations

1. **One product drives most revenue.** The Original Mr. Fuzzy earns 62.5% of revenue. Protect its supply and quality, and grow the other three products with bundles and cross-selling.
2. **Traffic depends on Google search.** gsearch brings 66.8% of sessions. Test and scale other channels to reduce risk.
3. **Desktop dominates traffic.** Desktop is 69.2% of sessions. Compare conversion by device and fix the mobile experience if mobile converts worse.
4. **Conversion is the biggest opportunity.** Only 6.83% of sessions convert. One extra percentage point would add about 4,700 orders (roughly $284,000).
5. **Orders are small.** The average order is $59.99 with about 1.24 items. Use bundles, cross-sell suggestions and a free-shipping threshold.
6. **Refunds cost 4.4% of revenue.** The Birthday Sugar Panda has the highest refund rate (6.04%), and Mr. Fuzzy accounts for about 72% of refund value. Investigate quality and descriptions, and set a refund-rate target.
7. **Sales are seasonal.** December is the strongest month and April the weakest. Plan inventory and marketing around the pattern.

## Limitations and Next Steps

- Only four products and no category field, so category-level analysis was not possible.
- Monthly revenue was grouped across all years. A year-by-month view would show growth more clearly.
- Conversion was not broken down by channel or device.
- Profitability (gross margin from cost of goods sold) and a pageview funnel analysis are natural next steps.

## Repository Structure

```
.
├── README.md
├── sql/
│   ├── data_preparation_steps.sql
│   └── business_analysis_queries.sql
├── dashboard/
│   └── Maven_Fuzzy_Factory_Dashboard.pbix
├── reports/
│   ├── Maven_Fuzzy_Factory_Analytical_Report.pdf
│   └── Business_Insights_and_Recommendations.pdf
└── screenshots/
    ├── dashboard_page1.png
    └── dashboard_page2.png
```

## Author

**Rinsha Fathima PC**
BSc Mathematics | Aspiring Data Analyst

Completed as part of the AnalystLab Africa Experience Lab Internship Programme. #AnalystLabAfrica

