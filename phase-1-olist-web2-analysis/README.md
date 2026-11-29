# 📦 Phase 1 — When a Late Package Breaks Trust

### *How 7% of orders account for more than a third of all 1-star reviews on Brazil's largest marketplace*

[← Back to Main Project](../README.md)

---

## The Story in 30 Seconds

An online marketplace sells a promise: *your order will arrive by this date*. I analyzed **96,470 delivered orders** from Olist (Brazil, 2016–2018) to find out what happens when that promise breaks.

1. **The problem is small in volume but huge in damage.** Only **6.8%** of orders arrive late, yet they account for **36.7% of all 1-star reviews**.
2. **Trust doesn't fade. It collapses.** Once a package is **4+ days late**, more than half of customers leave a 1-star review.
3. **The fix can be automated.** Most delays come from carriers rather than sellers, so buyers need protection that works no matter who caused the delay. That leads to **Phase 2: a smart contract that refunds late orders automatically**.

---

## Key Numbers

| | |
| :--- | :--- |
| 📦 Orders analyzed | **96,470** delivered orders |
| ⏰ Late delivery rate | **6.77%** (6,534 orders) |
| ⭐ Avg rating: on-time vs. late | **4.29 ★ → 2.27 ★** |
| 📉 1-star rate: on-time vs. late | **6.6% → 53.8%** (8× higher) |
| 🚚 Delays caused by carriers | **72%** |
| 💰 Revenue (GMV) tied to late orders | **R$ 1.15M** |

---

## 1. How big is the problem, and where does it start?

> **SQL:** [`03_kpi_and_logistics_bottlenecks.sql`](sql/03_kpi_and_logistics_bottlenecks.sql)

A late order typically arrives **7 days** behind schedule (median), and **1 in 10** late orders is more than **22 days** late. Overall, late orders take **3× longer** to arrive (34 vs. 11 days).

Delays follow three clear patterns:

- **Route:** Shipping across state lines nearly **doubles** the late rate (**8.1%** vs. **4.5%**). The worst corridors all start in São Paulo and head Northeast: `SP → AL` **(23.9%)**, `SP → MA` **(18.9%)**, `SP → PI` **(16.4%)**.
- **Timing:** Late rates jumped to **12.4%** in the Black Friday month (Nov 2017) and peaked at **19.0%** in March 2018.
- **Who is responsible:** In **72%** of late orders, the seller shipped on time (about 3 days), but the package then spent an average of **32 days** in carrier transit.

**💡 Why it matters:** Penalizing sellers would leave most of the problem untouched, because the main failure point sits between the seller and the buyer.

---

## 2. What does a late delivery do to customer trust?

> **SQL:** [`04_delay_vs_trust.sql`](sql/04_delay_vs_trust.sql)

| Delivery Outcome | Avg Rating | 1-Star Rate |
| :--- | :---: | :---: |
| Early | 4.29 ★ | 6.6% |
| On time | 4.03 ★ | 8.5% |
| 1–3 days late | 3.29 ★ | 25.1% |
| **4–7 days late** | **2.10 ★** | **58.6%** |
| 7+ days late | 1.70 ★ | 69.8% |

The data points to a clear **breaking point at 4 days late**. Customers tolerate a short delay, but past that line the 1-star rate more than doubles, from **25%** to **59%**.

**💡 Why it matters:** On a marketplace where ratings shape buying decisions, **6.8% of orders account for 36.7% of all 1-star reviews**. Late deliveries are a major driver of reputation damage.

*Note: this is an observed association, not yet a proven cause. Statistical testing in Python is the next step.*

---

## 3. How much is at stake, and what would a fix cost?

> **SQL:** [`05_financial_impact_and_escrow.sql`](sql/05_financial_impact_and_escrow.sql)

Late orders also tend to be **higher-value** orders: their average order value is **R$ 176**, compared with **R$ 159** for on-time orders. Together they represent **R$ 1.15M** in GMV.

I modeled an automatic **20% refund** under three trigger rules:

| Refund Rule | Orders Covered | Refund Pool | Avg Refund |
| :--- | :---: | :---: | :---: |
| Any delay (≥ 1 day) | 6,534 | R$ 230K | R$ 35.23 |
| **Past the breaking point (≥ 4 days)** ⭐ | **4,664** | **R$ 171K** | **R$ 36.70** |
| Severe only (≥ 7 days) | 3,345 | R$ 122K | R$ 36.33 |

**💡 Why it matters:** The **≥ 4-day rule** targets exactly the orders where trust collapses (65% of them already get 1-star reviews). It costs **26% less** than refunding every delay.

---

## Recommendations

**Fix the operations (Web2):**
- Renegotiate carrier SLAs and add regional fulfillment for the highest-risk routes (`SP → Northeast`, plus the high-volume `SP → RJ`).
- Add buffer days to delivery estimates during peak seasons, so the promise is realistic from the start.

**Rebuild the trust mechanism (Web3 → Phase 2):**
- On most marketplaces, a buyer with a late package has to file a complaint and wait for a manual review.
- **The alternative:** hold payment in a smart-contract escrow that **automatically refunds 20%** once an order is **4+ days late**, with no ticket and no waiting.
- The **6,534 late orders** identified here become the real-world test set for Phase 2. The **~R$ 37** average refund becomes the benchmark for Phase 3: *can Ethereum process this payout for less than the refund itself?*

---

## Methodology

**Tools:** Google BigQuery (SQL) · Python (Pandas, NumPy, Matplotlib, Seaborn) *(EDA & charts in progress)*

**Data:** [Olist Brazilian E-Commerce (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). I used 6 of the 9 tables, only those needed to answer the three questions above.

**Cleaning pipeline** (`olist_raw` → `olist_analytics.orders_clean`):

| Issue Found | How I Handled It |
| :--- | :--- |
| 2,971 orders not delivered or missing dates | Kept only completed deliveries → **96,470 clean orders** |
| 551 duplicate reviews | Kept the latest review per order (`ROW_NUMBER`) |
| Multiple items/payments per order | Aggregated before joining, to avoid double-counting revenue |
| 23 impossible carrier timestamps | Set transit time to `NULL` instead of dropping the order |
| Estimated dates stored at midnight | Compared calendar dates so same-day delivery counts as on time |

```text
sql/
├── 01_data_audit.sql                     → Profile raw data & find issues
├── 02_data_cleaning_and_mart.sql         → Build one clean order-level table
├── 03_kpi_and_logistics_bottlenecks.sql  → Q1: Where do delays happen?
├── 04_delay_vs_trust.sql                 → Q2: How do delays affect ratings?
└── 05_financial_impact_and_escrow.sql    → Q3: What's at stake & what would a fix cost?
```

---

**[→ Phase 2: Turning the refund rule into a smart contract](../phase-2-blockchain-solution/)**
