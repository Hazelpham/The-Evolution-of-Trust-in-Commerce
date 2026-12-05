<div align="center">

# 🗺️ The Evolution of Trust in Commerce

### *A Three-Phase Data Research Project: From Web2 E-commerce Pain Points to Web3 Blockchain Solutions*

![SQL](https://img.shields.io/badge/SQL-BigQuery-4285F4?style=for-the-badge&logo=google-cloud)
![Python](https://img.shields.io/badge/Python-Pandas_%7C_NumPy_%7C_web3.py-3776AB?style=for-the-badge&logo=python)
![Solidity](https://img.shields.io/badge/Solidity-0.8.20-363636?style=for-the-badge&logo=solidity)
![Ethereum](https://img.shields.io/badge/Ethereum-On--chain_Analysis-3C3C3D?style=for-the-badge&logo=ethereum)

---

**`Status: ✅ V1.0 Core Complete (Phases 1–3) · 🎨 Next: V2.0 (Data Visualization & Machine Learning)`**

</div>

---

## 🧭 Quick Navigation

| Phase | Title | Tools | Status |
|:-----:|-------|-------|:------:|
| [📊 Phase 1](./phase-1-olist-web2-analysis/) | **Diagnosing the Pain** — Olist Web2 Analysis | BigQuery SQL · Python (Pandas, NumPy) | ✅ V1.0 Done *(Viz & ML in V2.0)* |
| [🛠️ Phase 2](./phase-2-blockchain-solution/) | **Engineering the Cure** — Blockchain Escrow | Solidity · `web3.py` · Ganache · Remix | ✅ Complete |
| [📈 Phase 3](./phase-3-ethereum-onchain-analysis/) | **Validating the Future** — On-chain Gas Analysis | BigQuery SQL (`crypto_ethereum`) · Python | ✅ V1.0 Done *(Viz in V2.0)* |
| [🏆 Conclusion](./conclusion/) | **Executive Summary** — Balanced Web2 vs. Web3 Verdict | Cross-Phase Synthesis & Citations | ✅ V1.0 Done |

---

## 📖 The Story

**What happens when customers lose trust in e-commerce — and can blockchain actually fix it at scale?**

Using 96,470 delivered orders from **Olist** (Brazil's largest marketplace), a custom **Solidity Smart Contract**, and **731 days of real Ethereum Mainnet blocks (2024–2025)**, this project follows one continuous chain of evidence:

- **Phase 1 (Web2 Problem):** Only 6.8% of orders arrive late, yet they drive **36.7% of all 1-star reviews** — and controlled comparisons prove customers punish *broken promises* (past 4+ days late) far more than slow shipping itself.
- **Phase 2 (Web3 Solution):** Encodes the Phase 1 rule into a gas-optimized Solidity escrow (`DeliveryEscrow.sol`) that automatically refunds **100% of each order's shipping fee** at ≥ 4 days late — verified on local Ganache and Remix IDE (`5/5` security tests, `100%` payout parity across 200 real Olist orders, **`97,694` gas/order** with 50-order batching).
- **Phase 3 (Economic Verdict & Critical Evaluation):** Multiplies Phase 2's measured EVM gas by 2 years of real Ethereum blocks. Because escrow must wrap **all 96,470 orders** to refund **4,664 late orders (20.7×)**, **Ethereum L1 overhead dwarfs the refunds paid** (`≈68%` even on calm 2025 days; `404%` at the 2-year median; `2,626%` at P90). **Ethereum Layer 2** (*modeled* ~$0.02/order) cuts full-platform gas to **$1,900 (0.062% of GMV, ≈7.9% of refunds)**. The [Executive Summary](./conclusion/) weighs genuine Web3 advantages (neutral auditable rules, avoiding $15–$30 card disputes & 6.4%–9.5% cross-border fees) against real limitations (the Oracle Problem, Brazil's zero-fee Pix alternative, stablecoin/UX overhead) to define *where* blockchain escrow actually beats traditional rails.

> *The result is a balanced, data-driven argument on the evolution of commerce — separating real programmable-trust advantages from blockchain hype.*

---

## 🏗️ Project Architecture

```text
  📊 PHASE 1                   🛠️ PHASE 2                   📈 PHASE 3
┌──────────────────┐         ┌──────────────────┐         ┌──────────────────┐
│ Olist Web2       │────────▶│ Web3 Escrow      │────────▶│ Ethereum         │
│ Analysis         │ 4,664   │ Smart Contract   │ 97.7K - │ On-chain Gas     │
│                  │ refunds │                  │ 123.2K  │ Feasibility      │
│ BigQuery SQL     │ ($3.69  │ Solidity +       │ gas/ord │                  │
│ + Python         │ median) │ web3.py + Ganache│         │ BigQuery + Py    │
└──────────────────┘         └──────────────────┘         └──────────────────┘
  "Here's the                  "Here's the                  "L1 VOLATILE,
   PROBLEM"                     SOLUTION"                    L2 FEASIBLE"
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
│   └── README.md                             (full Phase 1 case study)
│
├── phase-2-blockchain-solution/           ← 🛠️ Solidity + web3.py + Ganache + Remix
│   ├── contracts/                            (DeliveryEscrow.sol — 2-slot packed escrow)
│   ├── notebooks/                            (01_escrow_simulation.ipynb — tests & gas benchmarks)
│   ├── findings/                             (Ganache screenshots + phase2_gas_benchmarks.csv)
│   └── README.md                             (full Phase 2 engineering & benchmark report)
│
├── phase-3-ethereum-onchain-analysis/     ← 📈 BigQuery Ethereum Public Data + Python
│   ├── sql/                                  (01–03 daily gas, 7x24 schedule & cost percentiles)
│   ├── notebooks/                            (01_gas_feasibility_analysis.ipynb — P3-Q1 to Q5)
│   └── README.md                             (full Phase 3 L1 vs. L2 economic analysis)
│
└── conclusion/                            ← 🏆 Balanced Web2 vs. Web3 Verdict, Citations & V2.0
```

---

## 🔑 Key Findings

### 📊 Phase 1 — The Trust Crisis in Web2 *(V1.0 Complete)*
| Metric | Verified Finding |
| :--- | :--- |
| Orders Analyzed | 96,470 valid delivered orders (2016–2018; 95,824 reviewed) |
| Late Delivery Rate | **6.77%** (6,534 orders) — **72%** caused in carrier transit |
| Regional Peak Shocks | `AL` (21.4%), `MA` (17.4%) overall; **RJ spiked to 34.3%** in Feb–Mar 2018 |
| Trust Collapse (On-Time vs. Late) | 6.6% → **53.8%** 1-star rate (**8× higher**; **36.7%** of all 1-star reviews) |
| Speed vs. Broken Promise *(Multivariate)* | 22–30d *on-time* = 9.9% 1-star vs. 8–14d *late* = **26.9%** 1-star (Spearman ρ = −0.40) |
| Recommended Escrow Rule (≥ 4d, 100% Freight) | **4,664 orders** · **R$ 121K** pool · captures **86.5%** of late 1-star reviews |
| Refund Size Distribution | Median **R$ 18.44 (~$3.69)** · **69.8%** of payouts are ≤ R$ 25 (~$5) |

### 🛠️ Phase 2 — Smart Contract Escrow *(Complete)*
| Metric | Verified Finding |
| :--- | :--- |
| Security & Edge-Case Tests | **5 / 5 PASSED** (double-refund, unauthorized caller, boundary & invalid input guards) |
| On-Chain Payout Parity (Olist Replay) | **100.00%** exact match across 200 real Olist late orders |
| Single-Order Lifecycle Gas (`>= 4d` refund) | **123,215 gas** (`71,506` create + `51,708` settle; 2-slot `uint80` packing) |
| Batch-50 Settlement Optimization | **26,187 gas / order** (**−50.8%** settlement gas; **97,694 gas** full lifecycle) |

### 📈 Phase 3 — Ethereum On-Chain Gas Feasibility *(V1.0 Complete)*
| Metric | Verified Finding (2024–2025 Real Blocks, 731 Days) |
| :--- | :--- |
| L1 Median Gas Drop (Pre-Dencun → 2025) | 26.38 Gwei → **0.48 Gwei** (−98.2%), though spikes still reach **29.4 Gwei** |
| Off-Peak `settleBatch(50)` Scheduling | Sun 01:00 UTC (`1.05 Gwei`) vs. Mon 15:00 UTC (`9.59 Gwei`) = **−89.0% base fee** |
| L1 Batch-50 Per Refund (Calm 2025 / 2-yr P50 / P90) | **$0.17–$0.43** (calm 2025) · **$1.01** (2-yr P50) · **$6.58** (P90; **79.9%** underwater) |
| Program-Level L1 Cost (All 96,470 Orders) | **≈68%** of refunds paid (calm 2025) · **404%** (2-yr P50) · **2,626%** (P90) |
| Layer 2 Rollup Benchmark *(Modeled)* | **~$0.02/order** → **$1,900** for all 96,470 orders (**0.062%** GMV · **≈7.9%** of refunds paid) |

---

## 🛠️ Tech Stack

| Tool | Phase | Purpose | Status |
| :--- | :---: | :--- | :---: |
| **SQL & Google BigQuery** | 1, 3 | Olist mart engineering, KPIs & `crypto_ethereum` on-chain queries | ✅ Active |
| **Python (Pandas, NumPy)** | 1, 2, 3 | Vectorized ETL, multivariate statistics & L1/L2 gas economics | ✅ Active |
| **Solidity (`0.8.20`) & `web3.py`** | 2 | Gas-optimized escrow contract, unit tests & EVM benchmarks | ✅ Active |
| **Ganache & Remix IDE** | 2 | Local Ethereum node proof & interactive contract verification | ✅ Active |
| **Matplotlib & Seaborn** | 1–3 (V2.0) | Unified statistical storytelling charts across all 3 phases | 🔜 Next (V2.0) |
| **Tableau / Power BI** | 1 (V2.0) | Interactive Brazil regional map & Escrow What-If simulator | 🔜 Planned (V2.0) |
| **Machine Learning (`scikit-learn`)** | 1 (V2.0) | Predictive Escrow Routing (`03_delay_risk_ml.ipynb`) | 🔜 Planned (V2.0) |

---

## 🚀 Roadmap

- [x] Design 3-phase project architecture & storytelling flow
- [x] **Phase 1 (V1.0)** — BigQuery SQL audit/mart/KPIs + Pandas ETL parity & 6 multivariate analyses (M1–M6)
- [x] **Phase 2 (V1.0)** — `DeliveryEscrow.sol` (100% freight refund at ≥ 4d), live Ganache proof & EVM gas benchmarks
- [x] **Phase 3 (V1.0)** — 731-day Ethereum on-chain BigQuery SQL & Python L1 vs. Layer 2 feasibility analysis
- [x] **Conclusion (V1.0)** — Cross-phase Executive Summary with Web2 vs. Web3 trade-offs & institutional citations
- [ ] **V2.0 — Data Visualization** — Unified Matplotlib & Seaborn charts across Phases 1–3 + Tableau / Power BI interactive dashboard
- [ ] **V2.0 — Machine Learning** — Checkout delay-risk classifier (`03_delay_risk_ml.ipynb`) for Predictive Escrow Routing

---

## 👤 About the Author

**Hazel Pham**

Data Analyst building end-to-end projects with **SQL (BigQuery)**, **Python (Pandas, NumPy, `web3.py`)**, and **Solidity**, expanding into Data Visualization (**Matplotlib, Seaborn, Tableau, Power BI**) and **Machine Learning**.

> *"I believe the future of commerce lies at the intersection of data transparency and decentralized trust."*

🔗 GitHub: [@Hazelpham](https://github.com/Hazelpham)

---

<div align="center">

⭐ **If you find this project interesting, please give it a star!**

*Built with curiosity, data, and a vision for trustworthy commerce.*

</div>
