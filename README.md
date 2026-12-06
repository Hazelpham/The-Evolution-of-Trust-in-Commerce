<div align="center">

# 🗺️ The Evolution of Trust in Commerce

### *A Three-Phase Data Project: From Web2 E-Commerce Pain Points to Web3 Smart-Contract Reality*

![SQL](https://img.shields.io/badge/SQL-BigQuery-4285F4?style=for-the-badge&logo=google-cloud)
![Python](https://img.shields.io/badge/Python-Pandas_%7C_NumPy_%7C_web3.py-3776AB?style=for-the-badge&logo=python)
![Solidity](https://img.shields.io/badge/Solidity-0.8.20-363636?style=for-the-badge&logo=solidity)
![Ethereum](https://img.shields.io/badge/Ethereum-On--chain_Analysis-3C3C3D?style=for-the-badge&logo=ethereum)

---

`Status: ✅ V1.0 Core Complete (Phases 1–3) · 🎨 Next: V2.0 (Data Visualization & Machine Learning)`

</div>

---

## 🧭 Quick Navigation

| Phase | Title | Tools | Status |
|:-----:|-------|-------|:------:|
| [📊 Phase 1](./phase-1-olist-web2-analysis/) | **Diagnosing the Pain** — Olist Web2 Analysis | BigQuery SQL · Python (Pandas, NumPy) | ✅ V1.0 Done *(Viz & ML in V2.0)* |
| [🛠️ Phase 2](./phase-2-blockchain-solution/) | **Engineering the Cure** — Smart-Contract Escrow | Solidity · `web3.py` · Ganache · Remix | ✅ Complete |
| [📈 Phase 3](./phase-3-ethereum-onchain-analysis/) | **Validating the Math** — Ethereum Gas Analysis | BigQuery SQL · Python | ✅ V1.0 Done *(Viz in V2.0)* |
| [🏆 Conclusion](./conclusion/) | **Executive Summary** — Web2 vs. Web3 Verdict | Trade-offs & Institutional Citations | ✅ V1.0 Done |

---

## 📖 The Story in 30 Seconds

*When a late package breaks customer trust in e-commerce, can a blockchain smart contract fix it — and does the math actually hold up?*

Using 96,470 delivered orders from **Olist** (Brazil), a custom **Solidity smart contract**, and **731 days of real Ethereum blocks (2024–2025)**, this project tests the idea end to end:

- **Phase 1 *(The Problem)*:** Only 6.8% of Olist orders arrive late, yet they generate **36.7% of all 1-star reviews**. Controlled comparisons show buyers punish *broken delivery promises* past 4+ days late, not slow shipping itself.
- **Phase 2 *(The Solution)*:** Encodes that rule into `DeliveryEscrow.sol` — automatically refunding **100% of the shipping fee** at 4+ days late. Verified on local Ganache (`8/8` security tests incl. reentrancy, `100%` accuracy across 200 real Olist orders, and `97,694` gas/order with 50-order batching).
- **Phase 3 *(The Reality Check)*:** Because you don't know which orders will be late at checkout, escrow has to wrap *all 96,470 orders* to refund 4,664 (**20.7×** more transactions). **Ethereum L1** loses money at scale (~68% of refunds even on calm 2025 days; 404% at the 2-year median). **Layer 2** (*modeled* ~$0.02/order) brings total gas down to **$1,900** (0.062% of GMV, ~7.9% of refunds).
- **Conclusion *(Balanced Verdict)*:** Blockchain shines in *cross-border or low-trust B2B/P2P trade* (avoiding 6.4%–9.5% bank fees and $15–$30 card disputes), whereas a *domestic B2C marketplace* like Olist is still better served by automated Web2 refunds (e.g., Pix) and honest delivery estimates.

> *Separating genuine programmable-trust advantages from blockchain hype, backed by real data.*

---

## 🏗️ Project Flow

```text
  📊 PHASE 1                   🛠️ PHASE 2                   📈 PHASE 3
┌──────────────────┐         ┌──────────────────┐         ┌──────────────────┐
│ Olist Web2       │────────▶│ Web3 Escrow      │────────▶│ Ethereum         │
│ Analysis         │ 4,664   │ Smart Contract   │ 97.7K - │ Gas Feasibility  │
│                  │ refunds │                  │ 123.2K  │                  │
│ BigQuery SQL     │ ($3.69  │ Solidity +       │ gas/ord │ BigQuery + Py    │
│ + Python         │ median) │ web3.py + Ganache│         │ (731 days)       │
└──────────────────┘         └──────────────────┘         └──────────────────┘
  "Find the                    "Build & measure             "L1 too volatile,
   breaking point"              the refund vault"            L2 feasible*"
```

---

## 📁 Repository Structure

```text
The-Evolution-of-Trust-in-Commerce/
│
├── README.md                              ← You are here
│
├── phase-1-olist-web2-analysis/           ← 📊 BigQuery SQL + Python (Pandas, NumPy)
│   ├── sql/                                  (01–05 audit, mart & KPI queries)
│   ├── notebooks/                            (01 ETL parity + 02 M1–M6 multivariate analysis)
│   ├── findings/                             (late_orders_for_escrow.csv — 6,534 late orders)
│   └── README.md
│
├── phase-2-blockchain-solution/           ← 🛠️ Solidity + web3.py + Ganache + Remix
│   ├── contracts/                            (DeliveryEscrow.sol — 2-slot packed escrow)
│   ├── scripts/                              (ganache_demo.py — 3-block local Ganache demo)
│   ├── notebooks/                            (01_escrow_simulation.ipynb — tests & gas benchmarks)
│   ├── findings/                             (Ganache screenshots + phase2_gas_benchmarks.csv)
│   └── README.md
│
├── phase-3-ethereum-onchain-analysis/     ← 📈 BigQuery Ethereum Blocks + Python
│   ├── data/                                 (eth_daily_gas.csv & eth_hourly_gas.csv — 731 days)
│   ├── sql/                                  (01–03 daily gas, 7x24 schedule & percentiles)
│   ├── notebooks/                            (01_gas_feasibility_analysis.ipynb — P3-Q1 to Q6)
│   └── README.md
│
└── conclusion/                            ← 🏆 Balanced Web2 vs. Web3 Verdict & Citations
```

*Reproducibility:* All Phase 1–3 handoff CSVs (`late_orders_for_escrow.csv`, `phase2_gas_benchmarks.csv`, `eth_daily_gas.csv`, `eth_hourly_gas.csv`) and the local Ganache demo script (`ganache_demo.py`) are committed directly in this repository so Phase 2 and Phase 3 notebooks can be reproduced end to end; raw Olist CSVs come from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and Ethereum block data comes from Google BigQuery (`bigquery-public-data.crypto_ethereum.blocks`).

---

## 🔑 Key Findings

### 📊 Phase 1 — Web2 Trust Erosion *(V1.0 Complete)*
| Metric | Finding |
| :--- | :--- |
| Orders analyzed | 96,470 valid delivered orders (2016–2018; 95,824 reviewed) |
| Late delivery rate | 6.77% (6,534 orders) — **72%** delayed in carrier transit |
| Regional peak shocks | `AL` (21.4%), `MA` (17.4%); **RJ spiked to 34.3%** in Feb–Mar 2018 |
| Trust collapse (on-time vs. late) | 6.6% → **53.8%** 1-star rate (**36.7%** of all 1-star reviews) |
| Speed vs. broken promise | 22–30d *on time* = 9.9% 1-star vs. 8–14d *late* = **26.9%** (Spearman ρ = −0.40) |
| Escrow rule (≥ 4d, 100% shipping) | 4,664 orders · R$ 121K pool · captures **86.5%** of late 1-star reviews |
| Refund size distribution | Median **R$ 18.44 (~$3.69)** · 69.8% of payouts are ≤ R$ 25 (~$5) |

### 🛠️ Phase 2 — Smart-Contract Escrow *(Complete)*
| Metric | Finding |
| :--- | :--- |
| Security & edge-case tests | **8 / 8 passed** (reentrancy CEI, double-refund, access control, batch & input guards) |
| Payout accuracy (Olist replay) | **100.0%** exact match across 200 real late orders |
| Single-order gas (≥ 4d refund) | 123,215 gas (`71,506` create + `51,708` settle; 2-slot packing) |
| Batch-50 settlement | **26,187 gas / order** (−50.8% settle gas · **97,694 gas** full lifecycle) |

### 📈 Phase 3 — Ethereum Gas Reality *(V1.0 Complete)*
| Metric | Finding *(2024–2025, 731 Days)* |
| :--- | :--- |
| L1 median gas (Pre-Dencun → 2025) | 26.38 Gwei → **0.48 Gwei** (−98.2%), spikes still hit 29.4 Gwei |
| Off-peak scheduling discount | Sun 01:00 UTC (`1.05 Gwei`) vs. Mon 15:00 UTC (`9.59 Gwei`, **−89%**) |
| L1 Batch-50 per refund | $0.17–$0.43 *(calm 2025)* · $1.01 *(2-yr P50)* · **$6.58** *(P90; 79.9% underwater)* |
| Program-level L1 gas (all 96,470 orders) | ~68% *(calm 2025)* · **404%** *(2-yr P50)* · 2,626% *(P90)* of refunds paid |
| Layer 2 benchmark *(modeled)* | ~$0.02/order → **$1,900** total (0.062% GMV · ~7.9% of refunds paid) |

---

## 🛠️ Tech Stack

| Tool | Phase | Role | Status |
| :--- | :---: | :--- | :---: |
| SQL & Google BigQuery | 1, 3 | Olist mart engineering, KPIs & `crypto_ethereum` queries | ✅ Active |
| Python (`Pandas`, `NumPy`) | 1–3 | Vectorized ETL, multivariate stats & gas modeling | ✅ Active |
| Solidity (`0.8.20`) & `web3.py` | 2 | Gas-optimized escrow contract, unit tests & EVM benchmarks | ✅ Active |
| Ganache & Remix IDE | 2 | Local blockchain proof & interactive verification | ✅ Active |
| Matplotlib & Seaborn | 1–3 | Unified statistical charts across all phases | 🔜 Next (V2.0) |
| Tableau / Power BI | 1 | Interactive regional map & escrow simulator | 🔜 Planned (V2.0) |
| Machine Learning (`scikit-learn`) | 1 | Checkout delay-risk classifier (*Predictive Escrow Routing*) | 🔜 Planned (V2.0) |

---

## 🚀 Roadmap

- [x] **Phase 1 (V1.0)** — BigQuery SQL pipeline + Pandas ETL parity & 6 multivariate analyses (M1–M6)
- [x] **Phase 2 (V1.0)** — `DeliveryEscrow.sol` (100% shipping refund at ≥ 4d), live Ganache proof & gas benchmarks
- [x] **Phase 3 (V1.0)** — 731-day Ethereum BigQuery SQL & Python L1 vs. Layer 2 feasibility analysis
- [x] **Conclusion (V1.0)** — Balanced Web2 vs. Web3 verdict with institutional references
- [ ] **V2.0 — Data Visualization** — Unified Matplotlib & Seaborn charts + Tableau / Power BI dashboard
- [ ] **V2.0 — Machine Learning** — Checkout delay-risk classifier (`03_delay_risk_ml.ipynb`) to reduce the 20.7× escrow wrapper overhead

---

## 👤 About the Author

**Hazel Pham**

Data Analyst building end-to-end projects with SQL (BigQuery), Python (Pandas, NumPy, `web3.py`), and Solidity, expanding into Data Visualization (Matplotlib, Seaborn, Tableau, Power BI) and Machine Learning.

> *"The future of commerce isn't Web2 versus Web3 — it's knowing where data, automation, and decentralized trust each belong."*

🔗 GitHub: [@Hazelpham](https://github.com/Hazelpham)

---

<div align="center">

⭐ *If you found this analysis helpful, feel free to star the repo.*

</div>
