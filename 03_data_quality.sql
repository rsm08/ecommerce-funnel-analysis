-- Duplicate and missing transaction IDs, average order value
WITH orders AS (
  SELECT ecommerce.transaction_id AS tid, COUNT(*) AS times,
    MAX(ecommerce.purchase_revenue_in_usd) AS revenue
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name = 'purchase'
  GROUP BY tid, user_pseudo_id
)
SELECT SUM(times) AS purchase_events, COUNT(*) AS grouped_rows,
  COUNTIF(tid IS NULL OR tid = '(not set)') AS missing_id_rows,
  SUM(IF(tid != '(not set)', times - 1, 0)) AS extra_duplicates,
  AVG(IF(tid != '(not set)', revenue, NULL)) AS avg_order_value
FROM orders;
