# 📈 Phase 3 — Can Ethereum Handle Small E-Commerce Refunds?

### *Pricing Phase 2's smart contract against 731 days of real Ethereum blocks and 4,664 real Olist shipping refunds*

[← Back to Main Project](../README.md) · [← Phase 2: The Solution](../phase-2-blockchain-solution/)

---

## The Verdict in 30 Seconds

Phase 2 proved automated escrow works in code (`97,694` gas per order when batched). Phase 3 asks the practical money question: *does the transaction fee end up costing more than the shipping refund itself?*

Gas prices on Ethereum fluctuate every hour — much like ride-hailing surge pricing during rush hour. Comparing **731 days of Ethereum Mainnet blocks (2024–2025)** against **4,664 real Olist shipping refunds** (median **$3.69** / R$ 18.44) reveals three clear lessons:

1. **Ethereum Mainnet (L1) is too volatile for micro-refunds.** Think of L1 as the main highway: very secure, but expensive during rush hour. Median fees fell 98% after 2024's Dencun upgrade, yet during the busiest 10% of days (`P90`), batched gas still hits **$6.58 per order** — *more than the shipping fee on 79.9% of Olist's late orders*.
2. **The hidden 20.7× multiplier breaks L1 at the program level.** At checkout, nobody knows which packages will arrive late. To refund 4,664 late orders, escrow must wrap *all 96,470 orders* (**20.7×** more transactions). Even on calm 2025 days, L1 gas would eat ~68% of the refunds delivered; at the 2-year median, it hits **404%**.
3. **Layer 2 (L2) makes the math work, though it isn't free.** L2 networks like Base and Arbitrum act like express lanes built on Ethereum, running the exact same Solidity contract for roughly **$0.02 per order**. Wrapping all 96,470 orders costs about **$1,900** (0.062% of GMV, or ~7.9% of the refunds paid) — *economically viable, though still pricier than instant domestic bank transfers like Brazil's Pix*.

---

## Key Numbers

| Metric | Result |
| :--- | :--- |
| ⛓️ Real Ethereum blocks analyzed | 731 days (`2024-01-01` → `2025-12-31`, BigQuery) |
| 📉 Pre-Dencun → 2025 median L1 fee | 26.38 Gwei → **0.48 Gwei** (−98.2%), spikes still hit 29.4 Gwei |
| 🕒 Cheapest vs. priciest scheduling slot | Sun 01:00 UTC (`1.05 Gwei`) vs. Mon 15:00 UTC (`9.59 Gwei`, **−89%**) |
| 💸 L1 Batch-50 cost per refund (P50 / P90) | $1.01 → **$6.58** (79.9% of refunds cost less than gas at P90) |
| 🧮 L1 gas for *all* 96,470 orders vs. refunds paid | ~68% *(calm 2025)* · **404%** *(2-yr median)* · 2,626% *(P90)* |
| ⚡ Layer 2 gas for all 96,470 orders *(modeled)* | **$1,900** (0.062% of GMV · ~7.9% of refunds paid) |

---

## 1. How much did Ethereum L1 gas change? (P3-Q1)

> SQL: [`01_eth_daily_gas_and_congestion.sql`](sql/01_eth_daily_gas_and_congestion.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

| Ethereum Era | Days | Median Base Fee | P90 Day | Peak Day |
| :--- | :---: | :---: | :---: | :---: |
| Pre-Dencun (Jan–Mar 12, 2024) | 72 | 26.38 Gwei | 56.10 Gwei | 79.99 Gwei |
| Post-Dencun 2024 (Mar 13–Dec 2024) | 294 | 7.28 Gwei | 20.62 Gwei | 59.60 Gwei |
| **Full Year 2025** | **365** | **0.48 Gwei** | **2.89 Gwei** | **29.37 Gwei** |

*Reading the correlations carefully:* daily block fullness hovers around 50% in every era because EIP-1559 is designed to target 50% capacity. Meanwhile, daily transaction volume correlates *negatively* with gas price (Spearman ρ = −0.51) — a time-trend confounder reflecting 2024–2025 scaling (*Ethereum EIP-4844*), *not* evidence that higher demand lowers fees.

---

## 2. When is the cheapest time to run `settleBatch(50)`? (P3-Q2)

> SQL: [`02_eth_intraday_and_dayofweek_gas.sql`](sql/02_eth_intraday_and_dayofweek_gas.sql)

Network fees follow global business hours:
- *Busiest window:* weekday US/EU overlap (`12:00–17:00 UTC`), peaking **Monday 15:00 UTC (9.59 Gwei)**.
- *Cheapest window:* weekend early mornings (`00:00–05:00 UTC`), bottoming **Sunday 01:00 UTC (1.05 Gwei)** — an **89% base-fee discount** purely from scheduling.

*Trade-off:* waiting until the weekend saves cents in 2025 while delaying seller payouts by up to 6 days, which hurts small merchants' cash flow.

---

## 3. Stress-testing 4,664 real Olist refunds on L1 (P3-Q3 & P3-Q4)

> SQL: [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

Multiplying Phase 2's measured gas (`123,215` single vs. `97,694` Batch-50) by 2-year L1 percentiles (at `$3,000 ETH` + `1.0 Gwei` priority tip):

| L1 Gas Regime | Base Fee | Single Tx | Batch-50 | Refunds w/ Gas > 10% | Refunds w/ Gas > 100% |
| :--- | :---: | :---: | :---: | :---: | :---: |
| P10 (Very quiet) | 0.19 Gwei | $0.44 | $0.35 | 39.7% | 0.0% |
| P25 (Low) | 0.48 Gwei | $0.55 | $0.43 | 62.4% | 0.0% |
| **P50 (Median)** | **2.46 Gwei** | **$1.28** | **$1.01** | **91.9%** | **0.0%** |
| P75 (Busy) | 10.19 Gwei | $4.14 | $3.28 | 99.7% | 33.6% |
| **P90 (High)** | **21.46 Gwei** | **$8.30** | **$6.58** | **100.0%** | **79.9%** |
| P99 (Spike) | 58.57 Gwei | $22.02 | $17.46 | 100.0% | 97.6% |

*Break-even check:* keeping Batch-50 gas under 10% of the refund requires at least **$10.13 (~R$ 51)** in shipping fees at the 2-year median, and **$65.81 (~R$ 329)** at P90. Even in Olist's Premium tier (> R$ 300), only 31.2% of orders meet that bar at median gas — and 0.3% at P90.

*2025 robustness check (`P3-Q6`):* because 2024 had much higher fees, I also priced the calm 2025 regime separately (`97,694 gas × (base + tip) × 10⁻⁹ × $3,000`):

| 2025 Scenario | Base + Tip | Batch-50 Cost / Refund | Min Refund for ≤ 10% Gas | All 96,470 Orders (% of Refunds Paid) |
| :--- | :---: | :---: | :---: | :---: |
| 2025 median, low tip | 0.48 + 0.1 Gwei | **$0.17** | $1.69 (~R$ 8.5) | $16,336 (**67.6%**) |
| 2025 median, standard tip | 0.48 + 1.0 Gwei | $0.43 | $4.33 (~R$ 21.7) | $41,783 (172.8%) |
| 2025 P90, low tip | 2.89 + 0.1 Gwei | $0.88 | $8.76 (~R$ 43.8) | $84,542 (349.7%) |

On a quiet 2025 day, per-refund L1 fees look manageable. The real issue on L1 is *tail-risk volatility* and *program-level scale*.

---

## 4. Program-level math: L1 vs. Layer 2 (P3-Q5)

To automatically refund 4,664 late orders ($24,174 total), the contract has to escrow *all 96,470 orders* up front:

| Architecture | Cost / Order | All 96,470 Orders | % of GMV | Gas vs. Refunds Paid |
| :--- | :---: | :---: | :---: | :---: |
| Ethereum L1 — Single (2-yr P50) | $1.28 | $123,265 | 4.00% | 510% |
| Ethereum L1 — Batch-50 (2-yr P50) | $1.01 | $97,733 | 3.17% | 404% |
| Ethereum L1 — Batch-50 (2-yr P90) | $6.58 | $634,907 | 20.59% | 2,626% |
| Ethereum L1 — Batch-50 *(calm 2025)* | ~$0.17 | ~$16,400 | ~0.53% | ~68% |
| **Ethereum Layer 2 — Batch-50 *(modeled†)*** | **~$0.02** | **~$1,900** | **0.062%** | **~7.9%** |

<sub>† Layer 2 is an analytical post-Dencun benchmark (~0.05 Gwei execution + ~$0.005 data posting), not measured from live L2 blocks. Program totals assume the refund-path lifecycle for all orders (a slight upper bound, since on-time orders use ~9.6K less gas).</sub>

💡 **Why it matters:** *Layer 2 turns an impossible cost into an affordable one (0.062% of GMV). Still, affordable does not automatically mean better than Web2 — see the [Executive Summary](../conclusion/README.md) for the full pros, cons, and decision framework.*

---

## Assumptions & Caveats

- *Native ETH vs. stablecoins:* real commerce would escrow stablecoins (USDC/BRLA), where ERC-20 `approve`/`transferFrom` calls add a rough estimate of ~40–60% more gas units *(not measured on-chain in V1.0)*.
- *Currency & inflation:* 2016–2018 BRL values are converted at 5.0 BRL/USD without inflation adjustment (roughly 35–45% cumulative Brazil IPCA), slightly understating today's refund amounts without changing the program-level verdict.
- *Fixed ETH reference:* base tables use $3,000 ETH; Q4A adds $2K–$4K sensitivity.
- *Percentile basis:* Python uses percentiles of *daily medians*, while [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) uses *block-level* percentiles, producing small numerical differences with the same conclusion.

---

## Files & How to Reproduce

**Tools:** Google BigQuery (`bigquery-public-data.crypto_ethereum.blocks`) · Python (`Pandas`, `NumPy`) *(charts planned in V2.0)*

**How to reproduce:** Pre-exported BigQuery tables (`data/eth_daily_gas.csv`, `data/eth_hourly_gas.csv`) are committed directly in this folder, along with Phase 1 and Phase 2 CSVs — so you can run [`notebooks/01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb) immediately, or re-query [`sql/01`](sql/01_eth_daily_gas_and_congestion.sql)–[`sql/03`](sql/03_escrow_cost_percentiles.sql) on Google BigQuery.

```text
phase-3-ethereum-onchain-analysis/
├── data/
│   ├── eth_daily_gas.csv                     → 731 days of Ethereum L1 base fees & utilization (BigQuery)
│   └── eth_hourly_gas.csv                    → 7x24 UTC day-of-week & hour gas matrix (BigQuery)
├── sql/
│   ├── 01_eth_daily_gas_and_congestion.sql   → Daily L1 gas, 7d/30d moving averages, LAG & PERCENT_RANK
│   ├── 02_eth_intraday_and_dayofweek_gas.sql → 7x24 UTC scheduling matrix for settleBatch(50)
│   └── 03_escrow_cost_percentiles.sql        → Block-level P10–P99 gas priced against Phase 2 EVM gas
├── notebooks/
│   └── 01_gas_feasibility_analysis.ipynb     → P3-Q1 to P3-Q6 stress tests, 2025 check & L1 vs. L2 verdict
└── README.md
```

---

**[→ Read the Final Executive Summary](../conclusion/)**
