# Recommendation: Test a clearer product page for new users

**Data:** Google Merchandise Store GA4 sample, 1 Nov 2020 to 31 Jan 2021

## Why
In a user-level ordered funnel, 19.3% of new users who viewed a product added it to cart, against 27.4% of returning users. View to purchase was 3.9% against 8.9%. Conversion was similar across desktop, mobile and tablet (4.6% to 4.9%).

## Opportunity
If half of the view-to-cart gap closed: about 2,110 more users adding to cart and 430 more buyers. At an average order value of $69.15, that is about $30K over the three months. This is an upper-side estimate: it assumes the extra users buy at the same rate as other new users who add to cart, and one order each.

## A/B test plan
- **Hypothesis:** A clearer "Add to Cart" button and shipping information will raise add-to-cart among new users.
- **Audience:** New users viewing a product page, split 50/50.
- **Primary metric:** View-to-cart rate (baseline 19.3%).
- **Guardrails:** Purchase rate, revenue per user.
- **Sample:** About 6,340 users per group to detect +2 percentage points (95% confidence, 80% power).
- **Duration:** 4 full weeks.
- **Decision rule:** Launch only if view-to-cart rises significantly and guardrails do not drop meaningfully.

## Limitations
- The new vs returning difference is a correlation, not proof of cause.
- Many checkouts have no recorded view and add-to-cart before them, so tracking may have gaps.
- The period includes the holiday season.
- The data has 320 duplicate purchase events. Orders without a transaction ID were left out of the average order value.
