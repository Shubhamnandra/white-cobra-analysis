# White Cobra sales analysis

A business analysis project on White Cobra, an online fashion label in India. It covers November 2024 to June 2026.

## Questions and findings

| Question | Finding |
| --- | --- |
| Are online orders more reliable than cash on delivery? | Yes. 0.3% were cancelled, against 14.1%. 93.0% were marked fulfilled, against 45.1%. |
| Does that hold inside a single year? | Yes. In 2025, 93.9% of online orders were fulfilled, against 55.0%. |
| Did the brand move beyond its launch hoodie? | Yes. The best seller's share of clothing sales fell from 79.9% to 31.4%. |
| Did baskets grow when the buy-two offer launched? | Yes. Orders with two or more items rose from 1.4% to 40.6% in one quarter. |
| What did that quarter cost? | Net sales grew 2.4 times, but average order value fell 30% and discounts reached 21.5% of sales value. |

## Recommendations

1. Keep a full or part payment upfront on every order.
2. Test the buy-two offer at two prices, and record product cost first.
3. Message past customers at each release. 7.8% came back, and they brought in 13.5% of sales.

## Files

- `index.html`: the one-page case study
- `sql/01_schema.sql`: the two tables
- `sql/02_analysis.sql`: one query per question
- `run_analysis.py`: runs the queries and saves the results
- `results/`: query results as percentages and ratios

Order data is not included, to protect customers and company revenue. To run the queries on your own data, load a SQLite file with the schema above, then run `python run_analysis.py your_file.db`.

## Limits

- "Online" means paid online upfront, in full or in part.
- "Fulfilled" means marked as sent in Shopify. It does not prove delivery, and some early orders may not have been updated.
- Season, new styles and marketing changed along with the offer, so the offer is not the only cause of growth.
- Product costs were not recorded, so profit is not measured.
