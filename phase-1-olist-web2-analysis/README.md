# 📦 Phase 1 — When a Late Package Breaks Trust

### *How 7% of orders account for more than a third of all 1-star reviews on Brazil's largest marketplace*

[← Back to Main Project](../README.md)

---

## The Story in 30 Seconds

An online marketplace sells a promise: *your order will arrive by this date*. I analyzed 96,470 delivered orders from Olist (Brazil, 2016–2018) using BigQuery SQL and Python to find out *what happens when that promise breaks*.

1. **Small in volume, huge in damage.** Only 6.8% of orders arrive late, yet they account for 36.7% of all 1-star reviews.
2. **Broken promises — not slow shipping — destroy trust.** Customers waiting 22–30 days for an *on-time* package leave only 9.9% 1-star reviews, while faster orders (8–14 days) that arrive *late* jump to 26.9%. Past 4 days late, trust collapses completely.
3. **The fix can be automated — with a Phase 3 catch.** Buyers punish seller and carrier delays almost identically, justifying automatic escrow protection (`≥ 4 days late` → **100% shipping fee refund**). However, nearly 70% of shipping refunds are ≤ R$ 25 (~$5), directly setting up the Phase 3 Ethereum gas-fee test.

---

## Key Numbers

| Metric | Result |
| :--- | :--- |
| 📦 Orders analyzed | 96,470 delivered orders (95,824 reviewed) |
| ⏰ Late delivery rate | 6.77% (6,534 orders) |
| 😠 Share of all 1-star reviews from late orders | **36.7%** |
| 📉 1-star rate, on-time vs. late | 6.6% → **53.8%** (8× higher) |
| 🚨 Trust breaking point | **4+ days late** (Spearman ρ = −0.40 on late orders) |
| 🚚 Late orders delayed in carrier transit | **72%** |
| 💰 Revenue (*GMV*) tied to late orders | R$ 1.15M (42.8% from orders > R$ 300) |

---

## 1. How big is the problem, and where does it start?

> SQL: [`03_kpi_and_logistics_bottlenecks.sql`](sql/03_kpi_and_logistics_bottlenecks.sql) · Python: [`02_eda_and_visualization.ipynb`](notebooks/02_eda_and_visualization.ipynb) *(M3, M5)*

A late order typically arrives 7 days behind schedule (*median*), and 1 in 10 is more than 22 days late. Overall, late orders take about three times longer to arrive (34 vs. 11 days).

Delays follow three clear patterns:

- **Route:** Shipping across state lines nearly doubles the late rate (8.1% vs. 4.5%). The worst corridors all start in São Paulo and head Northeast: `SP → AL` (23.9%), `SP → MA` (18.9%), and `SP → PI` (16.4%).
- **Regional shocks:** Peak surges did *not* hit Brazil evenly. While São Paulo stayed resilient (3.6% baseline → 8.4% in Feb–Mar 2018), **Rio de Janeiro spiked to 34.3%** (over 1 in 3 orders late) and the Northeast reached 27.4% during the same period.
- **Responsibility:** In 72% of late orders, the seller shipped on time (about 3 days), but the package spent an average of 32 days in carrier transit. Worse, multivariate analysis shows buyers leave nearly identical 1-star rates on cross-state orders whether the delay was caused by the seller (58.3%) or the carrier (56.4%).

💡 **Why it matters:** *Penalizing sellers leaves most of the problem untouched — buyers judge the broken delivery outcome, not who was at fault.*

---

## 2. What does a late delivery do to customer trust?

> SQL: [`04_delay_vs_trust.sql`](sql/04_delay_vs_trust.sql) · Python: [`02_eda_and_visualization.ipynb`](notebooks/02_eda_and_visualization.ipynb) *(M1, M2)*

| Delivery Outcome | Avg Rating | 1-Star Rate |
| :--- | :---: | :---: |
| Early | 4.29 ★ | 6.6% |
| On time | 4.03 ★ | 8.5% |
| 1–3 days late | 3.29 ★ | 25.1% |
| **4–7 days late** | **2.10 ★** | **58.6%** |
| 7+ days late | 1.70 ★ | 69.8% |

Two statistical checks in Python sharpen this finding:

- **Nonlinear collapse:** For on-time orders, delivery timing barely affects ratings (Spearman ρ = −0.05). Once an order crosses the deadline, rank correlation jumps to **Spearman ρ = −0.40** (−0.43 for 1–30 day delays), with 1-star rates surging past the *+4-day breaking point*.
- **Speed vs. broken promise:** Comparing orders with the *exact same total transit time* isolates the root cause. Packages taking **22–30 days** that arrive *on time* earn only **9.9%** 1-star reviews (3.94 ★). Packages arriving twice as fast (**8–14 days**) that miss their promised date jump to **26.9%** 1-star (3.27 ★). For >30-day orders, missing the deadline adds +48.8 percentage points in 1-star reviews (16.9% → 65.7%).

💡 **Why it matters:** *Expectation violation — not slow transit alone — breaks customer trust.* Honest ETA buffers (Web2) and deadline-triggered refunds (Web3) target the exact mechanism behind 36.7% of all 1-star reviews.

*Note: these results come from observational data across controlled wait-time brackets rather than a randomized experiment.*

---

## 3. How much is at stake, and what would a fix cost?

> SQL: [`05_financial_impact_and_escrow.sql`](sql/05_financial_impact_and_escrow.sql) · Python: [`02_eda_and_visualization.ipynb`](notebooks/02_eda_and_visualization.ipynb) *(M4, M6)*

Late deliveries disproportionately affect higher-value orders: the late rate climbs from 5.7% on orders ≤ R$ 60 to **8.1% on premium orders (> R$ 300)**, which alone account for 42.8% of late GMV (R$ 492K) and show the harshest 1-star rates when delayed (62.2% at 4–7d; 73.2% at >7d). Overall, late orders average R$ 176 vs. R$ 159 for on-time orders, representing R$ 1.15M in GMV.

Because the customer still receives the item and the failure occurs in delivery, I modeled an automatic **100% shipping fee (`freight_total`) refund** across candidate trigger rules — tying compensation directly to the failed delivery service without over-penalizing sellers on high-value items (only 8.1% of GMV on premium orders):

| Refund Rule | Orders Covered | Shipping Refund Pool | Avg / Median Refund | Share of Late 1★ Captured |
| :--- | :---: | :---: | :---: | :---: |
| Any delay (≥ 1 day) | 6,534 | R$ 165K | R$ 25.25 / R$ 18.23 | 100.0% |
| **Breaking point (≥ 4 days)** | **4,664** | **R$ 121K** | **R$ 25.92 / R$ 18.44** | **86.5%** |
| Severe only (≥ 7 days) | 3,345 | R$ 88K | R$ 26.44 / R$ 18.68 | 65.2% |

💡 **Why it matters:** *The ≥ 4-day rule captures 86.5% of all late 1-star reviews for R$ 121K (26.7% cheaper than refunding every delay, and just 0.78% of total platform GMV).* At the same time, payout distribution analysis reveals a decisive constraint for Phase 3: **69.8% of shipping refunds are ≤ R$ 25 (~$5)** and **91.6% are ≤ R$ 50 (~$10)** — meaning Ethereum Mainnet gas fees could easily exceed the refund itself unless mitigated by Layer 2 or batching.

---

## Recommendations

**Fix the operations (Web2)**
- Renegotiate carrier SLAs and add regional fulfillment for the highest-risk corridors (`SP → Northeast` and `SP → RJ`, where peak-season late rates exceeded 27%–34%).
- Add buffer days to delivery estimates during peak seasons — since M2 proves customers tolerate longer waits far better than broken promises.

**Rebuild the trust mechanism (Web3 → Phase 2 & Phase 3)**
- Replace manual dispute tickets with a smart-contract escrow that automatically refunds 100% of the shipping fee once an order is 4+ days late, regardless of whether the seller or carrier caused the delay.
- Use the 6,534 late orders (with exact per-order `freight_total`) exported to [`findings/late_orders_for_escrow.csv`](findings/late_orders_for_escrow.csv) as the test dataset for Phase 2, and the R$ 18.44 median / R$ 25.92 average shipping refund as the cost benchmark for Phase 3 Ethereum gas-fee analysis.

---

## Limitations

- *Refund impact is untested:* stating that the `≥ 4d` rule "captures 86.5% of late 1-star reviews" measures *targeting*, not *prevention*. Proving how many 1-star reviews automatic refunds actually prevent requires a live A/B test.
- *In-sample threshold:* the `≥ 4d` breaking point was chosen directly from this dataset rather than validated on a separate holdout period.
- *Historical context:* the dataset reflects 2016–2018 Brazilian logistics and BRL prices, before nationwide instant-payment rails (Pix) became standard.

---

## Methodology & How to Reproduce

**Tools:** Google BigQuery (SQL) · Python (Pandas, NumPy) *(Matplotlib & Seaborn charts, Tableau/Power BI dashboard & ML risk routing planned in V2.0)*

**Data:** [Olist Brazilian E-Commerce (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Used 6 of the 9 tables, only those needed to answer the analytical questions above.

**How to reproduce:** Download the 6 raw CSVs from Kaggle into `data/raw/` (or BigQuery dataset `olist_raw`) and run SQL `01`–`05` or notebooks `01` → `02`. The Phase 2 handoff file [`findings/late_orders_for_escrow.csv`](findings/late_orders_for_escrow.csv) is already committed in this repo so downstream phases can run without re-downloading raw data.

**Cleaning & Parity Pipeline** (`olist_raw` → `olist_analytics.orders_clean` & `orders_transformed.csv`, verified 100% identical across BigQuery and Pandas):

| Issue Found | How I Handled It |
| :--- | :--- |
| 2,971 orders not delivered or missing dates | Kept only completed deliveries → 96,470 clean orders |
| 551 duplicate reviews | Kept the latest review per order (`QUALIFY ROW_NUMBER` / `drop_duplicates`) |
| Multiple items/payments per order | Pre-aggregated before joining to prevent revenue fan-out |
| 23 impossible carrier timestamps | Set transit time to `NULL` / `NaN` instead of dropping the order |
| Unreviewed orders (~0.7%) | Preserved `NULL` / nullable `Int64` on `is_one_star` for accurate rates |
| Estimated dates stored at midnight | Compared calendar dates so same-day delivery counts as on time |

```text
phase-1-olist-web2-analysis/
├── sql/
│   ├── 01_data_audit.sql                     → Profile raw data & flag anomalies
│   ├── 02_data_cleaning_and_mart.sql         → Build clean 1:1 mart (QUALIFY + single-scan ARRAY_AGG)
│   ├── 03_kpi_and_logistics_bottlenecks.sql  → Q1: Logistics KPIs, corridors & root cause
│   ├── 04_delay_vs_trust.sql                 → Q2: Delay buckets & day-by-day trust cliff
│   └── 05_financial_impact_and_escrow.sql    → Q3: GMV exposure, freight refund sizing & Phase 2 pool
├── notebooks/
│   ├── 01_transform_data.ipynb               → Vectorized Pandas ETL + BigQuery parity check
│   └── 02_eda_and_visualization.ipynb        → 6 multivariate analyses (M1–M6) & Phase 3 gas bridge
└── findings/
    └── late_orders_for_escrow.csv            → 6,534 late orders exported for Phase 2 & Phase 3
```

---

**[→ Phase 2: Turning the refund rule into a smart contract](../phase-2-blockchain-solution/)**
