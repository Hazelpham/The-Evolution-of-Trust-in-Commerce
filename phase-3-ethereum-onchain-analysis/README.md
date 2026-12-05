# 📈 Phase 3 — Can Ethereum Handle E-Commerce Micro-Refunds?

### *Stress-testing Phase 2's smart-contract escrow against 731 days of real Ethereum Mainnet blocks and 4,664 real Olist shipping refunds*

[← Back to Main Project](../README.md) · [← Phase 2: The Solution](../phase-2-blockchain-solution/)

---

## The Verdict in 30 Seconds

Phase 2 proved that automated escrow works technically (`100%` accuracy, `97,694` gas/order with 50-order batching). Phase 3 tests the harder question: **does it make economic sense on Ethereum Mainnet?**

Analyzing **731 days of real Ethereum blocks (2024–2025)** via BigQuery against **4,664 real Olist shipping refunds** (median **$3.69** / R$ 18.44) yields a sharp verdict:

1. **Ethereum L1 gas collapsed after Dencun (−98.2%), yet still fails on micro-refunds.** Even at 2-year median L1 gas (`2.46 Gwei` → `$1.01/order` batched), **91.9%** of Olist refunds suffer >10% gas overhead — and during P90 congestion (`$6.58/order`), **79.9% of refunds cost more in gas than the refund itself**.
2. **Off-peak scheduling helps, but cannot fix L1 economics.** Running `settleBatch(50)` on **Sunday 01:00 UTC** (`1.05 Gwei`) instead of Monday 15:00 UTC (`9.59 Gwei`) cuts base fees by **−89.0%**, yet L1 remains vulnerable to sudden congestion spikes (`29–80 Gwei`).
3. **Layer 2 Rollups unlock mass-market viability with zero contract rewrites.** Deploying the exact same `DeliveryEscrow.sol` bytecode on an EVM-equivalent Layer 2 (**Base / Arbitrum**) cuts unit cost to **~$0.02/order** — bringing total gas for all 96,470 platform orders down to **$1,900 (0.062% of GMV)** with **100% order viability**.

---

## Key Numbers

| Metric | Verified Result (2024–2025 Real Blocks) |
| :--- | :--- |
| ⛓️ On-chain window analyzed | 731 days (`2024-01-01` → `2025-12-31`, BigQuery `crypto_ethereum.blocks`) |
| 📉 Pre-Dencun → 2025 median L1 base fee | 26.38 Gwei → **0.48 Gwei** (−98.2% structural drop) |
| 🕒 Best vs. worst UTC scheduling slot | Sun 01:00 UTC (`1.05 Gwei`) vs. Mon 15:00 UTC (`9.59 Gwei`, **−89.0%**) |
| 💸 L1 Batch-50 cost per order (P50 / P90) | **$1.01** (19.6% of pool) → **$6.58** (**127.0%** of pool) |
| 🚨 Refunds costing >100% in gas at P90 L1 | **79.9%** of Olist orders (4 out of 5 underwater) |
| ⚡ Layer 2 Batch-50 cost (all 4,664 refunds) | **$91.88** (**0.38%** of refund pool · **100.0%** viable) |
| 🏆 Layer 2 cost to protect all 96,470 orders | **$1,900** (**0.062%** of total platform GMV) |

---

## 1. How volatile is Ethereum L1 gas after Dencun? (P3-Q1)

> SQL: [`01_eth_daily_gas_and_congestion.sql`](sql/01_eth_daily_gas_and_congestion.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

| Ethereum Era | Days | Median Base Fee | P90 Day | Peak Day |
| :--- | :---: | :---: | :---: | :---: |
| 1. Pre-Dencun (Jan–Mar 12, 2024) | 72 | 26.38 Gwei | 56.10 Gwei | 79.99 Gwei |
| 2. Post-Dencun 2024 (Mar 13–Dec 2024) | 294 | 7.28 Gwei | 20.62 Gwei | 59.60 Gwei |
| **3. Full Year 2025** | **365** | **0.48 Gwei** | **2.89 Gwei** | **29.37 Gwei** |

A counterintuitive statistical pattern stands out: daily transaction count correlates *negatively* with median gas price (**Spearman ρ = −0.51**). Rather than signaling falling demand, this reflects a **supply-side structural shift (Simpson's Paradox)** — post-Dencun blob migration (EIP-4844) and higher throughput allowed Ethereum to process more transactions at ~50× lower median fees, while still experiencing sudden 29+ Gwei congestion spikes.

---

## 2. When should `settleBatch(50)` run? (P3-Q2)

> SQL: [`02_eth_intraday_and_dayofweek_gas.sql`](sql/02_eth_intraday_and_dayofweek_gas.sql)

Across all 168 hour-of-week slots (UTC), network fees follow a predictable global market rhythm:
- **Peak congestion:** Weekday US/EU overlap (`12:00–17:00 UTC`), peaking **Monday 15:00 UTC at 9.59 Gwei**.
- **Cheapest scheduling window:** Weekend early morning (`00:00–05:00 UTC`), bottoming **Sunday 01:00 UTC at 1.05 Gwei** — an **−89.0% base-fee discount** achieved purely through cron scheduling.

---

## 3. Stress-testing 4,664 real Olist shipping refunds on L1 (P3-Q3 & P3-Q4)

> SQL: [`03_escrow_cost_percentiles.sql`](sql/03_escrow_cost_percentiles.sql) · Python: [`01_gas_feasibility_analysis.ipynb`](notebooks/01_gas_feasibility_analysis.ipynb)

Multiplying Phase 2's measured EVM gas (**`123,215` Single** vs. **`97,694` Batch-50**) by real 2-year L1 percentiles (at `$3,000 ETH` + `1.0 Gwei` priority tip) against Olist's 4,664 eligible refunds (`$24,174` pool, `$3.69` median):

| L1 Gas Regime | Base Fee | Single Tx | Batch-50 | Orders Gas > 10% | Orders Gas > 100% | Batch-50 Pool Overhead |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| P10 (Very Quiet) | 0.19 Gwei | $0.44 | $0.35 | 39.7% | 0.0% | 6.7% |
| P25 (Low) | 0.48 Gwei | $0.55 | $0.43 | 62.4% | 0.0% | 8.4% |
| **P50 (Median)** | **2.46 Gwei** | **$1.28** | **$1.01** | **91.9%** | **0.0%** | **19.5%** |
| P75 (Busy) | 10.19 Gwei | $4.14 | $3.28 | 99.7% | 33.6% | 63.3% |
| **P90 (High)** | **21.46 Gwei** | **$8.30** | **$6.58** | **100.0%** | **79.9%** | **127.0%** |
| P99 (Spike) | 58.57 Gwei | $22.02 | $17.46 | 100.0% | 97.6% | 336.8% |

**Break-even check (P3-Q4):** Keeping L1 Batch-50 gas ≤ 10% of the refund requires a minimum shipping refund of **$10.13 (~R$ 51)** at median gas (`$3,000 ETH`), rising to **$65.81 (~R$ 329)** during P90 congestion. Even among Olist's **Premium tier (> R$ 300)**, only **31.2%** of orders are viable on L1 at median gas — and just **0.3%** at P90.

💡 **Why it matters:** *Micro-refund commerce cannot run reliably on Ethereum L1. A single congestion spike turns a 20% fee drag into a 127%–337% loss.*

---

## 4. Final Architectural Verdict: L1 vs. Layer 2 Rollups (P3-Q5)

Because `DeliveryEscrow.sol` compiles to standard EVM bytecode, deploying it on an EVM-equivalent **Layer 2 Rollup (Base / Arbitrum / Optimism)** requires **zero Solidity rewrites** while cutting execution fees ~100–500× (~$0.02/order post-Dencun):

| Deployment Architecture | Cost / Order | 4,664 Refunds (% of Pool) | All 96,470 Orders (% of GMV) | Orders Viable (≤ 10%) |
| :--- | :---: | :---: | :---: | :---: |
| Ethereum L1 — Single Tx (P50) | $1.28 | $5,959 (24.7%) | $123,265 (4.00%) | 4.4% |
| Ethereum L1 — Batch-50 (P50) | $1.01 | $4,725 (19.6%) | $97,733 (3.17%) | 8.1% |
| Ethereum L1 — Batch-50 (P90) | $6.58 | $30,696 (127.0%) | $634,907 (20.59%) | 0.0% |
| **Ethereum Layer 2 (Base/Arbitrum) — Batch-50** | **$0.02** | **$91.88 (0.38%)** | **$1,900 (0.062%)** | **100.0%** |

💡 **Why it matters:** *On Ethereum Layer 2, automated smart-contract escrow protects every single order on the marketplace for 0.062% of GMV — roughly 50× cheaper than Web2 credit-card processing fees, with zero manual dispute tickets.*

---

## 5. Limitations & Critical Trade-Offs

Low Layer 2 gas fees prove **economic feasibility**, *not* universal superiority over Web2:

- **Native ETH vs. Stablecoin Overhead:** Phase 2 measured native ETH transfers (`97,694` gas batched). Real commerce must use fiat-pegged stablecoins (e.g., USDC/BRLA) to avoid exchange-rate volatility, adding ERC-20 `approve` / `transferFrom` gas overhead (~40–60% higher gas units, though still cents on L2).
- **The Oracle Bottleneck:** Cheap on-chain execution does not verify physical delivery — if a carrier feed logs a wrong scan (like the 23 timestamp anomalies found in Phase 1), the contract still executes on bad data.
- **L2 Trade-Offs & Web2 Alternatives:** Layer 2 rollups currently rely on centralized sequencers and require wallet abstraction for mainstream buyers. For domestic B2C marketplaces with instant bank rails (like Brazil's Pix), automated Web2 refunds remain simpler; Web3 escrow delivers its strongest ROI in **cross-border or low-trust multi-party trade**. *(See the full counter-argument analysis in [Executive Summary](../conclusion/README.md).)*

---

## Methodology & Files

**Tools:** Google BigQuery (`bigquery-public-data.crypto_ethereum.blocks`) · Python (`Pandas`, `NumPy`) *(unified Matplotlib/Seaborn charts planned in V2.0)*

```text
phase-3-ethereum-onchain-analysis/
├── sql/
│   ├── 01_eth_daily_gas_and_congestion.sql   → Daily L1 gas, 7d/30d moving averages, LAG & PERCENT_RANK
│   ├── 02_eth_intraday_and_dayofweek_gas.sql → 7x24 UTC scheduling matrix for settleBatch(50)
│   └── 03_escrow_cost_percentiles.sql        → P10–P99 gas percentiles priced against Phase 2 EVM gas
├── notebooks/
│   └── 01_gas_feasibility_analysis.ipynb     → P3-Q1 to P3-Q5 stress tests, break-even & L1 vs. L2 verdict
└── README.md
```

---

**[→ Read the Final Executive Summary](../conclusion/)**
