-- Phase 3 | 02_eth_intraday_and_dayofweek_gas.sql
-- BigQuery Standard SQL | Source: bigquery-public-data.crypto_ethereum.blocks
-- Goal (P3-Q2): Identify cheapest UTC hours and days of week to schedule Phase 2 `settleBatch(50)` jobs.

-- 2.1 Intraday gas profile by UTC hour (ranks cheapest scheduling windows vs. peak hour)
WITH hourly AS (
  SELECT
    EXTRACT(HOUR FROM timestamp) AS hour_utc,
    COUNT(*) AS block_count,
    ROUND(AVG(SAFE_DIVIDE(gas_used, gas_limit)) * 100, 2) AS avg_utilization_pct,
    ROUND(AVG(base_fee_per_gas / 1e9), 3) AS avg_base_fee_gwei,
    ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(50)], 3) AS median_base_fee_gwei
  FROM `bigquery-public-data.crypto_ethereum.blocks`
  WHERE timestamp >= TIMESTAMP('2024-01-01')
    AND timestamp < TIMESTAMP('2026-01-01')
    AND base_fee_per_gas IS NOT NULL
  GROUP BY hour_utc
)
SELECT
  hour_utc,
  block_count,
  avg_utilization_pct,
  avg_base_fee_gwei,
  median_base_fee_gwei,
  RANK() OVER (ORDER BY median_base_fee_gwei ASC) AS cheapest_rank,
  ROUND((1 - SAFE_DIVIDE(median_base_fee_gwei, MAX(median_base_fee_gwei) OVER ())) * 100, 1) AS pct_cheaper_than_peak
FROM hourly
ORDER BY hour_utc;


-- 2.2 Day-of-week gas profile (Sunday=1 ... Saturday=7 in BigQuery)
WITH dow AS (
  SELECT
    EXTRACT(DAYOFWEEK FROM timestamp) AS dow_num,
    FORMAT_TIMESTAMP('%A', timestamp) AS day_name,
    COUNT(*) AS block_count,
    ROUND(AVG(base_fee_per_gas / 1e9), 3) AS avg_base_fee_gwei,
    ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(50)], 3) AS median_base_fee_gwei
  FROM `bigquery-public-data.crypto_ethereum.blocks`
  WHERE timestamp >= TIMESTAMP('2024-01-01')
    AND timestamp < TIMESTAMP('2026-01-01')
    AND base_fee_per_gas IS NOT NULL
  GROUP BY dow_num, day_name
)
SELECT
  day_name,
  block_count,
  avg_base_fee_gwei,
  median_base_fee_gwei,
  ROUND((1 - SAFE_DIVIDE(median_base_fee_gwei, MAX(median_base_fee_gwei) OVER ())) * 100, 1) AS pct_cheaper_than_peak_day
FROM dow
ORDER BY dow_num;


-- 2.3 Full 7x24 Day-of-Week x Hour (UTC) matrix (export as `eth_hourly_gas.csv` for Python & future heatmap)
SELECT
  EXTRACT(DAYOFWEEK FROM timestamp) AS dow_num,
  FORMAT_TIMESTAMP('%a', timestamp) AS day_short,
  EXTRACT(HOUR FROM timestamp) AS hour_utc,
  COUNT(*) AS block_count,
  ROUND(AVG(base_fee_per_gas / 1e9), 4) AS avg_base_fee_gwei,
  ROUND(APPROX_QUANTILES(base_fee_per_gas / 1e9, 100)[OFFSET(50)], 4) AS median_base_fee_gwei
FROM `bigquery-public-data.crypto_ethereum.blocks`
WHERE timestamp >= TIMESTAMP('2024-01-01')
  AND timestamp < TIMESTAMP('2026-01-01')
  AND base_fee_per_gas IS NOT NULL
GROUP BY dow_num, day_short, hour_utc
ORDER BY dow_num, hour_utc;
