# TODO

## Baseline numbers (2020-11-01 to 2021-01-31)
- Events: 4,295,584
- Users: 270,154
- Days: 92

## Done
- [x] M0: BigQuery setup
- [x] M1: data quality checks and metric definitions (E0-E11)

## Findings so far
- `add_to_cart` tracking is missing or unstable before Nov 26, so the funnel uses Nov 26, 2020 to Jan 31, 2021
- 360,129 sessions in total, no missing session IDs
- About 21% of users have a hidden traffic medium
- Weekend event volume is about 1/3 lower than weekdays (Nov 2020)

## Next
- [ ] M2: build the session funnel and find the biggest drop-off
- [ ] Check which traffic source drove the Nov 3 user spike