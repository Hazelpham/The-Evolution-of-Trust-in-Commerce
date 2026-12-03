-- Phase 1 | 03_kpi_and_logistics_bottlenecks.sql
-- BigQuery Standard SQL | Source: olist_analytics.orders_clean
-- Goal (Q1): Establish headline logistics KPIs and isolate worst states, routes, months, and root causes.

-- 3.1 Headline logistics KPIs (on cleaned delivered orders)
SELECT
  MIN(purchase_date) AS start_date,
  MAX(purchase_date) AS end_date,
  COUNT(*) AS valid_delivered_orders,
  COUNTIF(is_late = 0) AS on_time_orders,
  COUNTIF(is_late = 1) AS late_orders,
  ROUND(AVG(is_late) * 100, 2) AS late_rate_pct,
  ROUND(AVG(IF(is_late = 1, delay_days, NULL)), 2) AS avg_delay_days_when_late,
  APPROX_QUANTILES(IF(is_late = 1, delay_days, NULL), 100)[OFFSET(50)] AS median_delay_days_when_late,
  APPROX_QUANTILES(IF(is_late = 1, delay_days, NULL), 100)[OFFSET(90)] AS p90_delay_days_when_late,
  MAX(delay_days) AS max_delay_days,
  ROUND(AVG(IF(is_late = 0, total_delivery_days, NULL)), 2) AS avg_delivery_days_on_time,
  ROUND(AVG(IF(is_late = 1, total_delivery_days, NULL)), 2) AS avg_delivery_days_late
FROM `olist_analytics.orders_clean`;


-- 3.2 Monthly late-delivery trend with month-over-month (MoM) change (filter >= 100 orders/month)
WITH monthly AS (
  SELECT
    purchase_month,
    COUNT(*) AS total_orders,
    COUNTIF(is_late = 1) AS late_orders,
    ROUND(AVG(is_late) * 100, 2) AS late_rate_pct,
    ROUND(AVG(IF(is_late = 1, delay_days, NULL)), 2) AS avg_delay_days_when_late
  FROM `olist_analytics.orders_clean`
  GROUP BY purchase_month
  HAVING COUNT(*) >= 100
)
SELECT
  *,
  ROUND(late_rate_pct - LAG(late_rate_pct) OVER (ORDER BY purchase_month), 2) AS mom_change_pp
FROM monthly
ORDER BY purchase_month;


-- 3.3 Worst-performing customer states (>= 200 orders for statistical reliability)
SELECT
  customer_state,
  COUNT(*) AS total_orders,
  COUNTIF(is_late = 1) AS late_orders,
  ROUND(AVG(is_late) * 100, 2) AS late_rate_pct,
  ROUND(AVG(IF(is_late = 1, delay_days, NULL)), 2) AS avg_delay_days_when_late,
  ROUND(AVG(total_delivery_days), 2) AS avg_total_delivery_days
FROM `olist_analytics.orders_clean`
GROUP BY customer_state
HAVING COUNT(*) >= 200
ORDER BY late_rate_pct DESC;


-- 3.4 Same-state vs. cross-state delivery performance + top bottleneck routes
SELECT
  CASE WHEN is_same_state THEN 'Same-State' ELSE 'Cross-State' END AS corridor_type,
  COUNT(*) AS total_orders,
  COUNTIF(is_late = 1) AS late_orders,
  ROUND(AVG(is_late) * 100, 2) AS late_rate_pct,
  ROUND(AVG(total_delivery_days), 2) AS avg_total_delivery_days
FROM `olist_analytics.orders_clean`
WHERE is_same_state IS NOT NULL
GROUP BY corridor_type;

-- Top 15 worst high-volume routes (>= 200 orders)
SELECT
  shipping_route,
  COUNT(*) AS total_orders,
  COUNTIF(is_late = 1) AS late_orders,
  ROUND(AVG(is_late) * 100, 2) AS late_rate_pct,
  ROUND(AVG(IF(is_late = 1, delay_days, NULL)), 2) AS avg_delay_days_when_late
FROM `olist_analytics.orders_clean`
GROUP BY shipping_route
HAVING COUNT(*) >= 200
ORDER BY late_rate_pct DESC
LIMIT 15;


-- 3.5 Root-cause attribution among late orders: Seller handoff delay vs. Carrier transit delay
SELECT
  delay_root_cause,
  COUNT(*) AS late_orders,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_late_orders,
  ROUND(AVG(seller_handoff_days), 2) AS avg_seller_handoff_days,
  ROUND(AVG(carrier_transit_days), 2) AS avg_carrier_transit_days,
  ROUND(AVG(delay_days), 2) AS avg_delay_days
FROM `olist_analytics.orders_clean`
WHERE is_late = 1
GROUP BY delay_root_cause
ORDER BY late_orders DESC;
