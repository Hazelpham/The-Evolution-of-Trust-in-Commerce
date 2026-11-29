-- Phase 1 | 04_delay_vs_trust.sql
-- BigQuery Standard SQL | Source: olist_analytics.orders_clean
-- Goal (Q2): Quantify how delivery delays erode customer trust (review scores & 1-star rate).

-- 4.1 Headline trust gap: On-Time/Early vs. Late deliveries
SELECT
  delivery_status,
  COUNT(*) AS reviewed_orders,
  ROUND(AVG(review_score), 2) AS avg_review_score,
  COUNTIF(review_score = 1) AS one_star_orders,
  ROUND(AVG(is_one_star) * 100, 2) AS one_star_rate_pct,
  ROUND(COUNTIF(review_score = 5) * 100.0 / COUNT(*), 2) AS five_star_rate_pct
FROM `olist_analytics.orders_clean`
WHERE review_score IS NOT NULL
GROUP BY delivery_status
ORDER BY avg_review_score DESC;


-- 4.2 Trust erosion by delay severity bucket (pinpoints the trust-collapse threshold)
SELECT
  delay_bucket,
  COUNT(*) AS reviewed_orders,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_reviewed_orders,
  ROUND(AVG(review_score), 2) AS avg_review_score,
  ROUND(AVG(is_one_star) * 100, 2) AS one_star_rate_pct,
  ROUND(COUNTIF(review_score = 5) * 100.0 / COUNT(*), 2) AS five_star_rate_pct
FROM `olist_analytics.orders_clean`
WHERE review_score IS NOT NULL
GROUP BY delay_bucket
ORDER BY CASE delay_bucket
  WHEN 'Early' THEN 1
  WHEN 'On-Time' THEN 2
  WHEN 'Late 1-3d' THEN 3
  WHEN 'Late 4-7d' THEN 4
  ELSE 5
END;


-- 4.3 Share of ALL platform 1-star reviews caused by late deliveries
SELECT
  delivery_status,
  COUNT(*) AS one_star_orders,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS share_of_all_one_star_reviews_pct
FROM `olist_analytics.orders_clean`
WHERE review_score = 1
GROUP BY delivery_status
ORDER BY one_star_orders DESC;


-- 4.4 Granular day-by-day trust cliff (delay_days from -5 to +20) for visualization
SELECT
  delay_days,
  COUNT(*) AS reviewed_orders,
  ROUND(AVG(review_score), 2) AS avg_review_score,
  ROUND(AVG(is_one_star) * 100, 2) AS one_star_rate_pct
FROM `olist_analytics.orders_clean`
WHERE review_score IS NOT NULL
  AND delay_days BETWEEN -5 AND 20
GROUP BY delay_days
ORDER BY delay_days;
