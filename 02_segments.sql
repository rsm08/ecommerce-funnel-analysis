-- Funnel by device
WITH e AS (
  SELECT user_pseudo_id AS uid, event_name AS name,
    event_timestamp AS ts, device.category AS device
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name IN ('view_item','add_to_cart','begin_checkout','purchase')
),
v AS (
  SELECT uid, MIN(ts) AS ts,
    ARRAY_AGG(device ORDER BY ts LIMIT 1)[OFFSET(0)] AS device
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
SELECT v.device,
  COUNT(*) AS viewed, COUNT(c.uid) AS added,
  COUNT(b.uid) AS checkout, COUNT(p.uid) AS purchased
FROM v
LEFT JOIN c USING (uid)
LEFT JOIN b USING (uid)
LEFT JOIN p USING (uid)
GROUP BY v.device;

-- Funnel by new vs returning
WITH e AS (
  SELECT user_pseudo_id AS uid, event_name AS name,
    event_timestamp AS ts,
    (SELECT value.int_value FROM UNNEST(event_params)
     WHERE key = 'ga_session_number') AS visit_no
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name IN ('view_item','add_to_cart','begin_checkout','purchase')
),
v AS (
  SELECT uid, MIN(ts) AS ts,
    IF(MIN(visit_no) = 1, 'new', 'returning') AS user_type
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
SELECT v.user_type,
  COUNT(*) AS viewed, COUNT(c.uid) AS added,
  COUNT(b.uid) AS checkout, COUNT(p.uid) AS purchased
FROM v
LEFT JOIN c USING (uid)
LEFT JOIN b USING (uid)
LEFT JOIN p USING (uid)
GROUP BY v.user_type;
