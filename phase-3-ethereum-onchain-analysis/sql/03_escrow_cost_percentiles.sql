-- Phase 3 | 03_escrow_cost_percentiles.sql
-- BigQuery Standard SQL | Source: bigquery-public-data.crypto_ethereum.blocks
-- Goal: Extract exact Ethereum L1 gas percentiles (P10 -> P99) and price Phase 2's measured DeliveryEscrow gas units.
-- Phase 2 verified gas inputs: Single lifecycle = 123,215 gas | Batch-50 lifecycle = 97,694 gas | Batch-50 settle = 26,187 gas.
-- Phase 1 refund benchmark: Median shipping refund = R$ 18.44 (~$3.69 USD at 5.0 BRL/USD).

WITH
params AS (
  SELECT
    3000.0 AS eth_usd_ref,        -- Reference ETH price (full $2K-$4K sensitivity modeled in Python)
    1.0    AS priority_tip_gwei,  -- Typical EIP-1559 inclusion tip on Ethereum Mainnet
    123215 AS gas_single_full,    -- Phase 2: createOrder (71,506) + settleOrder (51,708)
    97694  AS gas_batch50_full,   -- Phase 2: createOrder (71,506) + settleBatch50 (26,187)
    26187  AS gas_batch50_settle, -- Phase 2: settleBatch50 per-order settlement gas
    3.69   AS p1_median_refund_usd
),
quantiles AS (
  SELECT
    COUNT(*) AS total_blocks,
    MIN(DATE(timestamp)) AS start_date,
    MAX(DATE(timestamp)) AS end_date,
    APPROX_QUANTILES(base_fee_per_gas / 1e9, 100) AS q
  FROM `bigquery-public-data.crypto_ethereum.blocks`
  WHERE timestamp >= TIMESTAMP('2024-01-01')
    AND timestamp < TIMESTAMP('2026-01-01')
    AND base_fee_per_gas IS NOT NULL
),
tiers AS (
  SELECT 'P10 (Very Quiet)' AS gas_regime, q[OFFSET(10)] AS base_fee_gwei, 10 AS pct_rank FROM quantiles
  UNION ALL SELECT 'P25 (Low)',            q[OFFSET(25)], 25 FROM quantiles
  UNION ALL SELECT 'P50 (Median)',         q[OFFSET(50)], 50 FROM quantiles
  UNION ALL SELECT 'P75 (Busy)',           q[OFFSET(75)], 75 FROM quantiles
  UNION ALL SELECT 'P90 (High Congestion)',q[OFFSET(90)], 90 FROM quantiles
  UNION ALL SELECT 'P95 (Spike)',          q[OFFSET(95)], 95 FROM quantiles
  UNION ALL SELECT 'P99 (Extreme Peak)',   q[OFFSET(99)], 99 FROM quantiles
)
SELECT
  t.gas_regime,
  ROUND(t.base_fee_gwei, 3) AS base_fee_gwei,
  ROUND(t.base_fee_gwei + p.priority_tip_gwei, 3) AS effective_gas_gwei,
  -- Full lifecycle USD cost (Single vs. Batch-50) at $3,000 ETH
  ROUND(p.gas_single_full * (t.base_fee_gwei + p.priority_tip_gwei) * 1e-9 * p.eth_usd_ref, 2) AS single_full_usd,
  ROUND(p.gas_batch50_full * (t.base_fee_gwei + p.priority_tip_gwei) * 1e-9 * p.eth_usd_ref, 2) AS batch50_full_usd,
  ROUND(p.gas_batch50_settle * (t.base_fee_gwei + p.priority_tip_gwei) * 1e-9 * p.eth_usd_ref, 2) AS batch50_settle_only_usd,
  -- Gas cost as % of Phase 1 median shipping refund ($3.69)
  ROUND((p.gas_single_full * (t.base_fee_gwei + p.priority_tip_gwei) * 1e-9 * p.eth_usd_ref) / p.p1_median_refund_usd * 100, 1) AS single_pct_of_median_refund,
  ROUND((p.gas_batch50_full * (t.base_fee_gwei + p.priority_tip_gwei) * 1e-9 * p.eth_usd_ref) / p.p1_median_refund_usd * 100, 1) AS batch50_pct_of_median_refund
FROM tiers t
CROSS JOIN params p
ORDER BY t.pct_rank;
