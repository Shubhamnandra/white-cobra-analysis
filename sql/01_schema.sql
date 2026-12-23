-- White Cobra sales analysis: tables
-- One row per order. No names, emails, phone numbers or street addresses.
CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY, order_date TEXT, customer_id TEXT, state TEXT,
  payment_method TEXT, financial_status TEXT, fulfilment_status TEXT,
  cancelled INTEGER, channel TEXT, offer_type TEXT,
  subtotal REAL, discount REAL, total REAL, refunded REAL
);
-- One row per product line in an order.
CREATE TABLE order_items (
  order_id INTEGER REFERENCES orders(order_id), product TEXT, category TEXT,
  size TEXT, quantity INTEGER, unit_price REAL, line_total REAL
);
