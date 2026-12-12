# Retail Sales & Customer Behavior Analytics

An end-to-end data analytics and business intelligence pipeline analyzing **500K+ retail transactions** to uncover revenue trends, product return drivers, and high-value customer segments using **Python**, **MySQL**, and **Power BI**.

---

## 📋 Table of Contents
- [Project Overview](#-project-overview)
- [Architecture & Workflow](#-architecture--workflow)
- [Tech Stack](#-tech-stack)
- [Key Performance Indicators (KPIs)](#-key-performance-indicators-kpis)
- [RFM Customer Segmentation](#-rfm-customer-segmentation)
- [Power BI Dashboard Views](#-power-bi-dashboard-views)
- [Repository Structure](#-repository-structure)
- [Setup & Execution](#-setup--execution)
- [Key Insights & Business Recommendations](#-key-insights--business-recommendations)

---

## 🎯 Project Overview
Retail businesses often struggle to separate top-line sales volume from profitable, repeat customer growth. This project processes over **500,000 raw transaction records** (Jul 2025 – Sep 2025) to:
1. Clean, standardize, and engineer behavioral features in **Python**.
2. Model and query core financial and retention metrics across **20+ MySQL queries**.
3. Segment customers into **4 actionable RFM cohorts** to guide targeted retention and win-back campaigns.
4. Deliver an interactive **6-view Power BI executive dashboard** for self-service stakeholder reporting.

---

## 🔄 Architecture & Workflow

1. **Data Ingestion & Cleaning (Python):** Handled missing customer IDs, removed duplicate invoice entries, standardized timestamps, flagged cancelled/returned orders, and engineered tenure and basket-size features.
2. **Exploratory Data Analysis (Matplotlib):** Visualized hourly/daily order distributions, seasonal revenue spikes, and return-rate outliers prior to database loading.
3. **Relational Warehousing & KPI Querying (MySQL):** Loaded cleaned fact and dimension tables into MySQL and authored 20+ modular SQL queries using CTEs, window functions, and cohort self-joins.
4. **Customer Segmentation (Python & SQL):** Scored customers on Recency, Frequency, and Monetary value to classify the user base into 4 distinct behavioral cohorts.
5. **Executive Reporting (Power BI):** Built a 6-page interactive report connected to MySQL views with dynamic slicers for region, product category, time period, and customer segment.

---

## 🛠 Tech Stack
* **Data Processing & EDA:** Python (`Pandas`, `NumPy`, `Matplotlib`)
* **Database & Querying:** MySQL (CTEs, Window Functions, Indexing, Views)
* **BI & Visualization:** Microsoft Power BI (`DAX`, Star Schema Modeling)

---

## 📊 Key Performance Indicators (KPIs)
Across 20+ SQL scripts, the pipeline tracks **7+ core retail KPIs**:

| KPI | Definition / Formula | Business Purpose |
| :--- | :--- | :--- |
| **Total Net Revenue** | $\sum (\text{Quantity} \times \text{Unit Price}) - \text{Returns}$ | Measures true top-line sales performance after cancellations. |
| **MoM Revenue Growth** | $\frac{\text{Revenue}_t - \text{Revenue}_{t-1}}{\text{Revenue}_{t-1}} \times 100$ | Tracks month-over-month sales momentum and seasonality. |
| **Average Order Value (AOV)** | $\frac{\text{Total Net Revenue}}{\text{Total Completed Orders}}$ | Evaluates basket size and upsell effectiveness. |
| **Repeat Purchase Rate** | $\frac{\text{Customers with } > 1 \text{ Order}}{\text{Total Active Customers}} \times 100$ | Measures customer stickiness and post-purchase retention. |
| **Product Return Rate** | $\frac{\text{Returned Units or Orders}}{\text{Total Sold Units or Orders}} \times 100$ | Identifies high-return SKUs and quality/fulfillment issues. |
| **Customer Lifetime Value (CLV)** | $\text{AOV} \times \text{Purchase Frequency} \times \text{Avg Lifespan}$ | Benchmarks long-term revenue contribution per buyer. |
| **Cohort Retention Rate** | $\%$ of acquisition cohort active in Month $N$ | Tracks decay in buyer engagement over subsequent months. |

---

## 👥 RFM Customer Segmentation
Customers were scored from `1` to `5` across **Recency** (days since last purchase), **Frequency** (total completed orders), and **Monetary** (total net spend), and grouped into **4 strategic cohorts**:

| Cohort | RFM Profile | Behavioral Characteristics | Recommended Action |
| :--- | :--- | :--- | :--- |
| **1. Champions (High-Value)** | High R, High F, High M | Buy most recently, order frequently, and drive the largest share of repeat revenue. | Reward with VIP loyalty perks, early product access, and referral incentives. |
| **2. Loyal & Potential Loyalists** | High-Mid R, Mid F, Mid M | Consistent repeat buyers with strong upside to increase basket size. | Target with personalized cross-sell bundles and tiered spend thresholds. |
| **3. At-Risk / Hibernating** | Low R, High-Mid F, High-Mid M | Previously strong buyers whose purchase frequency has stalled. | Trigger automated win-back emails and time-limited reactivation discounts. |
| **4. New / Occasional Buyers** | Varied R, Low F, Low M | One-time or low-frequency shoppers with minimal historical spend. | Nurture via post-purchase onboarding flows to drive a second conversion. |

---

## 📈 Power BI Dashboard Views
The Power BI report (`reports/Retail_Analytics_Dashboard.pbix`) consists of **6 interactive views**:

1. **Executive Summary:** High-level KPI cards (Net Revenue, Orders, AOV, Repeat Rate, Return Rate) with MoM trendlines.
2. **Sales & Seasonality Trends:** Daily, weekly, and monthly revenue breakdowns by region and sales channel.
3. **Product & Category Performance:** Top-performing SKUs, margin drivers, and Pareto (80/20) revenue concentration.
4. **Returns & Cancellation Analysis:** Root-cause breakdown of return rates across categories, price tiers, and fulfillment regions.
5. **RFM Cohort Explorer:** Interactive scatter plots and cohort distribution matrices comparing the 4 customer segments.
6. **Customer Retention & Repeat Behavior:** Cohort retention heatmaps and time-between-orders distributions.

*(Note: Static exports of all 6 views are available in `reports/Executive_Summary_Report.pdf`.)*

---

## 📁 Repository Structure

```text
retail-sales-customer-analytics/
├── README.md                              # Project documentation and methodology
├── data/
│   └── sample_transactions.csv            # Sample schema dataset (500K+ full dataset excluded for size)
├── notebooks/
│   ├── 01_data_cleaning_and_eda.ipynb     # Data cleaning, feature engineering, and Matplotlib EDA
│   └── 02_rfm_segmentation.ipynb          # RFM scoring, cohort clustering, and validation plots
├── sql/
│   ├── 01_schema_and_indexes.sql          # MySQL DDL setup and performance indexing
│   ├── 02_kpi_tracking_queries.sql        # 20+ queries covering revenue, AOV, repeat, and return KPIs
│   └── 03_rfm_and_cohort_views.sql        # SQL views feeding the Power BI data model
└── reports/
    ├── Retail_Analytics_Dashboard.pbix    # Interactive Power BI report (6 views)
    └── Executive_Summary_Report.pdf       # PDF export of dashboard views & strategic findings
