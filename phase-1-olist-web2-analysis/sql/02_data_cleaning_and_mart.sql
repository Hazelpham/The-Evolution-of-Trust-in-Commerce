-- Phase 1 | 02_data_cleaning_and_mart.sql
-- BigQuery Standard SQL | Source: olist_raw -> Target: olist_analytics.orders_clean
-- Goal: Clean, deduplicate, type-cast, standardize, and join all 6 raw tables into one order-level analytical mart.

-- 2.1 Create analytics schema to separate cleaned marts from raw tables
CREATE SCHEMA IF NOT EXISTS `olist_analytics`
OPTIONS (location = 'US');


-- 2.2 Build cleaned order-level mart (1 row = 1 valid delivered order)
CREATE OR REPLACE TABLE `olist_analytics.orders_clean` AS

WITH
-- Step 1: Filter noise (delivered orders with valid delivery timestamps only)
orders_base AS (
  SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    DATE(order_purchase_timestamp) AS purchase_date,
    DATE_TRUNC(DATE(order_purchase_timestamp), MONTH) AS purchase_month,
    -- Calendar-day delay: estimated_delivery_date is stored at 00:00:00, so same-day delivery = on-time
    DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_estimated_delivery_date), DAY) AS delay_days,
    DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_purchase_timestamp), DAY) AS total_delivery_days,
    -- Guard against 23 carrier-scan anomalies where delivered_customer_date < delivered_carrier_date
    CASE
      WHEN order_delivered_carrier_date IS NOT NULL
        AND order_delivered_carrier_date >= order_purchase_timestamp
      THEN DATE_DIFF(DATE(order_delivered_carrier_date), DATE(order_purchase_timestamp), DAY)
      ELSE NULL
    END AS seller_handoff_days,
    CASE
      WHEN order_delivered_carrier_date IS NOT NULL
        AND order_delivered_customer_date >= order_delivered_carrier_date
      THEN DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_delivered_carrier_date), DAY)
      ELSE NULL
    END AS carrier_transit_days
  FROM `olist_raw.olist_orders_dataset`
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
    AND order_estimated_delivery_date IS NOT NULL
    AND order_delivered_customer_date >= order_purchase_timestamp
),

-- Step 2: Deduplicate reviews (551 duplicate order_ids in raw) -> keep latest review per order
reviews_dedup AS (
  SELECT
    TRIM(order_id) AS order_id,
    CAST(review_score AS INT64) AS review_score,
    review_creation_date,
    review_answer_timestamp
  FROM (
    SELECT
      *,
      ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY review_answer_timestamp DESC, review_creation_date DESC
      ) AS rn
    FROM `olist_raw.olist_order_reviews_dataset`
    WHERE review_score BETWEEN 1 AND 5
  )
  WHERE rn = 1
),

-- Step 3: Pre-aggregate items to order_id to prevent fan-out on multi-item orders
items_agg AS (
  SELECT
    TRIM(order_id) AS order_id,
    COUNT(*) AS item_count,
    ROUND(CAST(SUM(price) AS NUMERIC), 2) AS items_subtotal,
    ROUND(CAST(SUM(freight_value) AS NUMERIC), 2) AS freight_total,
    ROUND(CAST(SUM(price + freight_value) AS NUMERIC), 2) AS order_gmv,
    MAX(shipping_limit_date) AS max_shipping_limit_date
  FROM `olist_raw.olist_order_items_dataset`
  GROUP BY order_id
),

-- Step 4: Identify primary seller per order (highest-value item) for route analysis
primary_seller AS (
  SELECT
    TRIM(i.order_id) AS order_id,
    TRIM(i.seller_id) AS primary_seller_id,
    UPPER(TRIM(s.seller_state)) AS seller_state
  FROM (
    SELECT
      order_id,
      seller_id,
      ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY price DESC, order_item_id ASC) AS rn
    FROM `olist_raw.olist_order_items_dataset`
  ) i
  LEFT JOIN `olist_raw.olist_sellers_dataset` s
    ON i.seller_id = s.seller_id
  WHERE i.rn = 1
),

-- Step 5: Pre-aggregate payments to order_id (handles split payments & vouchers)
payments_agg AS (
  SELECT
    TRIM(order_id) AS order_id,
    ROUND(CAST(SUM(payment_value) AS NUMERIC), 2) AS total_payment_value,
    COUNT(*) AS payment_records
  FROM `olist_raw.olist_order_payments_dataset`
  GROUP BY order_id
),

-- Step 6: Standardize customer geography
customers_clean AS (
  SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    UPPER(TRIM(customer_state)) AS customer_state,
    TRIM(customer_city) AS customer_city
  FROM `olist_raw.olist_customers_dataset`
)

-- Final join & business-rule standardization
SELECT
  o.order_id,
  o.customer_id,
  c.customer_unique_id,
  c.customer_state,
  ps.seller_state,
  CONCAT(COALESCE(ps.seller_state, 'UNK'), ' -> ', COALESCE(c.customer_state, 'UNK')) AS shipping_route,
  CASE
    WHEN ps.seller_state IS NOT NULL AND c.customer_state IS NOT NULL
    THEN ps.seller_state = c.customer_state
    ELSE NULL
  END AS is_same_state,

  -- Dates & durations
  o.purchase_date,
  o.purchase_month,
  o.total_delivery_days,
  o.seller_handoff_days,
  o.carrier_transit_days,
  o.delay_days,

  -- Standardized delivery classifications
  CASE WHEN o.delay_days > 0 THEN 1 ELSE 0 END AS is_late,
  CASE WHEN o.delay_days > 0 THEN 'Late' ELSE 'On-Time / Early' END AS delivery_status,
  CASE
    WHEN o.delay_days < 0 THEN 'Early'
    WHEN o.delay_days = 0 THEN 'On-Time'
    WHEN o.delay_days BETWEEN 1 AND 3 THEN 'Late 1-3d'
    WHEN o.delay_days BETWEEN 4 AND 7 THEN 'Late 4-7d'
    ELSE 'Late >7d'
  END AS delay_bucket,

  -- Root-cause attribution for late deliveries (seller missed shipping limit vs. carrier transit)
  CASE
    WHEN o.delay_days <= 0 THEN 'On-Time'
    WHEN o.order_delivered_carrier_date IS NULL OR i.max_shipping_limit_date IS NULL THEN 'Unknown'
    WHEN o.order_delivered_carrier_date > i.max_shipping_limit_date THEN 'Seller Handoff Delay'
    ELSE 'Carrier Transit Delay'
  END AS delay_root_cause,

  -- Financial metrics (BRL)
  i.item_count,
  i.items_subtotal,
  i.freight_total,
  i.order_gmv,
  p.total_payment_value,

  -- Trust / Review metrics
  r.review_score,
  CASE WHEN r.review_score = 1 THEN 1 ELSE 0 END AS is_one_star,
  CASE
    WHEN r.review_score IS NULL THEN 'No Review'
    WHEN r.review_score = 1 THEN '1-Star (Detractor)'
    WHEN r.review_score IN (2, 3) THEN '2-3 Star (Passive)'
    ELSE '4-5 Star (Promoter)'
  END AS review_tier

FROM orders_base o
LEFT JOIN customers_clean c ON o.customer_id = c.customer_id
LEFT JOIN items_agg i ON o.order_id = i.order_id
LEFT JOIN primary_seller ps ON o.order_id = ps.order_id
LEFT JOIN payments_agg p ON o.order_id = p.order_id
LEFT JOIN reviews_dedup r ON o.order_id = r.order_id;


-- 2.3 Post-cleaning verification: confirm 1:1 order granularity (0 duplicates)
SELECT
  COUNT(*) AS total_clean_orders,
  COUNT(DISTINCT order_id) AS distinct_orders,
  COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_orders,
  COUNTIF(review_score IS NULL) AS orders_without_review,
  COUNTIF(order_gmv IS NULL) AS orders_without_gmv
FROM `olist_analytics.orders_clean`;
