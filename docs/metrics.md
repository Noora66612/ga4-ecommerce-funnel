# Metric definitions

## Data
- Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce`
- Analysis window: Nov 26, 2020 to Jan 31, 2021. `add_to_cart` is missing or unstable before Nov 26.

## Units
- Session (main unit): `user_pseudo_id` + `ga_session_id`. The session ID alone is not unique across users.
- User (secondary): `user_pseudo_id`. Captures shoppers who browse first and buy in a later visit.

## Funnel steps
`view_item` > `add_to_cart` > `begin_checkout` > `add_shipping_info` > `add_payment_info` > `purchase`

A session counts at a step only if it also has every earlier step (closed funnel).

## Conversion rates
- Step conversion = sessions at this step / sessions at the previous step
- Overall conversion = sessions with a purchase / sessions with a product view

## Limitations
- Purchases with a missing earlier event are excluded.
- About 21% of users have a hidden traffic medium.