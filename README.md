# E-commerce Funnel Analysis: Where Do Shoppers Drop Off?

**Tools:** BigQuery (SQL), Data Studio

## Problem
Where does the store lose the most shoppers, and what should the product team test first?

## Data
Google's public, obfuscated GA4 sample for the Google Merchandise Store: about 4.3M events and 270K users, 1 Nov 2020 to 31 Jan 2021.

## Approach
Built an ordered funnel (view, add to cart, checkout, purchase), compared it by device and by new vs returning users, checked duplicate transactions, and designed an A/B test.

## Findings

| Segment | Viewed | View to cart | View to purchase |
|---|---|---|---|
| All users | 61,252 | 20.5% | 4.7% |
| New | 52,159 | 19.3% | 3.9% |
| Returning | 9,093 | 27.4% | 8.9% |

- The largest drop is between viewing a product and adding it to cart.
- Conversion is similar across devices (4.6% to 4.9%).

## Recommendation
Test a clearer product page for new users. Closing half the view-to-cart gap could mean up to about $30K more revenue over the three months (an upper-side estimate). See [the memo](recommendation_memo.md) for the test plan.

## Dashboard
![Dashboard](dashboard.png)

## Files
- `01_funnel.sql`: health check and funnels
- `02_segments.sql`: device and user type
- `03_data_quality.sql`: duplicates and order value
- `04_dashboard_table.sql`: dashboard source table

## Limitations
Correlation only, possible tracking gaps, holiday-season data, and users are identified by browser or device rather than by person.
