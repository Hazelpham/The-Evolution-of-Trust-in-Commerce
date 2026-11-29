# 📊 Phase 1: Diagnosing the Pain — Web2 E-Commerce Analysis

### *Quantifying logistics bottlenecks, trust erosion, and financial exposure in Brazil's largest marketplace (Olist)*

[← Back to Main Project](../README.md)

---

## 🎯 Executive Summary

Centralized Web2 marketplaces rely on post-hoc dispute resolution and star ratings to manage trust. Analyzing **96,470 valid delivered orders** from the **Olist Brazilian E-Commerce** dataset (Sep 2016 – Aug 2018) using **Google BigQuery (SQL)** exposes a systemic trust deficit:

- **6.77%** of delivered orders (**6,534 orders**) arrived late — averaging **10.62 days** behind schedule (median **7 days**, P90 **22 days**).
- **8.1× trust collapse:** Late deliveries plunge from **4.29 ★** (6.62% 1-star) down to **2.27 ★** (**53.77%** 1-star). Despite making up only **6.77%** of volume, late orders generate **36.69% of all 1-star reviews** on the platform.
- **72.22%** of late deliveries are driven by **Carrier Transit Delay** (not sellers), disproportionately hitting cross-state corridors (**8.05%** vs. **4.51%** same-state) and Northeast states (**AL 21.41%**, **MA 17.43%**).
- **R$ 1.15M GMV exposed:** Late orders carry higher AOV (**R$ 176.14** vs. **R$ 158.64**) and freight (**R$ 25.25** vs. **R$ 22.61**), creating a clear target pool for **Phase 2 Smart Contract Escrow** automation.

---

## 🛠️ Tech Stack & Workflow

| Stage | Tool | Role |
| :--- | :--- | :--- |
| **Data Audit, Cleaning & Mart** | **SQL (Google BigQuery)** | Granularity audit, deduplication (`ROW_NUMBER`), type casting, business-rule standardization (`CASE WHEN`), and fan-out-safe multi-table `JOIN`s (`olist_raw` → `olist_analytics.orders_clean`). |
| **Statistical Analysis & Charts** *(next)* | **Python** *(Pandas, SciPy, Matplotlib, Seaborn)* | Correlation & hypothesis testing, publication-ready charts, and exporting the Escrow CSV for Phase 2. |
| **V2.0 Roadmap** *(planned)* | Tableau / Power BI, ML, Excel | Interactive Brazil geo-dashboards, predictive late-delivery classifier, and ROI financial model. |

---

## 📂 Folder Structure

```text
phase-1-olist-web2-analysis/
├── README.md                                  # End-to-end case study & findings (this file)
├── data/                                      # Raw Olist CSVs (gitignored)
├── sql/                                       # BigQuery Standard SQL pipeline
│   ├── 01_data_audit.sql                      # Raw table profiling (granularity, NULLs, anomalies)
│   ├── 02_data_cleaning_and_mart.sql          # Cleaned order-level mart (olist_analytics.orders_clean)
│   ├── 03_kpi_and_logistics_bottlenecks.sql   # Headline KPIs, state/route bottlenecks & root cause
│   ├── 04_delay_vs_trust.sql                  # Delay buckets vs. review scores & 1-star share
│   └── 05_financial_impact_and_escrow.sql     # GMV/AOV exposure & Phase 2 Escrow candidate pool
├── notebooks/                                 # Python statistical analysis & visualization (in progress)
└── findings/                                  # Exported charts (PNG) & Escrow input CSV (in progress)
```

---

## 1️⃣ Data Selection & Cleaning Pipeline

**Source:** [Olist Brazilian E-Commerce Public Dataset (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

### Why 6 of 9 Tables?
To keep the analytical model lean and purpose-driven for V1.0, we ingested only the **6 core tables** required to answer Q1–Q3:
- **Included (6):** `olist_orders_dataset`, `olist_order_reviews_dataset`, `olist_order_items_dataset`, `olist_order_payments_dataset`, `olist_customers_dataset`, `olist_sellers_dataset`.
- **Deferred (3):** `olist_geolocation_dataset` (58 MB lat/long coordinates — reserved for V2.0 BI maps), `olist_products_dataset` & `product_category_name_translation` (reserved for optional category drilldown).

### Data Audit & Cleaning Rules (`01_data_audit.sql` → `02_data_cleaning_and_mart.sql`)

| Audit Finding (Raw Data) | Cleaning Rule Applied | Result |
| :--- | :--- | :--- |
| **99,441** raw orders; **2,963** non-delivered + **8** `delivered` orders missing actual delivery date | Filter `order_status = 'delivered'` with valid non-null timestamps | **96,470** valid delivered orders |
| **551** duplicate `order_id` rows in `reviews` (99,224 rows / 98,673 orders) | Deduplicate via `ROW_NUMBER()` keeping latest `review_answer_timestamp` | 1:1 order-to-review join (0 fan-out) |
| **1:N** grain in `order_items` (112,650 rows) & `payments` (103,886 rows) | Pre-aggregate (`GROUP BY order_id`) in CTEs before joining | Exact order GMV & payment totals |
| **23** carrier-scan anomalies (`delivered_customer_date < delivered_carrier_date`) | Guard `carrier_transit_days` with `CASE WHEN` → `NULL` instead of negative days | Clean transit metrics without dropping orders |
| `order_estimated_delivery_date` stored at midnight (`00:00:00`) | Compare calendar dates via `DATE_DIFF(DATE(actual), DATE(estimated), DAY)` | Same-day delivery fairly counted as on-time |

---

## 2️⃣ Business Questions & SQL Findings

### Q1: Logistics Bottlenecks — *Where & why do deliveries fail?*
**SQL:** [`03_kpi_and_logistics_bottlenecks.sql`](sql/03_kpi_and_logistics_bottlenecks.sql)

| Metric | Result |
| :--- | :--- |
| **Valid Delivered Orders** (Sep 2016 – Aug 2018) | **96,470** |
| **Late Orders (`delay_days > 0`)** | **6,534** (**6.77%**) |
| **Delay Severity (Late Orders Only)** | Avg **10.62d** · Median **7d** · P90 **22d** · Max **188d** |
| **Total Delivery Time (On-Time vs. Late)** | **10.94 days** vs. **33.91 days** (**3.1×** slower) |

- **Geographic Concentration (States ≥ 200 orders):** Worst failure rates cluster in the Northeast — **AL (21.41%)**, **MA (17.43%)**, **SE (15.22%)**, **PI (13.87%)**, **CE (13.76%)**, plus high-volume **RJ (12.11%, 1,495 late orders)**.
- **Cross-State Vulnerability:** Cross-state corridors fail nearly **2×** more often (**8.05%** across 61,780 orders vs. **4.51%** same-state). Top bottleneck routes originate from São Paulo: `SP -> AL` (**23.92%**), `SP -> MA` (**18.90%**), `SP -> PI` (**16.41%**), `SP -> RJ` (**14.13%**, 1,152 late orders).
- **Systemic Seasonal Spikes:** Late rate surged to **12.40%** during Nov 2017 (Black Friday) and peaked at **14.13% → 18.96%** in Feb–Mar 2018 (Correios postal strike).
- **Root-Cause Attribution (Late Orders):**
  - **Carrier Transit Delay:** **72.22%** (**4,719 orders**) — sellers handed off in **3.02 days**, but carriers took **31.56 days** in transit.
  - **Seller Handoff Delay:** **27.76%** (**1,814 orders**) — sellers missed shipping deadlines (avg **13.87 days** to hand off).

---

### Q2: Trust Erosion — *How do delays destroy customer trust?*
**SQL:** [`04_delay_vs_trust.sql`](sql/04_delay_vs_trust.sql)

| Delay Bucket | Reviewed Orders | % of Orders | Avg Review Score | 1-Star Rate | 5-Star Rate |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Early (`< 0d`)** | 88,163 | 92.01% | **4.29 ★** | 6.59% | 62.44% |
| **On-Time (`= 0d`)** | 1,280 | 1.34% | **4.03 ★** | 8.52% | 50.62% |
| **Late 1–3d** | 1,852 | 1.93% | **3.29 ★** | 25.11% | 33.15% |
| **Late 4–7d** | 1,748 | 1.82% | **2.10 ★** | **58.58%** | 14.07% |
| **Late >7d** | 2,781 | 2.90% | **1.70 ★** | **69.83%** | 7.01% |

- **Trust-Collapse Inflection Point:** Crossing **4 days late** triggers a dramatic cliff — 1-star probability more than doubles from **25.11%** (`Late 1–3d`) to **58.58%** (`Late 4–7d`), and hits **69.83%** beyond 7 days.
- **Disproportionate Damage:** Late deliveries account for just **6.77%** of delivered orders, yet drive **36.69% (3,431 of 9,351)** of **all 1-star reviews** across the entire marketplace.

---

### Q3: Financial Exposure & Escrow Pool — *What is at stake?*
**SQL:** [`05_financial_impact_and_escrow.sql`](sql/05_financial_impact_and_escrow.sql)

| Delivery Status | Orders | Total GMV (BRL) | % of Total GMV | Avg Order Value (BRL) | Avg Freight (BRL) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **On-Time / Early** | 89,936 | R$ 14,267,502.70 | 92.54% | R$ 158.64 | R$ 22.61 |
| **Late** | 6,534 | **R$ 1,150,892.13** | **7.46%** | **R$ 176.14** | **R$ 25.25** |

#### Smart Contract Escrow Trigger Sensitivity (20% Auto-Refund Benchmark)

| Policy Tier | Eligible Orders | % of Orders | Exposed GMV (BRL) | Est. 20% Refund Pool (BRL) | Avg Refund / Order | Avg Score | 1-Star Rate |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Strict (`≥ 1d late`)** | 6,534 | 6.77% | R$ 1,150,892.13 | R$ 230,178.43 | R$ 35.23 | 2.27 ★ | 53.77% |
| **Balanced (`≥ 4d late`) ⭐** | **4,664** | **4.83%** | **R$ 855,936.84** | **R$ 171,187.37** | **R$ 36.70** | **1.85 ★** | **65.49%** |
| **Severe (`≥ 7d late`)** | 3,345 | 3.47% | R$ 607,587.82 | R$ 121,517.56 | R$ 36.33 | 1.73 ★ | 68.79% |

> 🔜 *Next milestone: Python statistical validation (Spearman correlation, Mann-Whitney U test) and publication-ready charts will be added to `notebooks/` and embedded above.*

---

## 3️⃣ Strategic Recommendations (Web2 → Web3 Bridge)

### Short-Term (Web2 Operations)
- **Prioritize Carrier SLAs over Blanket Seller Penalties:** Since **72.22%** of delays occur in carrier transit, renegotiating carrier contracts and adding regional fulfillment hubs for `SP -> Northeast` and `SP -> RJ` corridors addresses the primary bottleneck.
- **Dynamic Delivery-Date Buffers:** Recalibrate estimated delivery dates during peak risk windows (Black Friday, postal disruptions) to prevent avoidable expectation breaches.

### Structural Innovation (Web3 Bridge → Phase 2 & Phase 3)
- **Automated Smart Contract Escrow (`≥ 4 days late` trigger):** Instead of forcing frustrated buyers into manual support tickets after trust has already collapsed (65.49% 1-star rate), lock funds in a Solidity Escrow contract that **automatically releases a 20% penalty refund (~R$ 36.70/order)** once `delay_days >= 4`.
- **Direct Input to Phase 2 & Phase 3:** All **6,534 late orders** are materialized in `olist_analytics.escrow_simulation_pool` to run automated batch payouts in **Phase 2 (`web3.py` + Solidity)**, while the **R$ 36.70** average refund sets up the critical **Phase 3 Ethereum Gas Fee Cost-Benefit Analysis**.

---

## ➡️ Next Phase

**[→ Continue to Phase 2: Blockchain Escrow Solution](../phase-2-blockchain-solution/)**
