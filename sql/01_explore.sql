-- E0: List all columns and data types
SELECT field_path, data_type
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.INFORMATION_SCHEMA.COLUMN_FIELD_PATHS`
WHERE table_name = 'events_20201201';

-- E1: List all event_params keys, types, and an example value
SELECT
  p.key,
  COUNT(*) AS total,
  COUNTIF(p.value.string_value IS NOT NULL) AS is_string,
  COUNTIF(p.value.int_value IS NOT NULL) AS is_int,
  ANY_VALUE(COALESCE(p.value.string_value, CAST(p.value.int_value AS STRING))) AS example
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201201`,
  UNNEST(event_params) AS p
GROUP BY p.key
ORDER BY total DESC;

-- E2: Dataset overview (events, users, days)
SELECT
  COUNT(*) AS event_count,
  COUNT(DISTINCT user_pseudo_id) AS user_count,
  COUNT(DISTINCT event_date) AS day_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;

-- E3: Number of events by event type
SELECT
  event_name,
  COUNT(*) AS event_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY event_name
ORDER BY event_count DESC;

-- E4: Daily events and users in November 2020
SELECT
  event_date,
  COUNT(*) AS event_count,
  COUNT(DISTINCT user_pseudo_id) AS user_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20201130'
GROUP BY event_date
ORDER BY event_date;
-- Finding: weekend event volume is about 1/3 lower than weekdays; Nov 30 (Cyber Monday) is the peak
-- To check: Nov 3 had the most users but few events per user; which traffic source drove it?

-- E5: Extract the session ID for each event
SELECT
  event_name,
  user_pseudo_id,
  (SELECT value.int_value
   FROM UNNEST(event_params)
   WHERE key = 'ga_session_id') AS session_id
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201201`
LIMIT 10;

-- E6: Count sessions and check missing session IDs
WITH events AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value
     FROM UNNEST(event_params)
     WHERE key = 'ga_session_id') AS session_id
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
)
SELECT
  COUNT(DISTINCT CONCAT(user_pseudo_id, '-', CAST(session_id AS STRING))) AS session_count,
  COUNTIF(session_id IS NULL) AS missing_session_id
FROM events;
-- Finding: 360,129 sessions; no missing session IDs

-- E7: Daily tracking check for key funnel events
SELECT
  event_date,
  COUNTIF(event_name = 'view_item') AS view_item,
  COUNTIF(event_name = 'add_to_cart') AS add_to_cart,
  COUNTIF(event_name = 'purchase') AS purchase
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY event_date
ORDER BY event_date;
-- Finding: add_to_cart is missing or unstable before Nov 26, although purchases happen daily
-- Decision: use Nov 26, 2020 to Jan 31, 2021 for the funnel

-- E8: Number of events by event type in the analysis window
SELECT
  event_name,
  COUNT(*) AS event_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
GROUP BY event_name
ORDER BY event_count DESC;
-- Finding: view_item to add_to_cart is 21.6% in this window, vs 15.2% with the broken tracking period

-- E9: Check missing or hidden values in traffic medium
SELECT
  traffic_source.medium AS medium,
  COUNT(DISTINCT user_pseudo_id) AS user_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
GROUP BY traffic_source.medium
ORDER BY user_count DESC;
-- Finding: about 21% of users have a hidden medium (<Other> or data deleted), so treat channel comparisons with caution

-- E10: Check missing or hidden values in device category
SELECT
  device.category AS device_category,
  COUNT(DISTINCT user_pseudo_id) AS user_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
GROUP BY device_category
ORDER BY user_count DESC;
-- Finding: no hidden values; desktop 58%, mobile 40%, tablet 2%

-- E11: Check missing or hidden values in country (top 10)
SELECT
  geo.country AS country,
  COUNT(DISTINCT user_pseudo_id) AS user_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201126' AND '20210131'
GROUP BY country
ORDER BY user_count DESC
LIMIT 10;
-- Finding: no hidden values in the top 10; the US is the largest market (92,011 users)