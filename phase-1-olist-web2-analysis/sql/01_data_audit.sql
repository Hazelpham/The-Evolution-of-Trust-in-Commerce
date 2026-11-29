-- Phase 1 | 01_data_audit.sql
-- BigQuery Standard SQL | Dataset: olist_raw
-- Goal: Profile raw tables (granularity, NULLs, anomalies) to inform cleaning rules in 02_data_cleaning_and_mart.sql

-- 1.1 Granularity audit: verify key uniqueness before joining to prevent fan-out
SELECT 'olist_orders_dataset' AS table_name, COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS distinct_keys, COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows
FROM `olist_raw.olist_orders_dataset`
UNION ALL
SELECT 'olist_order_reviews_dataset', COUNT(*), COUNT(DISTINCT order_id), COUNT(*) - COUNT(DISTINCT order_id)
FROM `olist_raw.olist_order_reviews_dataset`       -- >1 review per order_id -> deduplicate via ROW_NUMBER()
UNION ALL
SELECT 'olist_order_items_dataset', COUNT(*), COUNT(DISTINCT order_id), COUNT(*) - COUNT(DISTINCT order_id)
FROM `olist_raw.olist_order_items_dataset`         -- item-level -> aggregate to order_id before JOIN
UNION ALL
SELECT 'olist_order_payments_dataset', COUNT(*), COUNT(DISTINCT order_id), COUNT(*) - COUNT(DISTINCT order_id)
FROM `olist_raw.olist_order_payments_dataset`      -- payment-level -> SUM(payment_value) per order_id
UNION ALL
SELECT 'olist_customers_dataset', COUNT(*), COUNT(DISTINCT customer_id), COUNT(*) - COUNT(DISTINCT customer_id)
FROM `olist_raw.olist_customers_dataset`
UNION ALL
SELECT 'olist_sellers_dataset', COUNT(*), COUNT(DISTINCT seller_id), COUNT(*) - COUNT(DISTINCT seller_id)
FROM `olist_raw.olist_sellers_dataset`;


-- 1.2 Order status & timestamp completeness: identify non-delivered orders and NULL dates
SELECT
  order_status,
  COUNT(*) AS order_count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
  COUNTIF(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
  COUNTIF(order_delivered_customer_date IS NULL) AS missing_customer_date,
  COUNTIF(order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM `olist_raw.olist_orders_dataset`
GROUP BY order_status
ORDER BY order_count DESC;


-- 1.3 Logic & value anomaly checks: flag impossible timestamps, invalid amounts, or bad scores
SELECT
  'delivered_before_purchase' AS anomaly_check,
  COUNT(*) AS affected_rows
FROM `olist_raw.olist_orders_dataset`
WHERE order_status = 'delivered'
  AND order_delivered_customer_date < order_purchase_timestamp

UNION ALL

SELECT
  'delivered_before_carrier_handoff',
  COUNT(*)
FROM `olist_raw.olist_orders_dataset`
WHERE order_status = 'delivered'
  AND order_delivered_customer_date < order_delivered_carrier_date

UNION ALL

SELECT
  'non_positive_item_price',
  COUNT(*)
FROM `olist_raw.olist_order_items_dataset`
WHERE price <= 0 OR freight_value < 0

UNION ALL

SELECT
  'non_positive_payment_value',
  COUNT(*)
FROM `olist_raw.olist_order_payments_dataset`
WHERE payment_value <= 0

UNION ALL

SELECT
  'review_score_out_of_range',
  COUNT(*)
FROM `olist_raw.olist_order_reviews_dataset`
WHERE review_score NOT BETWEEN 1 AND 5 OR review_score IS NULL;
