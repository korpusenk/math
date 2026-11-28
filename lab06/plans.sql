\echo P1 Выборка по категории и цене
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, name, price FROM products
WHERE category_id = 4 AND price BETWEEN 500 AND 520;

\echo P2 Выручка за один день
EXPLAIN (ANALYZE, BUFFERS)
SELECT sum(i.quantity * i.unit_price)
FROM orders o JOIN order_items i USING (order_id)
WHERE o.status = 'paid'
  AND o.ordered_at >= timestamptz '2025-02-15 00:00+00'
  AND o.ordered_at < timestamptz '2025-02-16 00:00+00';

\echo P3 JSONB: товары ограниченной серии
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, name FROM products WHERE attributes @> '{"edition":"limited"}';
