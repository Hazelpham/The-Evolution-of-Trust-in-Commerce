-- Phase 3 | 01_eth_daily_gas_and_congestion.sql
-- BigQuery Standard SQL | Source: bigquery-public-data.crypto_ethereum.blocks
-- Goal (P3-Q1): Track daily Ethereum L1 base fee, network utilization, moving averages, and monthly regimes (2024-2025).
-- Cost note: Queries partition-pruned `blocks` table only (~200-300 MB scanned, well within 1 TB/month free tier).

-- 1.1 Daily Ethereum L1 gas & congestion series (export result as `eth_daily_gas.csv` for Phase 3 Python notebook)
WITH daily_blocks AS (
  SELECT
    DATE(timestamp) AS block_date,
    COUNT(*) AS block_count,
    SUM(transaction_count) AS total_txs,
    ROUND(AVG(SAFE_DIVIDE(gas_used, gas_limit)) * 100, 2) AS avg_utilization_pct,
    ROUND(AVG(base_fee_per_gas / 1e9), 4) AS avg_base_fee_gwei,
    ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(50)], 4) AS median_base_fee_gwei,
    ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(90)], 4) AS p90_base_fee_gwei
  FROM `bigquery-public-data.crypto_ethereum.blocks`
  WHERE timestamp >= TIMESTAMP('2024-01-01')
    AND timestamp < TIMESTAMP('2026-01-01')
    AND base_fee_per_gas IS NOT NULL
  GROUP BY block_date
)
SELECT
  block_date,
  block_count,
  total_txs,
  avg_utilization_pct,
  avg_base_fee_gwei,
  median_base_fee_gwei,
  p90_base_fee_gwei,
  -- 7-day & 30-day moving averages smooth daily NFT/DeFi volatility spikes
  ROUND(AVG(median_base_fee_gwei) OVER (
    ORDER BY block_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ), 4) AS ma_7d_gwei,
  ROUND(AVG(median_base_fee_gwei) OVER (
    ORDER BY block_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
  ), 4) AS ma_30d_gwei,
  ROUND(median_base_fee_gwei - LAG(median_base_fee_gwei) OVER (ORDER BY block_date), 4) AS dod_change_gwei,
  ROUND(PERCENT_RANK() OVER (ORDER BY median_base_fee_gwei) * 100, 1) AS gas_percentile_rank
FROM daily_blocks
ORDER BY block_date;


-- 1.2 Monthly gas regime summary (compares pre-Dencun Q1 2024 high-gas regime vs. post-Dencun periods)
WITH monthly_blocks AS (
  SELECT
    FORMAT_TIMESTAMP('%Y-%m', timestamp) AS year_month,
    COUNT(*) AS block_count,
    ROUND(AVG(SAFE_DIVIDE(gas_used, gas_limit)) * 100, 2) AS avg_utilization_pct,
    ROUND(AVG(base_fee_per_gas / 1e9), 2) AS avg_base_fee_gwei,
    ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(50)], 2) AS median_base_fee_gwei,
    ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(90)], 2) AS p90_base_fee_gwei
  FROM `bigquery-public-data.crypto_ethereum.blocks`
  WHERE timestamp >= TIMESTAMP('2024-01-01')
    AND timestamp < TIMESTAMP('2026-01-01')
    AND base_fee_per_gas IS NOT NULL
  GROUP BY year_month
)
SELECT
  *,
  ROUND(median_base_fee_gwei - LAG(median_base_fee_gwei) OVER (ORDER BY year_month), 2) AS mom_change_gwei
FROM monthly_blocks
ORDER BY year_month;
