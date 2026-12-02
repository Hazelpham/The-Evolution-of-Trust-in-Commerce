<div align="center">

# 🗺️ The Evolution of Trust in Commerce

### *A Three-Phase Data Research Project: From Web2 E-commerce Pain Points to Web3 Blockchain Solutions*

![SQL](https://img.shields.io/badge/SQL-BigQuery-4285F4?style=for-the-badge&logo=google-cloud)
![Python](https://img.shields.io/badge/Python-Pandas_%7C_NumPy-3776AB?style=for-the-badge&logo=python)
![Solidity](https://img.shields.io/badge/Solidity-Next_Up-363636?style=for-the-badge&logo=solidity)
![Ethereum](https://img.shields.io/badge/Ethereum-Planned-3C3C3D?style=for-the-badge&logo=ethereum)

---

**`Status: ✅ Phase 1 Core Analysis Complete · 🛠️ Preparing Phase 2`**

</div>

---

## 🧭 Quick Navigation

| Phase | Title | Tools | Status |
|:-----:|-------|-------|:------:|
| [📊 Phase 1](./phase-1-olist-web2-analysis/) | **Diagnosing the Pain** — Olist Web2 Analysis | BigQuery SQL · Python (Pandas, NumPy) | ✅ Core Done *(Charts Next)* |
| [🛠️ Phase 2](./phase-2-blockchain-solution/) | **Engineering the Cure** — Blockchain Escrow | Solidity · Python (`web3.py`) · Remix / Ganache | 🟡 Next Up |
| [📈 Phase 3](./phase-3-ethereum-onchain-analysis/) | **Validating the Future** — On-chain Gas Analysis | Dune Analytics · SQL · Python | 🟡 Planned |

---

## 📖 The Story

**What happens when customers lose trust in e-commerce?**

Using 96,470 delivered orders from **Olist** — Brazil's largest e-commerce marketplace — this project investigates how broken delivery promises erode customer trust in traditional (Web2) commerce, and whether blockchain automation can fix it at scale.

- **Phase 1** quantifies the Web2 failure using BigQuery SQL and Python multivariate analysis: only 6.8% of orders arrive late, yet they drive **36.7% of all 1-star reviews** — and controlled comparisons prove customers punish *broken promises* far more than slow shipping itself.
- **Phase 2** turns those findings into code: a **Solidity Smart Contract Escrow** that automatically refunds **100% of each order's shipping fee** once delivery is 4+ days late, tested against the 6,534 real late orders from Phase 1.
- **Phase 3** stress-tests the economics on **Ethereum on-chain data**: because **69.8%** of Phase 1 shipping refunds are ≤ R$ 25 (~$5), Phase 3 evaluates whether Ethereum Mainnet gas fees make micro-refunds viable — or whether Layer 2 / batching is required.

> *The result is a complete, data-driven argument for the evolution of commerce — from centralized trust to programmable transparency.*

---

## 🏗️ Project Architecture

```text
  📊 PHASE 1                   🛠️ PHASE 2                   📈 PHASE 3
┌──────────────────┐         ┌──────────────────┐         ┌──────────────────┐
│ Olist Web2       │────────▶│ Web3 Escrow      │────────▶│ Ethereum         │
│ Analysis         │ 6,534   │ Smart Contract   │ ~R$ 18  │ On-chain Gas     │
│                  │ late    │                  │ median  │ Feasibility      │
│ BigQuery SQL     │ orders  │ Solidity +       │ freight │                  │
│ + Python         │ (≥4d)   │ Python (web3.py) │ refund  │ Dune SQL + Py    │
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
├── phase-2-blockchain-solution/           ← 🛠️ Solidity + web3.py + Remix / Ganache
│   └── (smart contracts, batch simulation scripts, test results)
│
├── phase-3-ethereum-onchain-analysis/     ← 📈 Dune Analytics + SQL + Python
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

### 🛠️ Phase 2 — Smart Contract Escrow *(Next Up)*
| Metric | Finding |
| :--- | :--- |
| Auto-Refund Execution Rate (6,534 orders) | `🔜 Pending` |
| Single vs. Batch Gas Used per Order | `🔜 Pending` |
| Security & Edge-Case Tests | `🔜 Pending` |

### 📈 Phase 3 — On-chain Gas Validation *(Planned)*
| Metric | Finding |
| :--- | :--- |
| Ethereum L1 vs. L2 Gas Cost | `🔜 Pending` |
| Minimum Viable Refund Threshold | `🔜 Pending` |

---

## 🛠️ Tech Stack

| Tool | Phase | Purpose | Status |
| :--- | :---: | :--- | :---: |
| **SQL & Google BigQuery** | 1 | Data audit, mart engineering & KPI analysis | ✅ Active |
| **Python (Pandas, NumPy)** | 1 | Vectorized ETL & multivariate statistics (M1–M6) | ✅ Active |
| **Matplotlib & Seaborn** | 1 | Statistical storytelling charts | 🔜 In Progress |
| **Tableau / Power BI & ML** | 1 (V2.0) | Interactive regional map & Predictive Escrow Routing | 🔜 V2.0 Planned |
| **Solidity & `web3.py`** | 2 | Smart contract escrow & batch refund simulation | 🔜 Next Up |
| **Dune Analytics** | 3 | Ethereum on-chain gas & cost-viability queries | 🔜 Planned |

---

## 🚀 Roadmap

- [x] Design 3-phase project architecture & storytelling flow
- [x] **Phase 1 (SQL)** — Audit raw Olist tables, build clean mart, quantify logistics & trust KPIs on BigQuery
- [x] **Phase 1 (Python)** — Vectorized Pandas ETL (100% BigQuery parity) & 6 multivariate analyses (M1–M6)
- [ ] **Phase 1 (Viz)** — Add Matplotlib & Seaborn charts to `02_eda_and_visualization.ipynb` & embed in README
- [ ] **Phase 2** — Build Solidity Escrow contract (100% freight refund at ≥ 4d) & measure real EVM gas
- [ ] **Phase 3** — Benchmark Ethereum L1/L2 gas costs against Phase 1's R$ 18.44 median / R$ 25.92 avg refund
- [ ] **V2.0 Polish** — Add interactive Tableau / Power BI dashboard, ML delay-risk routing & executive summary

---

## 👤 About the Author

**Hazel Pham**

Data Analyst building end-to-end projects with **SQL (BigQuery)** and **Python (Pandas, NumPy)**, expanding into Data Visualization (**Matplotlib, Seaborn, Tableau, Power BI**), Machine Learning, and Web3 on-chain analytics.

> *"I believe the future of commerce lies at the intersection of data transparency and decentralized trust."*

🔗 GitHub: [@Hazelpham](https://github.com/Hazelpham)

---

<div align="center">

⭐ **If you find this project interesting, please give it a star!**

*Built with curiosity, data, and a vision for trustworthy commerce.*

</div>
