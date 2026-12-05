# 📈 Phase 3 — Can Ethereum Handle E-Commerce Micro-Refunds?

### *Stress-testing Phase 2's smart-contract escrow against 731 days of real Ethereum Mainnet blocks and 4,664 real Olist shipping refunds*

[← Back to Main Project](../README.md) · [← Phase 2: The Solution](../phase-2-blockchain-solution/)

---

## The Verdict in 30 Seconds

Phase 2 proved that automated escrow works technically (`100%` payout accuracy, `97,694` gas/order with 50-order batching). Phase 3 tests the harder question: **does it make economic sense on Ethereum?**

Analyzing **731 days of Ethereum blocks (2024–2025)** via BigQuery against **4,664 Olist shipping refunds** (median **$3.69** / R$ 18.44):

1. **L1 fees fell 98% after Dencun, but remain volatile.** Per refund, batched L1 gas costs about **$0.17–$0.43** on a calm 2025 day, **$1.01** at the 2-year median, and **$6.58** at P90, when **79.9%** of refunds cost more in gas than the refund itself.
2. **The bigger problem is program-level, not per-refund.** You can't know in advance which orders will be late, so escrow has to wrap **all 96,470 orders** to pay out **4,664** refunds (**20.7×** more transactions). Even in calm 2025 conditions, L1 gas would cost **≈68%** of the refunds it delivers. At the 2-year median, it's **404%**.
3. **Layer 2 makes it feasible, but not free.** The same bytecode on an EVM-equivalent Layer 2 (*modeled* at ~$0.02/order) costs **$1,900** for every order. That's **0.062% of GMV**, but still **≈7.9% of the refunds paid out**. An automated Web2 rule over instant bank rails (Pix) delivers the same refunds at near-zero marginal cost.

> **Verdict:** Blockchain escrow is *economically feasible* only on Layer 2, and *strategically justified* mainly where buyer, seller, and carrier lack a trusted intermediary, not in a domestic marketplace that already holds the funds.

---

## Key Numbers

| Metric | Result |
| :--- | :--- |
| ⛓️ On-chain window analyzed | 731 days (`2024-01-01` → `2025-12-31`, BigQuery `crypto_ethereum.blocks`) |
| 📉 Pre-Dencun → 2025 median L1 base fee | 26.38 Gwei → **0.48 Gwei** (−98.2%), with spikes still reaching **29.4 Gwei** |
| 🕒 Best vs. worst UTC scheduling slot | Sun 01:00 UTC (`1.05 Gwei`) vs. Mon 15:00 UTC (`9.59 Gwei`, **−89.0%**) |
| 💸 L1 Batch-50 cost per refund (P50 / P90, 2-year) | **$1.01** → **$6.58** (79.9% of refunds underwater at P90) |
| 🧮 L1 cost to escrow *all* orders vs. refunds paid | ≈**68%** (calm 2025) · **404%** (2-year median) · **2,626%** (P90) |
| ⚡ Layer 2 cost to escrow all 96,470 orders (modeled) | **$1,900** = **0.062%** of GMV = **≈7.9%** of refunds paid |

---

## 1. How volatile is Ethereum L1 gas after Dencun? (P3-Q1)

> SQL: [`01_eth_daily_gas_and_congestion.sql`](sql/01_eth_daily_gas_and_congestion.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

| Ethereum Era | Days | Median Base Fee | P90 Day | Peak Day |
| :--- | :---: | :---: | :---: | :---: |
| 1. Pre-Dencun (Jan–Mar 12, 2024) | 72 | 26.38 Gwei | 56.10 Gwei | 79.99 Gwei |
| 2. Post-Dencun 2024 (Mar 13–Dec 2024) | 294 | 7.28 Gwei | 20.62 Gwei | 59.60 Gwei |
| **3. Full Year 2025** | **365** | **0.48 Gwei** | **2.89 Gwei** | **29.37 Gwei** |

**Reading the correlations carefully:**
- Daily block utilization sits at ≈50% in every era. EIP-1559 is *designed* to target 50% fullness, so daily averages carry almost no signal about congestion.
- Daily transaction count correlates *negatively* with gas price (Spearman ρ = −0.51). The likely reason is a time-trend confounder: activity grew while fees collapsed across eras (Layer 2 blob migration, capacity changes). It does **not** mean more transactions make gas cheaper. I didn't test within-era correlations, so treat this as descriptive only.

---

## 2. When should `settleBatch(50)` run? (P3-Q2)

> SQL: [`02_eth_intraday_and_dayofweek_gas.sql`](sql/02_eth_intraday_and_dayofweek_gas.sql)

- **Peak congestion:** weekday US/EU overlap (`12:00–17:00 UTC`), highest on **Monday 15:00 UTC (9.59 Gwei)**.
- **Cheapest window:** weekend early morning (`00:00–05:00 UTC`), lowest on **Sunday 01:00 UTC (1.05 Gwei)**. That's **−89.0%** on base fee from scheduling alone.

*Trade-off:* the 2-year medians are inflated by 2024's high-fee regime, so in 2025 the absolute savings are only cents. Holding settlement for a weekend batch also delays seller payouts by up to 6 days, a real cash-flow cost for small sellers.

---

## 3. Stress-testing 4,664 Olist refunds on L1 (P3-Q3 & P3-Q4)

> SQL: [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

Phase 2's measured gas (**`123,215` single** vs. **`97,694` Batch-50**) × percentiles of daily median base fee (2024–2025), at `$3,000 ETH` + `1.0 Gwei` priority tip:

| L1 Gas Regime | Base Fee | Single Tx | Batch-50 | Refunds w/ Gas > 10% | Refunds w/ Gas > 100% | Batch-50 Overhead (Refund Pool) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| P10 (Very Quiet) | 0.19 Gwei | $0.44 | $0.35 | 39.7% | 0.0% | 6.7% |
| P25 (Low) | 0.48 Gwei | $0.55 | $0.43 | 62.4% | 0.0% | 8.4% |
| **P50 (Median)** | **2.46 Gwei** | **$1.28** | **$1.01** | **91.9%** | **0.0%** | **19.5%** |
| P75 (Busy) | 10.19 Gwei | $4.14 | $3.28 | 99.7% | 33.6% | 63.3% |
| **P90 (High)** | **21.46 Gwei** | **$8.30** | **$6.58** | **100.0%** | **79.9%** | **127.0%** |
| P99 (Spike) | 58.57 Gwei | $22.02 | $17.46 | 100.0% | 97.6% | 336.8% |

**Break-even (P3-Q4):** keeping Batch-50 gas ≤ 10% of a refund takes at least **$10.13 (~R$ 51)** at the 2-year median, and **$65.81 (~R$ 329)** at P90. Even in Olist's Premium tier (> R$ 300), only **31.2%** of orders clear that bar at median gas, and **0.3%** at P90.

**Robustness check: what if only the calm 2025 regime matters?** Pooling 2024 and 2025 could overstate today's costs, so I re-priced the 2025 regime directly (`cost = 97,694 gas × (base + tip) × 10⁻⁹ × $3,000`):

| 2025 Scenario | Base + Tip | Batch-50 Cost / Refund | Min Refund for ≤ 10% Gas |
| :--- | :---: | :---: | :---: |
| 2025 median, low tip | 0.48 + 0.1 Gwei | **$0.17** | $1.70 (~R$ 8.5) |
| 2025 median, standard tip | 0.48 + 1.0 Gwei | $0.43 | $4.34 (~R$ 21.7) |
| 2025 P90, low tip | 2.89 + 0.1 Gwei | $0.88 | $8.76 (~R$ 43.8) |

On a calm 2025 day, per-refund L1 costs become acceptable for most orders. The tip assumption matters as much as the base fee at these levels. The L1 problem, then, is **volatility and tail risk**, not the median day.

---

## 4. Program-level economics: L1 vs. Layer 2 (P3-Q5)

Per-refund metrics leave out one thing: **escrow has to wrap every order, because lateness is only known afterward.** To pay 4,664 refunds (**$24,174**), the platform runs the lifecycle on all **96,470 orders**.

| Deployment Architecture | Cost / Order | All 96,470 Orders | % of GMV | **Gas as % of Refunds Paid** | Refunds w/ Gas ≤ 10% |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Ethereum L1 — Single Tx (2-yr P50) | $1.28 | $123,265 | 4.00% | **510%** | 4.4% |
| Ethereum L1 — Batch-50 (2-yr P50) | $1.01 | $97,733 | 3.17% | **404%** | 8.1% |
| Ethereum L1 — Batch-50 (2-yr P90) | $6.58 | $634,907 | 20.59% | **2,626%** | 0.0% |
| Ethereum L1 — Batch-50 (2025 median, low tip) | ≈$0.17 | ≈$16,400 | ≈0.53% | **≈68%** | — |
| **Ethereum Layer 2 — Batch-50 (modeled†)** | **≈$0.02** | **≈$1,900** | **0.062%** | **≈7.9%** | 100.0% |

<sub>† Layer 2 cost is a post-Dencun analytical benchmark (≈0.05 Gwei execution + ≈$0.005 data posting), not measured on-chain. Per-order cost assumes the refund-path lifecycle for every order, a slight upper bound since on-time settlements use ~9.6K less gas. "% of Refunds Paid" = total gas ÷ $24,174 refund pool.</sub>

💡 **Why it matters:** *On L1, escrow overhead dwarfs the refunds it exists to pay. On Layer 2, overhead falls to ≈7.9% of refunds (0.062% of GMV). That's feasible, but still more expensive than an automated Web2 refund for a domestic marketplace that already holds buyer funds.*

---

## 5. Limitations & Assumptions

- **Native ETH baseline:** Phase 2 measured native ETH transfers. Production escrow would use stablecoins (USDC/BRLA), and ERC-20 `approve`/`transferFrom` add ~40–60% more gas units.
- **Currency & inflation:** Olist refunds (2016–2018 BRL) are converted at 5.0 BRL/USD with no inflation adjustment. That understates today's refund values by roughly 35–45% (IPCA), which makes L1 look somewhat worse. It doesn't change the tail-risk or program-level conclusions.
- **Fixed ETH price:** the main tables use $3,000. ETH traded roughly $1,500–$4,800 over 2024–2025, so Q4A gives $2K–$4K sensitivity.
- **Percentile definitions:** Python percentiles come from the distribution of *daily medians*. [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) uses *block-level* percentiles, so its numbers differ slightly. Both point to the same conclusion.
- **Oracle & L2 trust:** cheap execution doesn't verify physical delivery (see the 23 carrier-timestamp anomalies in Phase 1), and current Layer 2s rely on centralized sequencers. See the [Executive Summary](../conclusion/README.md) for the full counter-argument analysis.

---

## Methodology & Files

**Tools:** Google BigQuery (`bigquery-public-data.crypto_ethereum.blocks`) · Python (`Pandas`, `NumPy`) *(unified Matplotlib/Seaborn charts planned in V2.0)*

```text
phase-3-ethereum-onchain-analysis/
├── sql/
│   ├── 01_eth_daily_gas_and_congestion.sql   → Daily L1 gas, 7d/30d moving averages, LAG & PERCENT_RANK
│   ├── 02_eth_intraday_and_dayofweek_gas.sql → 7x24 UTC scheduling matrix for settleBatch(50)
│   └── 03_escrow_cost_percentiles.sql        → Block-level P10–P99 gas priced against Phase 2 EVM gas
├── notebooks/
│   └── 01_gas_feasibility_analysis.ipynb     → P3-Q1 to P3-Q5 stress tests, break-even & L1 vs. L2 comparison
└── README.md
```

---

**[→ Read the Final Executive Summary](../conclusion/)**
