# 📈 Phase 3 — Does Blockchain Escrow Actually Make Financial Sense?

### *Putting Phase 2's smart contract to the real-world test against 731 days of Ethereum gas prices and 4,664 real Olist shipping refunds*

[← Back to Main Project](../README.md) · [← Phase 2: The Solution](../phase-2-blockchain-solution/)

---

## The Story in 30 Seconds

In Phase 1, we found **4,664 orders** delivered 4+ days late that deserve a shipping-fee refund (median **$3.69** / R$ 18.44). In Phase 2, we built a working smart contract (`DeliveryEscrow.sol`) and measured how much "fuel" (**gas**) it burns on Ethereum: **97.7K–123.2K gas per order**.

Phase 3 asks the most practical question of all: **if we ran this in the real world, would transaction fees eat the refund itself?**

I pulled **2 full years of real Ethereum blocks (2024–2025, 731 days)** from Google BigQuery and priced our exact Phase 2 contract across all 4,664 Olist refunds:

1. **Ethereum's main highway (Layer 1) is too unpredictable for small refunds.** Think of Layer 1 like a busy toll road with surge pricing: fees fell 98% after Ethereum's 2024 upgrade (to **$0.17–$0.43/order** on a quiet 2025 day), yet during busy hours (P90) gas still spikes to **$6.58/order** — meaning **4 out of 5 Olist refunds (79.9%) cost more in fees than the refund itself**.
2. **The hidden 20.7× trap makes Layer 1 unworkable at marketplace scale.** At checkout, nobody knows which packages will arrive late. To automatically refund **4,664** late orders, the marketplace has to put **all 96,470 orders** into escrow up front (**20.7×** more transactions). Even in calm 2025 conditions, L1 gas would cost **≈68%** of the refunds paid out — and **404%** at the 2-year median.
3. **Ethereum's express lane (Layer 2) solves the cost — but doesn't beat Web2 everywhere.** Running the *exact same* contract on a Layer 2 network (like Base or Arbitrum, modeled at **~$0.02/order**) drops total gas for all 96,470 orders to **$1,900** (**0.062% of GMV**, or **≈7.9% of refunds paid**). That is financially workable — though still more expensive than an automated domestic bank refund like Brazil's free **Pix**.

> **Bottom line:** Blockchain escrow is *affordable* only on Layer 2, and *truly worth using* mainly when buyers and sellers do not trust a single middleman (such as cross-border trade) — not inside a domestic marketplace that already holds customer funds.

---

## Key Numbers

| Metric | Verified Result (2024–2025 Real Blocks) |
| :--- | :--- |
| ⛓️ Real Ethereum data analyzed | 731 days (`2024-01-01` → `2025-12-31`, BigQuery `crypto_ethereum.blocks`) |
| 📉 Typical L1 gas fee (early 2024 → 2025) | 26.38 Gwei → **0.48 Gwei** (−98.2%), though spikes still hit **29.4 Gwei** |
| 🕒 Cheapest vs. priciest time to batch refunds | Sun 01:00 UTC (`1.05 Gwei`) vs. Mon 15:00 UTC (`9.59 Gwei`, **−89.0%**) |
| 💸 L1 Batch-50 fee per refund (2-yr median / busy P90) | **$1.01** → **$6.58** (**79.9%** of refunds cost less than the fee at P90) |
| 🧮 L1 gas to protect *all 96,470 orders* vs. refunds paid | ≈**68%** (calm 2025) · **404%** (2-yr median) · **2,626%** (P90) |
| ⚡ Layer 2 gas to protect *all 96,470 orders* (modeled) | **$1,900** = **0.062%** of GMV = **≈7.9%** of refunds paid |

---

## 1. How much do Ethereum fees swing over time? (P3-Q1)

> SQL: [`01_eth_daily_gas_and_congestion.sql`](sql/01_eth_daily_gas_and_congestion.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

Ethereum fees behave like ride-share surge pricing — calm most of the time, but capable of jumping 50× during rush hours:

| Ethereum Period | Days | Typical Day (Median) | Busy Day (P90) | Worst Day |
| :--- | :---: | :---: | :---: | :---: |
| 1. Before Dencun upgrade (Jan–Mar 12, 2024) | 72 | 26.38 Gwei | 56.10 Gwei | 79.99 Gwei |
| 2. After Dencun upgrade (Mar 13–Dec 2024) | 294 | 7.28 Gwei | 20.62 Gwei | 59.60 Gwei |
| **3. Full Year 2025** | **365** | **0.48 Gwei** | **2.89 Gwei** | **29.37 Gwei** |

*Two quick data-reading notes:*
- Average block fullness stays near ~50% in every period because Ethereum's fee formula (EIP-1559) automatically targets 50% full blocks.
- Daily transaction volume correlates negatively with gas price (`Spearman ρ = −0.51`). That does **not** mean heavier traffic lowers fees — it is a time-trend effect caused by Ethereum scaling up across 2024–2025 (moving Layer 2 data to cheaper *blobs* under [EIP-4844](https://ethereum.org/roadmap/danksharding/)).

---

## 2. Does timing help? Picking the cheapest hour for `settleBatch(50)` (P3-Q2)

> SQL: [`02_eth_intraday_and_dayofweek_gas.sql`](sql/02_eth_intraday_and_dayofweek_gas.sql)

- **Most expensive:** Weekday US/Europe business overlap (`12:00–17:00 UTC`), peaking **Monday 15:00 UTC (9.59 Gwei)**.
- **Cheapest:** Weekend early morning (`00:00–05:00 UTC`), lowest **Sunday 01:00 UTC (1.05 Gwei)** — an **−89.0% base-fee discount** just by scheduling batch payouts off-peak.

*Practical trade-off:* In calm 2025 markets, waiting for Sunday saves only pennies per order while delaying seller payouts by up to 6 days — a real cash-flow downside for small merchants.

---

## 3. Stress-testing 4,664 real Olist refunds on Layer 1 (P3-Q3 & P3-Q4)

> SQL: [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

Here is what happens when we multiply Phase 2's measured gas (**`123,215` single** vs. **`97,694` batched**) by real 2024–2025 Ethereum L1 gas levels (at `$3,000 ETH` + `1.0 Gwei` priority tip) across all 4,664 Olist shipping refunds (`$24,174` total, `$3.69` median):

| L1 Network State | Base Fee | Single Order | Batch-50 | Refunds w/ Fee > 10% | Refunds w/ Fee > 100% | Batch-50 Fee vs. Refund Pool |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Very Quiet (P10) | 0.19 Gwei | $0.44 | $0.35 | 39.7% | 0.0% | 6.7% |
| Low (P25) | 0.48 Gwei | $0.55 | $0.43 | 62.4% | 0.0% | 8.4% |
| **Typical 2-Yr Day (P50)** | **2.46 Gwei** | **$1.28** | **$1.01** | **91.9%** | **0.0%** | **19.5%** |
| Busy (P75) | 10.19 Gwei | $4.14 | $3.28 | 99.7% | 33.6% | 63.3% |
| **High Rush Hour (P90)** | **21.46 Gwei** | **$8.30** | **$6.58** | **100.0%** | **79.9%** | **127.0%** |
| Extreme Spike (P99) | 58.57 Gwei | $22.02 | $17.46 | 100.0% | 97.6% | 336.8% |

**Break-even check (P3-Q4):** To keep L1 fees under 10% of the refund, a shipping fee must be at least **$10.13 (~R$ 51)** on a typical day — and **$65.81 (~R$ 329)** during busy hours. Even on Olist's most expensive orders (**> R$ 300**), only **31.2%** pass at typical gas, and just **0.3%** during rush hour.

**Fairness check — what about calm 2025 only?** Because 2024 had much higher fees than 2025, I also priced 2025 on its own:

| 2025 L1 Scenario | Base + Tip | Batch-50 Fee / Refund | Min Refund to Keep Fee ≤ 10% |
| :--- | :---: | :---: | :---: |
| Calm 2025 day, low tip | 0.48 + 0.1 Gwei | **$0.17** | $1.70 (~R$ 8.5) |
| Calm 2025 day, standard tip | 0.48 + 1.0 Gwei | $0.43 | $4.34 (~R$ 21.7) |
| Busy 2025 day (P90), low tip | 2.89 + 0.1 Gwei | $0.88 | $8.76 (~R$ 43.8) |

On a quiet 2025 day, individual refund fees look reasonable — proving the real danger on L1 is **unpredictable surge spikes** and the **whole-marketplace multiplier** below.

---

## 4. The real test: Protecting the whole marketplace — L1 vs. Layer 2 (P3-Q5)

Looking only at the 4,664 late orders hides the biggest real-world cost: **at checkout, you don't know which orders will arrive late**, so escrow must wrap **all 96,470 orders** (`20.7×` more transactions) to automatically refund the 4,664 late ones (`$24,174` pool):

| Setup | Fee / Order | Cost for All 96,470 Orders | % of Total Sales (GMV) | **Fees as % of Refunds Paid** |
| :--- | :---: | :---: | :---: | :---: |
| Ethereum L1 — Single (2-yr median) | $1.28 | $123,265 | 4.00% | **510%** |
| Ethereum L1 — Batch-50 (2-yr median) | $1.01 | $97,733 | 3.17% | **404%** |
| Ethereum L1 — Batch-50 (P90 rush hour) | $6.58 | $634,907 | 20.59% | **2,626%** |
| Ethereum L1 — Batch-50 (calm 2025, low tip) | ≈$0.17 | ≈$16,400 | ≈0.53% | **≈68%** |
| **Ethereum Layer 2 — Batch-50 (modeled†)** | **≈$0.02** | **≈$1,900** | **0.062%** | **≈7.9%** |

<sub>† Layer 2 cost is a post-Dencun analytical benchmark (≈0.05 Gwei execution + ≈$0.005 data posting), not measured on live L2 blocks. Total cost assumes the refund-path gas for all orders (a slight upper bound since on-time settlements use ~9.6K less gas).</sub>

💡 **Why it matters:** *On Ethereum's main chain (L1), gas fees drown out the refunds they are meant to protect. On Layer 2, total overhead drops to ≈7.9% of refunds (0.062% of sales) — affordable enough to work, yet still pricier than an automated Web2 bank refund inside a trusted domestic marketplace.*

---

## 5. Key Assumptions & Limitations

- **ETH vs. Stablecoins:** Phase 2 tested native ETH. Real commerce needs stablecoins (like USDC or BRLA) so prices don't swing, which adds ~40–60% more gas units (still only cents on Layer 2).
- **Inflation & FX:** Converting 2016–2018 BRL at 5.0 BRL/USD without Brazilian inflation (~35–45% IPCA) slightly understates today's refund amounts, though it doesn't change the L1 volatility or 20.7× program-level verdict.
- **ETH Price:** Main tables assume `$3,000 ETH` (ETH ranged roughly `$1,500–$4,800` in 2024–2025; Notebook Q4A models `$2K–$4K`).
- **Percentiles:** Python uses *daily median* percentiles while [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) uses *block-level* percentiles — minor numerical differences, identical conclusion.
- **Beyond gas fees:** Cheap execution does not fix carrier scan errors (the Oracle Problem) or centralized L2 sequencers. See the full balanced debate in the **[Executive Summary](../conclusion/README.md)**.

---

## Methodology & Files

**Tools:** Google BigQuery (`bigquery-public-data.crypto_ethereum.blocks`) · Python (`Pandas`, `NumPy`) *(charts across all 3 phases planned in V2.0)*

```text
phase-3-ethereum-onchain-analysis/
├── sql/
│   ├── 01_eth_daily_gas_and_congestion.sql   → Daily L1 gas, 7d/30d moving averages, LAG & PERCENT_RANK
│   ├── 02_eth_intraday_and_dayofweek_gas.sql → 7x24 UTC scheduling matrix for settleBatch(50)
│   └── 03_escrow_cost_percentiles.sql        → Block-level P10–P99 gas priced against Phase 2 EVM gas
├── notebooks/
│   └── 01_gas_feasibility_analysis.ipynb     → P3-Q1 to P3-Q5 stress tests, break-even & L1 vs. L2 verdict
└── README.md
```

---

**[→ Read the Final Executive Summary & Web2 vs. Web3 Debate](../conclusion/)**
