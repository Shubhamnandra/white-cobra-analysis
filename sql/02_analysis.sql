-- White Cobra sales analysis. SQLite. Window: 1 Nov 2024 to 30 Jun 2026.
-- Cancelled orders are left out of sales, and kept for cancellation rates.
-- name: views
DROP VIEW IF EXISTS o;
CREATE VIEW o AS
SELECT *, strftime('%Y', order_date) || ' Q' || ((strftime('%m', order_date) + 2) / 3) AS quarter
FROM orders
WHERE order_date BETWEEN '2024-11-01' AND '2026-06-30';

DROP VIEW IF EXISTS items;
CREATE VIEW items AS
SELECT i.*, o.quarter, o.cancelled, o.offer_type
FROM order_items i JOIN o ON o.order_id = i.order_id
WHERE i.category NOT IN ('Fees', 'Accessories');   -- clothing only

-- name: q1_payment_reliability
-- Q1. Do online payments lead to more reliable orders than cash on delivery?
SELECT payment_method,
       ROUND(100.0 * AVG(cancelled), 1)                         AS cancelled_pct,
       ROUND(100.0 * AVG(fulfilment_status = 'FULFILLED'), 1)   AS fulfilled_pct
FROM o WHERE payment_method <> 'Other'
GROUP BY payment_method;

-- name: q1b_same_year_check
-- Is that just a change over time? Compare both methods inside 2025 only.
SELECT payment_method,
       ROUND(100.0 * AVG(cancelled), 1)                         AS cancelled_pct,
       ROUND(100.0 * AVG(fulfilment_status = 'FULFILLED'), 1)   AS fulfilled_pct
FROM o WHERE payment_method <> 'Other' AND quarter LIKE '2025%'
GROUP BY payment_method;

-- name: q2_payment_mix
-- Q2. How did the payment mix and cancellations move each quarter?
SELECT quarter,
       ROUND(100.0 * AVG(payment_method = 'Online'), 1) AS online_pct,
       ROUND(100.0 * AVG(cancelled), 1)                 AS cancelled_pct
FROM o GROUP BY quarter ORDER BY quarter;

-- name: q3_category_mix
-- Q3. Did the brand move beyond its launch hoodie?
SELECT quarter, category,
       ROUND(100.0 * SUM(line_total) / SUM(SUM(line_total)) OVER (PARTITION BY quarter), 1) AS sales_share_pct
FROM items WHERE cancelled = 0
GROUP BY quarter, category ORDER BY quarter, category;

-- name: q3b_top_product
-- Share of clothing sales from the single best seller in each quarter.
WITH p AS (
  SELECT quarter, product,
         100.0 * SUM(line_total) / SUM(SUM(line_total)) OVER (PARTITION BY quarter) AS share,
         RANK() OVER (PARTITION BY quarter ORDER BY SUM(line_total) DESC)           AS rnk
  FROM items WHERE cancelled = 0 GROUP BY quarter, product
)
SELECT quarter, product, ROUND(share, 1) AS top_product_share_pct
FROM p WHERE rnk = 1 ORDER BY quarter;

-- name: q4_basket
-- Q4. Did customers buy more per order once the buy-two offer started?
WITH b AS (
  SELECT order_id, quarter, SUM(quantity) AS units
  FROM items WHERE cancelled = 0 GROUP BY order_id, quarter
)
SELECT quarter,
       ROUND(AVG(units), 2)               AS items_per_order,
       ROUND(100.0 * AVG(units >= 2), 1)  AS multi_item_pct
FROM b GROUP BY quarter ORDER BY quarter;

-- name: q5_growth
-- Q5. How did orders and net sales change? Index: 2026 Q1 = 100.
WITH s AS (
  SELECT quarter, COUNT(*) AS orders, SUM(subtotal - refunded) AS net_sales,
         100.0 * SUM(discount) / SUM(subtotal + discount) AS discount_pct,
         SUM(subtotal - refunded) / COUNT(*) AS aov
  FROM o WHERE cancelled = 0 GROUP BY quarter
), base AS (SELECT * FROM s WHERE quarter = '2026 Q1')
SELECT s.quarter,
       ROUND(100.0 * s.orders / base.orders)       AS orders_index,
       ROUND(100.0 * s.net_sales / base.net_sales) AS net_sales_index,
       ROUND(100.0 * s.aov / base.aov)             AS order_value_index,
       ROUND(s.discount_pct, 1)                    AS discount_pct
FROM s, base ORDER BY s.quarter;

-- name: q6_repeat
-- Q6. How many customers came back?
WITH c AS (
  SELECT customer_id, COUNT(*) AS n, SUM(subtotal - refunded) AS spend
  FROM o WHERE cancelled = 0 AND customer_id IS NOT NULL GROUP BY customer_id
)
SELECT ROUND(100.0 * AVG(n > 1), 1) AS repeat_customer_pct,
       ROUND(100.0 * SUM(CASE WHEN n > 1 THEN spend END) / SUM(spend), 1) AS repeat_sales_share_pct
FROM c;

-- name: q7_states
-- Q7. Where do customers live?
SELECT state, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS order_share_pct
FROM o WHERE state IS NOT NULL GROUP BY state ORDER BY COUNT(*) DESC LIMIT 8;
