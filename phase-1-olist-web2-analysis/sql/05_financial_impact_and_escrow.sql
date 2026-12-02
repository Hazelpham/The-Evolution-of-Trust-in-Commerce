-- Phase 1 | 05_financial_impact_and_escrow.sql
-- BigQuery Standard SQL | Source: olist_analytics.orders_clean
-- Goal (Q3): Measure GMV/AOV exposed to late delivery and size the Phase 2 Smart Contract Escrow pool.

-- 5.1 Financial exposure: On-Time vs. Late GMV, AOV, and freight cost (BRL)
SELECT
  delivery_status,
  COUNT(*) AS total_orders,
  ROUND(SUM(order_gmv), 2) AS total_gmv_brl,
  ROUND(SUM(order_gmv) * 100.0 / SUM(SUM(order_gmv)) OVER (), 2) AS pct_of_total_gmv,
  ROUND(AVG(order_gmv), 2) AS avg_order_value_brl,
  ROUND(AVG(freight_total), 2) AS avg_freight_brl
FROM `olist_analytics.orders_clean`
WHERE order_gmv IS NOT NULL
GROUP BY delivery_status
ORDER BY total_gmv_brl DESC;


-- 5.2 Smart Contract Escrow trigger sensitivity (delay >= 1d, >= 4d, >= 7d)
-- Benchmarks 100% shipping-fee (freight) automatic refund vs. order volume and trust severity
WITH thresholds AS (
  SELECT 1 AS min_delay_days, 'Trigger >= 1 day late (Strict SLA)' AS policy_tier
  UNION ALL SELECT 4, 'Trigger >= 4 days late (Balanced SLA)'
  UNION ALL SELECT 7, 'Trigger >= 7 days late (Severe Delay Only)'
)
SELECT
  t.policy_tier,
  COUNT(o.order_id) AS eligible_orders,
  ROUND(COUNT(o.order_id) * 100.0 / (SELECT COUNT(*) FROM `olist_analytics.orders_clean`), 2) AS pct_of_all_orders,
  ROUND(SUM(o.order_gmv), 2) AS exposed_gmv_brl,
  ROUND(AVG(o.order_gmv), 2) AS avg_order_value_brl,
  ROUND(SUM(o.freight_total), 2) AS freight_refund_pool_brl,
  ROUND(AVG(o.freight_total), 2) AS avg_freight_refund_brl,
  ROUND(SUM(o.freight_total) * 100.0 / SUM(o.order_gmv), 2) AS refund_pct_of_exposed_gmv,
  ROUND(AVG(o.review_score), 2) AS avg_review_score,
  ROUND(AVG(o.is_one_star) * 100, 2) AS one_star_rate_pct
FROM thresholds t
JOIN `olist_analytics.orders_clean` o
  ON o.delay_days >= t.min_delay_days
WHERE o.order_gmv IS NOT NULL
  AND o.freight_total IS NOT NULL
GROUP BY t.min_delay_days, t.policy_tier
ORDER BY t.min_delay_days;


-- 5.3 Materialize Phase 2 input table: all late orders ready for web3.py Escrow batch simulation
CREATE OR REPLACE TABLE `olist_analytics.escrow_simulation_pool` AS
SELECT
  order_id,
  customer_id,
  customer_state,
  seller_state,
  purchase_date,
  delay_days,
  delay_bucket,
  delay_root_cause,
  order_gmv,
  freight_total,
  review_score
FROM `olist_analytics.orders_clean`
WHERE is_late = 1
  AND order_gmv IS NOT NULL;


-- 5.4 Verify Escrow pool size
SELECT
  COUNT(*) AS escrow_candidate_orders,
  ROUND(SUM(order_gmv), 2) AS escrow_pool_gmv_brl
FROM `olist_analytics.escrow_simulation_pool`;
