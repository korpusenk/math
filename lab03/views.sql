SET search_path TO marketplace, public;

CREATE OR REPLACE VIEW catalog AS
SELECT p.product_id, p.name AS product_name, p.price,
       c.name AS category_name, s.name AS seller_name
FROM products p
JOIN categories c USING (category_id)
JOIN sellers s USING (seller_id);

CREATE OR REPLACE VIEW seller_revenue AS
SELECT s.seller_id, s.name AS seller_name,
       count(DISTINCT o.order_id) AS paid_orders,
       sum(i.quantity * i.unit_price) AS revenue
FROM sellers s JOIN products p USING (seller_id)
JOIN order_items i USING (product_id)
JOIN orders o USING (order_id)
WHERE o.status = 'paid'
GROUP BY s.seller_id, s.name;
