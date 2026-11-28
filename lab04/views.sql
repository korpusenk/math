SET search_path TO marketplace, public;

CREATE OR REPLACE VIEW daily_revenue AS
SELECT (o.ordered_at AT TIME ZONE 'UTC')::date AS day,
       sum(i.quantity * i.unit_price) AS revenue
FROM orders o JOIN order_items i USING (order_id)
WHERE o.status = 'paid' GROUP BY 1;
