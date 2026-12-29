-- Health check
SELECT MIN(event_date) AS first_date, MAX(event_date) AS last_date,
  COUNT(*) AS total_events, COUNT(DISTINCT user_pseudo_id) AS users,
  COUNTIF(user_pseudo_id IS NULL) AS missing_user_id
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;

-- Events list
SELECT event_name, COUNT(*) AS events, COUNT(DISTINCT user_pseudo_id) AS users
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY event_name ORDER BY users DESC;

-- Ordered funnel: user level
WITH e AS (
  SELECT user_pseudo_id AS uid, event_name AS name,
    event_timestamp AS ts
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name IN ('view_item','add_to_cart','begin_checkout','purchase')
),
v AS (
  SELECT uid, MIN(ts) AS ts
  FROM e WHERE name = 'view_item' GROUP BY uid
),
c AS (
  SELECT uid, MIN(e.ts) AS ts FROM e JOIN v USING (uid)
  WHERE e.name = 'add_to_cart' AND e.ts >= v.ts GROUP BY uid
),
b AS (
  SELECT uid, MIN(e.ts) AS ts FROM e JOIN c USING (uid)
  WHERE e.name = 'begin_checkout' AND e.ts >= c.ts GROUP BY uid
),
p AS (
  SELECT DISTINCT uid FROM e JOIN b USING (uid)
  WHERE e.name = 'purchase' AND e.ts >= b.ts
)
SELECT
  (SELECT COUNT(*) FROM v) AS viewed,
  (SELECT COUNT(*) FROM c) AS added,
  (SELECT COUNT(*) FROM b) AS checkout,
  (SELECT COUNT(*) FROM p) AS purchased;

-- Ordered funnel: session level
WITH e AS (
  SELECT user_pseudo_id AS uid, event_name AS name,
    event_timestamp AS ts,
    (SELECT value.int_value FROM UNNEST(event_params)
     WHERE key = 'ga_session_id') AS sid
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name IN ('view_item','add_to_cart','begin_checkout','purchase')
),
v AS (
  SELECT uid, sid, MIN(ts) AS ts FROM e
  WHERE name = 'view_item' GROUP BY uid, sid
),
c AS (
  SELECT uid, sid, MIN(e.ts) AS ts FROM e JOIN v USING (uid, sid)
  WHERE e.name = 'add_to_cart' AND e.ts >= v.ts GROUP BY uid, sid
),
b AS (
  SELECT uid, sid, MIN(e.ts) AS ts FROM e JOIN c USING (uid, sid)
  WHERE e.name = 'begin_checkout' AND e.ts >= c.ts GROUP BY uid, sid
),
p AS (
  SELECT DISTINCT uid, sid FROM e JOIN b USING (uid, sid)
  WHERE e.name = 'purchase' AND e.ts >= b.ts
)
SELECT
  (SELECT COUNT(*) FROM v) AS viewed,
  (SELECT COUNT(*) FROM c) AS added,
  (SELECT COUNT(*) FROM b) AS checkout,
  (SELECT COUNT(*) FROM p) AS purchased;
