# 🛠️ Phase 2 — Turning a Broken Promise into Code

### *A gas-optimized Solidity escrow that automatically refunds 100% of shipping fees once a delivery is 4+ days late*

[← Back to Main Project](../README.md) · [← Phase 1: The Problem](../phase-1-olist-web2-analysis/)

---

## The Solution in 30 Seconds

Phase 1 proved two things: customer trust collapses once an order is **4+ days late**, and buyers punish seller and carrier delays almost identically. Instead of forcing buyers to file support tickets and wait for manual reviews, I encoded the Phase 1 rule directly into a **Solidity smart contract** (`DeliveryEscrow.sol`):

- **Delay < 4 days:** Escrow releases **100%** of payment to the seller.
- **Delay ≥ 4 days:** Escrow **automatically refunds 100% of the shipping fee (`freight_total`)** back to the buyer and releases the item balance to the seller — *no ticket, no dispute, no waiting*.

I verified the contract through **two complementary layers**, tested it against **200 real Olist late orders** with **100% cent-level payout parity**, and measured exact **EVM `gasUsed`** to feed directly into Phase 3.

---

## Key Results

| Metric | Verified EVM Result |
| :--- | :--- |
| 🔒 Security & edge-case unit tests | **5 / 5 PASSED** |
| 🎯 Payout parity vs. Phase 1 (200 real Olist orders) | **100.00%** (200 / 200 exact matches) |
| 🚀 One-time contract deployment cost | 664,822 gas *(2-slot `uint80` storage packing)* |
| 📦 Single-order escrow lifecycle (refund triggered) | **123,215 gas** (`71,506` create + `51,708` settle) |
| ⚡ Batch settlement (50 orders / tx) | **26,187 gas / order** (**−50.8%** settlement gas) |
| 🌉 Full lifecycle with Batch-50 settlement | **97,694 gas / order** *(Phase 3 benchmark)* |

---

## Verification Architecture (Why Two Layers?)

To provide both visual on-chain proof and one-click reproducibility for reviewers, Phase 2 is verified in two transparent layers using the *exact same* [`DeliveryEscrow.sol`](contracts/DeliveryEscrow.sol) contract:

1. **Live Local Blockchain Proof (Remix IDE + Ganache):** Compiled and interactively tested `DeliveryEscrow.sol` (`solc 0.8.20`, `paris` EVM, `optimize=200`) in **Remix IDE**, then executed a real 6-day-late order lifecycle (`0.10 ETH` order, `0.02 ETH` shipping fee) directly on a running local **Ganache** node (`http://127.0.0.1:7545`) to visually confirm on-chain blocks, gas usage, and balance transfers.
2. **Reproducible Batch Simulation & Gas Benchmark (Google Colab + `web3.py`):** Compiles `DeliveryEscrow.sol` directly from GitHub onto a real in-memory EVM (`EthereumTesterProvider`, or auto-connects to local Ganache if running), executes all 5 security tests, replays 200 real Olist late orders from Phase 1, and exports [`phase2_gas_benchmarks.csv`](findings/phase2_gas_benchmarks.csv) for Phase 3.

---

## 1. Live On-Chain Execution Proof (Ganache)

A sample 6-day-late order (`olist_demo_001`, total `0.10 ETH`, shipping fee `0.02 ETH`) was deployed and settled on local Ganache across 3 blocks:

- **Block 1 (`Contract Creation`):** Deployed `DeliveryEscrow` at `0xb90634...06C6` (`664,628 gas`).
- **Block 2 (`createOrder`):** Buyer (Account 0) locked `0.10 ETH` in escrow (`71,485 gas`).
- **Block 3 (`settleOrder`, `delayDays = 6`):** Escrow automatically refunded **`0.02 ETH`** shipping fee to Buyer and released **`0.08 ETH`** to Seller (`49,281 gas`).

![Ganache Transactions](findings/ganache_transactions.png)

After settlement, Account 1 (Seller) increased cleanly from `100.00 ETH` to **`100.08 ETH`**, while Account 0 (Buyer) retained the refunded `0.02 ETH` minus local gas (`99.92 ETH`):

![Ganache Settled Accounts](findings/ganache_accounts.png)

---

## 2. Smart Contract Design & Security (P2-Q4)

> Contract: [`contracts/DeliveryEscrow.sol`](contracts/DeliveryEscrow.sol) · Tests: [`01_escrow_simulation.ipynb`](notebooks/01_escrow_simulation.ipynb)

Key engineering choices built for gas efficiency and safety:
- **2-slot storage packing (`uint80`):** Packs `buyer (20B) + amount (10B) + settled (1B) + freightRefunded (1B)` into Slot 1 (32B) and `seller (20B) + freightAmount (10B)` into Slot 2 — saving ~20,000 `SSTORE` gas on every `createOrder`.
- **Checks-Effects-Interactions (CEI):** Marks `settled = true` *before* external ETH transfers to prevent reentrancy and double-refunds.
- **Custom errors & `unchecked` batch loop:** Replaces long revert strings and redundant loop overflow checks to cut runtime gas.

| Security / Edge-Case Test | Result |
| :--- | :---: |
| 1. Minor delay (`3 days < 4d`) → 100% to seller, 0 refund | ✅ PASS |
| 2. Breaking point (`4 days >= 4d`) → 100% freight to buyer, remainder to seller | ✅ PASS |
| 3. Guard against double settlement (second call reverts) | ✅ PASS |
| 4. Guard against unauthorized caller (non-oracle reverts) | ✅ PASS |
| 5. Guard against invalid / zero amounts (`freight > value` or `value = 0` reverts) | ✅ PASS |

---

## 3. Real Olist Replay & Single vs. Batch Gas Benchmarks (P2-Q1 → P2-Q3)

> Simulation Notebook: [`notebooks/01_escrow_simulation.ipynb`](notebooks/01_escrow_simulation.ipynb) · Output: [`findings/phase2_gas_benchmarks.csv`](findings/phase2_gas_benchmarks.csv)

Replaying a stratified sample of **200 real Olist late orders** (100 minor-delay `1–3d`, 100 breaking-point `>= 4d`) confirmed **100.00% exact payout parity** with Phase 1 and produced exact single-order gas measurements:

| Scenario (Single-Order Settlement) | Orders Tested | Avg `createOrder` Gas | Avg `settleOrder` Gas | Full Lifecycle Gas |
| :--- | :---: | :---: | :---: | :---: |
| Late 1–3d (100% to Seller) | 100 | 71,507 | 42,090 | 113,596 |
| **Late ≥ 4d (100% Freight Refund)** | **100** | **71,506** | **51,708** | **123,215** |

Because every Ethereum transaction pays a fixed `21,000` base fee, settling orders in batches via `settleBatch(...)` cuts settlement gas **in half**:

| Batch Size (`settleBatch`) | Total Tx Gas | Settlement Gas / Order | Gas Saved vs. Single |
| :---: | :---: | :---: | :---: |
| 1 order | 53,169 | 53,169 | 0.0% |
| 5 orders | 155,709 | 31,142 | −41.4% |
| 10 orders | 283,875 | 28,388 | −46.6% |
| 25 orders | 668,481 | 26,739 | −49.7% |
| **50 orders** | **1,309,359** | **26,187** | **−50.8%** |

💡 **Why it matters:** *Smart-contract automation works technically with 100% accuracy and batching cuts settlement gas by 50.8%, bringing total lifecycle gas down to ~97.7K gas/order. The decisive question now shifts to Phase 3: when multiplied by real Ethereum gas prices, can a ~97.7K–123.2K gas workflow remain cheaper than Phase 1's R$ 18.44 (~$3.70) median shipping refund?*

---

## Repository Structure

```text
phase-2-blockchain-solution/
├── contracts/
│   └── DeliveryEscrow.sol              → Solidity ^0.8.20 2-slot packed escrow (single + batch)
├── notebooks/
│   └── 01_escrow_simulation.ipynb      → Security tests, 200-order Olist replay & batch gas benchmark
├── findings/
│   ├── ganache_transactions.png        → Live Ganache transaction log (Blocks 1–3)
│   ├── ganache_accounts.png            → Live Ganache post-settlement balances (100.08 ETH seller)
│   └── phase2_gas_benchmarks.csv       → Verified EVM gas figures passed to Phase 3
└── README.md
```

---

**[→ Phase 3: Stress-testing the economics against real Ethereum gas data](../phase-3-ethereum-onchain-analysis/)**
