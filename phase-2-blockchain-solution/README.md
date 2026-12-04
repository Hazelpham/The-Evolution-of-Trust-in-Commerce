# 🛠️ Phase 2 — Turning the Refund Rule into Code

### *A Solidity smart-contract escrow that automatically refunds 100% of shipping fees once an order is 4+ days late — benchmarked on real Olist orders*

[← Back to Main Project](../README.md) · [← Phase 1: The Problem](../phase-1-olist-web2-analysis/)

---

## The Story in 30 Seconds

Phase 1 proved that broken delivery promises drive 36.7% of all 1-star reviews — and that buyers penalize seller and carrier delays almost identically past the *+4-day breaking point*.

In Phase 2, I encoded that finding directly into a **Solidity smart contract** (`DeliveryEscrow.sol`) and measured its real Ethereum Virtual Machine (EVM) gas cost:

1. **Zero manual tickets, 100% payout parity.** Replaying 200 real Olist late orders on-chain matched Phase 1's expected shipping-fee refunds with **100% accuracy** and passed **5/5 security & edge-case tests**.
2. **Storage-packed for low gas.** Compressing order storage into 2 EVM slots (`uint80`) keeps `createOrder` at **71,506 gas** and a full single-order refund lifecycle at **123,215 gas**.
3. **Batching cuts settlement gas in half.** Settling 50 orders in one `settleBatch` transaction slashes settlement cost by **50.75%** (from 53,169 down to **26,187 gas/order**) — giving Phase 3 exact on-chain inputs to test Ethereum L1 vs. Layer 2 economics.

---

## Key Numbers

| Metric | Verified Result |
| :--- | :--- |
| 📜 Smart contract deployed | [`DeliveryEscrow.sol`](contracts/DeliveryEscrow.sol) (Solidity `0.8.20`, `paris` EVM) |
| 🚀 One-time contract deployment | 664,822 gas |
| 🛡️ Security & edge-case tests | **5 / 5 PASSED** |
| ✅ Real Olist on-chain payout parity | **100.00%** (200 / 200 exact cent-level matches) |
| ⛽ Single-order refund lifecycle | **123,215 gas** (`createOrder` 71,506 + `settleOrder` 51,708) |
| ⚡ Batch-50 settlement gas / order | **26,187 gas** (**−50.75%** vs. single settlement) |
| 📦 Full lifecycle with Batch-50 | **97,694 gas / order** (−20.7% end-to-end) |

---

## Verification Architecture *(Why Two Environments?)*

To give both **live visual proof** and **zero-setup reproducibility** for reviewers, Phase 2 is verified across two complementary layers using the exact same `DeliveryEscrow.sol` contract:

1. **Local Interactive Proof (`Remix IDE` + `Ganache`):** Demonstrates contract deployment, order creation (`0.10 ETH`, shipping fee `0.02 ETH`), and live 6-day late settlement on a local Ethereum node — showing real block mining, transaction hashes, and automatic wallet balance updates.
2. **Reproducible Batch Simulation (`Google Colab` + `web3.py` + `py-solc-x`):** Compiles `DeliveryEscrow.sol` directly from this repository, executes all 5 security tests, replays 200 real Olist orders, and benchmarks `batch_size = 1 → 50` on an in-memory EVM (`EthereumTesterProvider`) — runnable in one click with zero local setup (and auto-connects to local Ganache if running).

---

## 1. Contract Design & Security (`DeliveryEscrow.sol`)

> Contract: [`contracts/DeliveryEscrow.sol`](contracts/DeliveryEscrow.sol)

```text
Buyer deposits (item + freight) ──▶ DeliveryEscrow.createOrder()
                                              │
                              Oracle reports final delayDays
                                              │
                             ┌────────────────┴────────────────┐
                             │                                 │
                      delayDays < 4                     delayDays >= 4
                             │                                 │
                   100% released to Seller         100% freight refunded to Buyer
                                                   + remainder released to Seller
```

Key engineering choices built into the contract:
- **2-Slot Storage Packing (`uint80`):** Packs `buyer + amount + settled + freightRefunded` into Slot 1 (32/32 bytes) and `seller + freightAmount` into Slot 2 (30/32 bytes), saving ~20,000 `SSTORE` gas on every order vs. a naive 3-slot layout.
- **Checks-Effects-Interactions (CEI):** Marks `o.settled = true` *before* external ETH transfers to prevent reentrancy and double-refunds.
- **Gas-Efficient Guards:** Uses custom errors (`Unauthorized`, `OrderAlreadySettled`, `InvalidAmount`), `immutable oracle`, and `unchecked { ++i; }` inside `settleBatch`.

### Security & Edge-Case Verification (`P2-Q4`)

| Unit Test | Result |
| :--- | :---: |
| 1. Minor delay (`3d < 4d`) → 100% to seller, 0 refund | ✅ PASS |
| 2. Breaking point (`4d >= 4d`) → 100% freight to buyer | ✅ PASS |
| 3. Guard against double settlement (re-calling `settleOrder` reverts) | ✅ PASS |
| 4. Guard against unauthorized caller (non-oracle reverts) | ✅ PASS |
| 5. Guard against invalid / zero amounts (`freight > amount` or `0` reverts) | ✅ PASS |

---

## 2. Live On-Chain Proof (`Ganache` & `Remix IDE`)

A live demo order (`olist_demo_001`) locks **0.10 ETH** in escrow (with **0.02 ETH** shipping fee) from Account 0 (Buyer/Oracle) for Account 1 (Seller), then settles at **6 days late** (`>= 4d`):

- **Block 1:** Contract deployed at `0xb90634aB330AC6F2bB51299eeA8CE736eb8e06C6` (`664,628 gas`)
- **Block 2:** `createOrder` deposits `0.10 ETH` (`71,485 gas`)
- **Block 3:** `settleOrder(orderId, 6)` automatically refunds **0.02 ETH** to Account 0 and releases **0.08 ETH** to Account 1 (`49,281 gas`)

![Ganache Transactions](findings/ganache_transactions.png)

*Ganache Transactions: all 3 blocks mined cleanly with exact gas usage matching the Colab EVM benchmark.*

![Ganache Accounts](findings/ganache_accounts.png)

*Ganache Accounts: Account 1 (Seller) automatically rose from `100.00 ETH` to `100.08 ETH`, while Account 0 received its `0.02 ETH` shipping fee refund automatically.*

<details>
<summary>View Remix IDE Deployed Contract Interface</summary>

![Remix Deployed Contract](findings/remix_deployed_contract.jpg)

</details>

---

## 3. Olist Replay & Batch Gas Benchmarks (`web3.py`)

> Notebook: [`notebooks/01_escrow_simulation.ipynb`](notebooks/01_escrow_simulation.ipynb) · Exported CSV: [`findings/phase2_gas_benchmarks.csv`](findings/phase2_gas_benchmarks.csv)

### Single-Order Lifecycle Gas (`P2-Q1` & `P2-Q2`, 200 Real Olist Orders)

| Scenario | Orders Replayed | Payout Parity | Avg `createOrder` | Avg `settleOrder` | Full Lifecycle |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Late 1–3d *(100% to Seller)* | 100 | 100% | 71,507 gas | 42,090 gas | 113,596 gas |
| **Late ≥ 4d *(Auto-Refund Freight)*** | **100** | **100%** | **71,506 gas** | **51,708 gas** | **123,215 gas** |

*Note: the extra ~9,618 gas on `>= 4d` orders comes from executing the second ETH transfer back to the buyer. On free-shipping orders (`freight = 0`), the contract skips the redundant transfer and drops to 42,251 gas.*

### Batch Settlement Savings (`P2-Q3`, `settleBatch`)

| Batch Size | Total Tx Gas | Settle Gas / Order | Gas Saved vs. Single |
| :---: | :---: | :---: | :---: |
| 1 order | 53,169 | 53,169 | 0.0% |
| 5 orders | 155,709 | 31,142 | −41.4% |
| 10 orders | 283,875 | 28,388 | −46.6% |
| 25 orders | 668,481 | 26,739 | −49.7% |
| **50 orders** | **1,309,359** | **26,187** | **−50.8%** |

💡 **Why it matters:** *Amortizing Ethereum's fixed 21,000 base transaction fee across 50 orders cuts settlement gas in half — reducing the full order lifecycle from **123,215** to **97,694 gas/order**.*

---

## Handoff to Phase 3

Phase 1 showed that **69.8%** of eligible Olist shipping refunds are **≤ R$ 25 (~$5)** (median **R$ 18.44**). Phase 2 now hands off the **exact measured EVM gas footprint** (`findings/phase2_gas_benchmarks.csv`):

- **Single refund lifecycle:** `123,215 gas`
- **Batch-50 refund lifecycle:** `97,694 gas` (`26,187 gas` for settlement alone)

In **Phase 3**, I multiply these exact gas benchmarks by historical **Ethereum on-chain gas prices** (L1 vs. Layer 2) to answer the decisive question: *does blockchain escrow make economic sense for real-world e-commerce micro-refunds?*

```text
phase-2-blockchain-solution/
├── contracts/
│   └── DeliveryEscrow.sol              → 2-slot packed Solidity escrow (100% freight refund at ≥4d)
├── notebooks/
│   └── 01_escrow_simulation.ipynb      → Security tests, 200-order Olist replay & batch gas benchmark
└── findings/
    ├── phase2_gas_benchmarks.csv       → Measured EVM gas inputs handed off to Phase 3
    ├── ganache_transactions.png        → Local Ganache 3-block transaction proof
    ├── ganache_accounts.png            → Automatic buyer refund / seller payout balance proof
    └── remix_deployed_contract.jpg     → Remix IDE deployed contract interface
```

---

**[→ Phase 3: Validating gas economics on Ethereum on-chain data](../phase-3-ethereum-onchain-analysis/)**
