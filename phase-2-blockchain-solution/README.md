# 🛠️ Phase 2 — Turning a Broken Promise into Code

### *A smart-contract escrow that automatically refunds 100% of shipping fees when a package is 4+ days late*

[← Back to Main Project](../README.md) · [← Phase 1: The Problem](../phase-1-olist-web2-analysis/)

---

## The Idea in 30 Seconds

Phase 1 showed two things: customer trust breaks once an order is *4+ days late*, and buyers punish seller and carrier delays almost identically. Instead of making buyers open support tickets and wait for manual reviews, I built a Solidity smart contract (`DeliveryEscrow.sol`) that acts like an *automated vault*:

- **Arrives under 4 days late:** the contract releases 100% of the payment to the seller.
- **Arrives 4+ days late:** the contract automatically refunds **100% of the shipping fee** (`freight_total`) back to the buyer and pays the item price to the seller — *no ticket, no argument, no waiting*.

I verified the contract in two steps, tested it on 200 real late Olist orders with **100% exact payout accuracy**, and measured the exact *gas* (blockchain computation units) needed so Phase 3 can price it in real dollars.

---

## Why Test Blockchain Escrow Here? *(Bridge from Phase 1)*

Before writing code, a fair question is: *why test a smart contract instead of normal Web2 refunds?* Three real gaps in traditional commerce motivate the experiment:

- **Neutral, pre-committed rules:** In Web2, the marketplace controls both the bank account and the refund decision. With a public smart contract, buyer and seller can inspect the exact payout rule (`delay >= 4d → 100% shipping refund`) *before* paying, and no single party can alter locked funds afterward.
- **Avoiding costly manual disputes:** On card rails, an escalated chargeback costs **$15** non-refundable on Stripe — and up to **$30** if countered and lost *(Stripe dispute pricing)*. That is *4×–8× larger than Olist's $3.69 median shipping refund*, explaining why Web2 support tickets are slow for small claims.
- **Cross-border & multi-party settlement:** Cross-border payments still average **6.36%–6.62%** globally (~9.5% via commercial banks; *World Bank Remittance Prices Worldwide, 2024–2025*). Post-Dencun Layer 2 rollups (*Ethereum EIP-4844*) settle 24/7 for pennies and split payouts atomically between buyer and seller in one call.

*Whether the gas math holds up — and where domestic Web2 rails still beat blockchain — is tested critically in [Phase 3](../phase-3-ethereum-onchain-analysis/) and the [Executive Summary](../conclusion/).*

---

## Key Numbers

| Metric | Verified Result |
| :--- | :--- |
| 🔒 Security & edge-case tests | **8 / 8 passed** *(incl. live reentrancy attack)* |
| 🎯 Payout accuracy (200 real Olist orders) | **100.0%** (200 / 200 exact matches) |
| 🚀 One-time contract deployment | 664,822 gas |
| 📦 Single-order lifecycle (with shipping refund) | 123,215 gas (`71,506` create + `51,708` settle) |
| ⚡ Batch settlement (50 orders in 1 transaction) | **26,187 gas / order** (−50.8% settlement gas) |
| 🌉 Full lifecycle with Batch-50 | **97,694 gas / order** *(benchmark for Phase 3)* |

---

## How I Verified It *(Two Layers)*

To give reviewers both visual proof and a one-click way to reproduce every number, I verified the same [`DeliveryEscrow.sol`](contracts/DeliveryEscrow.sol) contract in two ways:

1. **Local Blockchain Proof (Ganache & Remix IDE):** Compiled the contract (`solc 0.8.20`, `paris` EVM, `optimize=200`), tested its functions in Remix IDE, and ran a real 6-day-late order (`0.10 ETH` total, `0.02 ETH` shipping) on a local Ganache node (`127.0.0.1:7545`) to inspect live blocks and wallet balances.
2. **Reproducible Batch Simulation (Google Colab & `web3.py`):** Pulls `DeliveryEscrow.sol` directly from this repository into a real Ethereum Virtual Machine (`EthereumTesterProvider`), runs all 8 security tests, replays 200 real Olist late orders, and saves [`phase2_gas_benchmarks.csv`](findings/phase2_gas_benchmarks.csv) for Phase 3.

---

## 1. Live Proof on Ganache

> Demo script: [`scripts/ganache_demo.py`](scripts/ganache_demo.py) *(zero external dependencies — pure Python JSON-RPC)*

A sample order (`olist_demo_001`, total `0.10 ETH`, shipping `0.02 ETH`, 6 days late) ran across 3 blocks on local Ganache:

- *Block 1 (`Contract Creation`):* deployed `DeliveryEscrow` at `0xb90634...06C6` (664,628 gas; differs slightly from Colab's 664,822 gas due to compiler metadata hash bytes).
- *Block 2 (`createOrder`):* buyer locked `0.10 ETH` in escrow (71,485 gas).
- *Block 3 (`settleOrder`, 6 days late):* contract refunded `0.02 ETH` to the buyer and paid `0.08 ETH` to the seller (49,281 gas).

*Demo simplification:* the local Ganache script reuses `accounts[0]` as both oracle and buyer for convenience; in production, buyer, seller, and oracle keys must be strictly separated.

![Ganache Transactions](findings/ganache_transactions.png)

After settlement, the seller's wallet rose cleanly from `100.00 ETH` to **`100.08 ETH`**, while the buyer kept the refunded `0.02 ETH` minus local gas (`99.92 ETH`):

![Ganache Settled Accounts](findings/ganache_accounts.png)

---

## 2. Design & Security Checks (P2-Q4)

> Contract: [`contracts/DeliveryEscrow.sol`](contracts/DeliveryEscrow.sol) · Tests: [`01_escrow_simulation.ipynb`](notebooks/01_escrow_simulation.ipynb)

Three small engineering choices keep the contract safe and lean:
- *Storage packing:* fits every order into 2 memory slots (`uint80`) instead of 3 — a theoretical ~20,000-gas `SSTORE` saving per order created.
- *Checks-Effects-Interactions:* marks an order settled *before* sending ETH, blocking reentrancy and double refunds.
- *Custom errors & batch loop:* avoids long revert strings and redundant loop checks inside `settleBatch`.

| Security / Edge-Case Test | Result |
| :--- | :---: |
| Minor delay (`3 days < 4d`) → 100% to seller, 0 refund | ✅ Pass |
| Breaking point (`4 days >= 4d`) → 100% shipping fee to buyer | ✅ Pass |
| Double settlement attempt → blocked | ✅ Pass |
| Unauthorized caller (non-oracle) → blocked | ✅ Pass |
| Invalid or zero amounts (`freight > value` or `0`) → blocked | ✅ Pass |
| Nonexistent order ID (`OrderNotFound`) → blocked | ✅ Pass |
| `settleBatch` empty / mismatched arrays (`ArrayLengthMismatch`) → blocked | ✅ Pass |
| Live reentrancy attack contract → blocked by CEI (`0 ETH` drained) | ✅ Pass |

---

## 3. Olist Replay & Batch Gas Savings (P2-Q1 → P2-Q3)

> Notebook: [`notebooks/01_escrow_simulation.ipynb`](notebooks/01_escrow_simulation.ipynb) · Output: [`findings/phase2_gas_benchmarks.csv`](findings/phase2_gas_benchmarks.csv)

Replaying 200 real Olist late orders (100 at 1–3 days late, 100 at 4+ days late) matched Phase 1 payouts with **100% accuracy**. *Why 200 orders is enough for gas benchmarking:* EVM execution cost for `createOrder` and `settleOrder` is near-deterministic across orders (varying by ~10 gas except rare zero-freight rows), so 100 orders per branch captures the exact per-order gas profile without needing all 6,534 rows on a local EVM.

| Single-Order Scenario | Orders | Avg Create Gas | Avg Settle Gas | Total Lifecycle Gas |
| :--- | :---: | :---: | :---: | :---: |
| Late 1–3d (100% to seller) | 100 | 71,507 | 42,090 | 113,596 |
| **Late ≥ 4d (shipping refunded)** | **100** | **71,506** | **51,708** | **123,215** |

Every Ethereum transaction pays a fixed 21,000 base gas fee. Bundling multiple settlements into one `settleBatch` call shares that base fee and cuts settlement gas *in half*:

| Batch Size | Total Tx Gas | Settle Gas / Order | Saved vs. Single |
| :---: | :---: | :---: | :---: |
| 1 order | 53,169 | 53,169 | 0.0% |
| 5 orders | 155,709 | 31,142 | −41.4% |
| 10 orders | 283,875 | 28,388 | −46.6% |
| 25 orders | 668,481 | 26,739 | −49.7% |
| **50 orders** | **1,309,359** | **26,187** | **−50.8%** |

💡 **Why it matters:** *The contract works technically with zero errors, and batching cuts full-lifecycle gas to ~97.7K gas per order. Phase 3 puts a real dollar sign on that number.*

---

## Known Design Limitations *(Prototype Scope)*

`DeliveryEscrow.sol` is intentionally kept lean as a V1.0 gas benchmark. Moving it to production would require fixing three design trade-offs:

- *No timeout or lost-package escape hatch:* if the oracle never reports delivery — or a package is lost completely — funds remain locked with no buyer-triggered 100% non-delivery refund path. Production escrow needs a deadline timeout (`claimRefundAfterTimeout`).
- *Push-payment griefing in `settleBatch`:* pushing ETH inside a loop means a single reverting recipient contract can cause the entire 50-order batch to revert. Production contracts prevent this with a *pull-payment* (`withdraw()`) pattern.
- *Single-key oracle:* this prototype relies on one immutable `oracle` address; production requires role separation plus a multisig or decentralized oracle network (see the Oracle Problem in [Conclusion](../conclusion/)).

---

## Files & How to Reproduce

- *Colab simulation:* open [`notebooks/01_escrow_simulation.ipynb`](notebooks/01_escrow_simulation.ipynb) in Google Colab (pulls `DeliveryEscrow.sol` from GitHub and reads [`../phase-1-olist-web2-analysis/findings/late_orders_for_escrow.csv`](../phase-1-olist-web2-analysis/findings/late_orders_for_escrow.csv)).
- *Local Ganache proof:* start Ganache on `http://127.0.0.1:7545` and run `python3 phase-2-blockchain-solution/scripts/ganache_demo.py`.

```text
phase-2-blockchain-solution/
├── contracts/
│   └── DeliveryEscrow.sol              → Solidity ^0.8.20 2-slot packed escrow (single + batch)
├── scripts/
│   └── ganache_demo.py                 → Reproducible 3-block local Ganache JSON-RPC demo
├── notebooks/
│   └── 01_escrow_simulation.ipynb      → 8 security tests, 200-order replay & batch gas benchmark
├── findings/
│   ├── ganache_transactions.png        → Live Ganache transaction log (Blocks 1–3)
│   ├── ganache_accounts.png            → Live Ganache settled balances (100.08 ETH seller)
│   └── phase2_gas_benchmarks.csv       → Measured EVM gas passed to Phase 3
└── README.md
```

---

**[→ Phase 3: Can Ethereum handle these refunds in real dollars?](../phase-3-ethereum-onchain-analysis/)**
