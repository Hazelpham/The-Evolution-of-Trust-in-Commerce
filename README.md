<div align="center">

# 🗺️ The Evolution of Trust in Commerce

### *A Three-Phase Data Research Project: From Web2 E-commerce Pain Points to Web3 Blockchain Solutions*

![SQL](https://img.shields.io/badge/SQL-BigQuery-4285F4?style=for-the-badge&logo=google-cloud)
![Python](https://img.shields.io/badge/Python-Pandas_%7C_NumPy_%7C_web3.py-3776AB?style=for-the-badge&logo=python)
![Solidity](https://img.shields.io/badge/Solidity-0.8.20-363636?style=for-the-badge&logo=solidity)
![Ethereum](https://img.shields.io/badge/Ethereum-Phase_3_Next-3C3C3D?style=for-the-badge&logo=ethereum)

---

**`Status: ✅ Phase 1 & Phase 2 Complete · 📈 Next: Phase 3 On-Chain Gas Analysis`**

</div>

---

## 🧭 Quick Navigation

| Phase | Title | Tools | Status |
|:-----:|-------|-------|:------:|
| [📊 Phase 1](./phase-1-olist-web2-analysis/) | **Diagnosing the Pain** — Olist Web2 Analysis | BigQuery SQL · Python (Pandas, NumPy) | ✅ Core Done *(Charts Next)* |
| [🛠️ Phase 2](./phase-2-blockchain-solution/) | **Engineering the Cure** — Blockchain Escrow | Solidity · Remix · Ganache · Python (`web3.py`) | ✅ Complete |
| [📈 Phase 3](./phase-3-ethereum-onchain-analysis/) | **Validating the Future** — On-chain Gas Analysis | Dune / BigQuery SQL · Python | 🟡 Next Up |

---

## 📖 The Story

**What happens when customers lose trust in e-commerce?**

Using 96,470 delivered orders from **Olist** — Brazil's largest e-commerce marketplace — this project investigates how broken delivery promises erode customer trust in traditional (Web2) commerce, engineers an automated smart-contract solution, and stress-tests its real-world blockchain economics.

- **Phase 1** quantifies the Web2 failure using BigQuery SQL and Python multivariate analysis: only 6.8% of orders arrive late, yet they drive **36.7% of all 1-star reviews** — and controlled comparisons prove customers punish *broken promises* far more than slow shipping itself.
- **Phase 2** turns those findings into code: a storage-packed **Solidity Smart Contract Escrow** (`DeliveryEscrow.sol`) that automatically refunds **100% of each order's shipping fee** once delivery is 4+ days late — verified on Ganache & Remix and benchmarked on 200 real Olist orders (`123,215` gas single vs. `97,694` gas batch-50).
- **Phase 3** stress-tests the economics on **Ethereum on-chain data**: multiplying Phase 2's real gas footprint by historical Ethereum L1 vs. Layer 2 gas prices against Phase 1's **R$ 18.44 median shipping refund** (where **69.8%** of refunds are ≤ R$ 25 / ~$5).

> *The result is a complete, data-driven argument for the evolution of commerce — from centralized trust to programmable transparency.*

---

## 🏗️ Project Architecture

```text
  📊 PHASE 1                   🛠️ PHASE 2                   📈 PHASE 3
┌──────────────────┐         ┌──────────────────┐         ┌──────────────────┐
│ Olist Web2       │────────▶│ Web3 Escrow      │────────▶│ Ethereum         │
│ Analysis         │ 6,534   │ Smart Contract   │ 97.7K–  │ On-chain Gas     │
│                  │ late    │                  │ 123.2K  │ Feasibility      │
│ BigQuery SQL     │ orders  │ Solidity 0.8.20  │ gas/ord │                  │
│ + Python         │ (≥4d)   │ + web3.py/Ganache│ real    │ SQL + Python     │
└──────────────────┘         └──────────────────┘         └──────────────────┘
  "Here's the                  "Here's the                  "Here's the
   PROBLEM"                     SOLUTION"                    ECONOMIC PROOF"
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
├── phase-2-blockchain-solution/           ← 🛠️ Solidity + Remix + Ganache + web3.py
│   ├── contracts/                            (DeliveryEscrow.sol — 2-slot packed escrow)
│   ├── notebooks/                            (01 security tests, Olist replay & batch gas benchmark)
│   ├── findings/                             (phase2_gas_benchmarks.csv + Ganache/Remix proof)
│   └── README.md                             (full Phase 2 engineering & gas report)
│
├── phase-3-ethereum-onchain-analysis/     ← 📈 Dune / BigQuery SQL + Python
│   └── (gas-fee benchmarks, L1 vs. L2 viability analysis)
│
└── conclusion/                            ← 🏆 Executive summary & roadmap
```

---

## 🔑 Key Findings

### 📊 Phase 1 — The Trust Crisis in Web2 *(Completed)*
| Metric | Verified Finding |
| :--- | :--- |
| Orders Analyzed | 96,470 valid delivered orders (2016–2018; 95,824 reviewed) |
| Late Delivery Rate | **6.77%** (6,534 orders) — **72%** caused in carrier transit |
| Regional Peak Shocks | `AL` (21.4%), `MA` (17.4%) overall; **RJ spiked to 34.3%** in Feb–Mar 2018 |
| Trust Collapse (On-Time vs. Late) | 6.6% → **53.8%** 1-star rate (**8× higher**; **36.7%** of all 1-star reviews) |
| Speed vs. Broken Promise *(Multivariate)* | 22–30d *on-time* = 9.9% 1-star vs. 8–14d *late* = **26.9%** 1-star (Spearman ρ = −0.40) |
| Recommended Escrow Rule (≥ 4d, 100% Freight) | **4,664 orders** · **R$ 121K** pool · captures **86.5%** of late 1-star reviews |
| Phase 3 Gas Benchmark | Median refund **R$ 18.44** (avg R$ 25.92); **69.8%** of payouts are ≤ R$ 25 (~$5) |

### 🛠️ Phase 2 — Smart Contract Escrow *(Completed)*
| Metric | Verified Finding |
| :--- | :--- |
| Security & Edge-Case Unit Tests | **5 / 5 PASSED** (double-refund, oracle-only, threshold & amount guards) |
| Real Olist On-Chain Payout Parity | **100.00%** (200 / 200 exact cent-level matches) |
| Single-Order Refund Lifecycle Gas | **123,215 gas** (`createOrder` 71,506 + `settleOrder` 51,708) |
| Batch-50 Settlement Optimization | **26,187 gas/order** (**−50.75%** settle gas; **97,694 gas** full lifecycle) |

### 📈 Phase 3 — On-chain Gas Validation *(Next Up)*
| Metric | Finding |
| :--- | :--- |
| Ethereum L1 vs. L2 Gas Cost | `🔜 Next Up` |
| Minimum Viable Refund Threshold | `🔜 Next Up` |

---

## 🛠️ Tech Stack

| Tool | Phase | Purpose | Status |
| :--- | :---: | :--- | :---: |
| **SQL & Google BigQuery** | 1, 3 | Data audit, mart engineering, KPI & on-chain gas queries | ✅ Active |
| **Python (Pandas, NumPy)** | 1, 3 | Vectorized ETL & multivariate statistics | ✅ Active |
| **Solidity, Remix, Ganache & `web3.py`** | 2 | Smart contract escrow, live demo & EVM gas benchmarking | ✅ Active |
| **Matplotlib & Seaborn** | 1–3 | Unified statistical storytelling charts across all 3 phases | 🔜 In Progress |
| **Tableau / Power BI & ML** | 1 (V2.0) | Interactive regional map & Predictive Escrow Routing | 🔜 V2.0 Planned |

---

## 🚀 Roadmap

- [x] Design 3-phase project architecture & storytelling flow
- [x] **Phase 1 (SQL)** — Audit raw Olist tables, build clean mart, quantify logistics & trust KPIs on BigQuery
- [x] **Phase 1 (Python)** — Vectorized Pandas ETL (100% BigQuery parity) & 6 multivariate analyses (M1–M6)
- [x] **Phase 2 (Web3)** — Build `DeliveryEscrow.sol`, verify live on Ganache/Remix, benchmark EVM gas (`web3.py`)
- [ ] **Phase 3 (On-chain)** — Benchmark Ethereum L1 vs. Layer 2 gas costs against Phase 1 & 2 real inputs
- [ ] **Unified Charts (Viz)** — Add Matplotlib & Seaborn visuals across Phases 1–3 in one cohesive theme
- [ ] **V2.0 Polish** — Add interactive Tableau / Power BI dashboard, ML delay-risk routing & executive summary

---

## 👤 About the Author

**Hazel Pham**

Data Analyst building end-to-end projects with **SQL (BigQuery)**, **Python (Pandas, NumPy, `web3.py`)**, and **Solidity**, expanding into Data Visualization (**Matplotlib, Seaborn, Tableau, Power BI**) and Machine Learning.

> *"I believe the future of commerce lies at the intersection of data transparency and decentralized trust."*

🔗 GitHub: [@Hazelpham](https://github.com/Hazelpham)

---

<div align="center">

⭐ **If you find this project interesting, please give it a star!**

*Built with curiosity, data, and a vision for trustworthy commerce.*

</div>
