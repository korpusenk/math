SET search_path TO marketplace, public;
CREATE TEMP TABLE checkout_demo (
    order_count bigint, item_count bigint, stock_one integer, audit_count bigint
);
INSERT INTO checkout_demo
SELECT (SELECT count(*) FROM orders), (SELECT count(*) FROM order_items),
       (SELECT quantity FROM stock WHERE product_id = 1), (SELECT count(*) FROM price_audit);
CREATE TEMP TABLE demo_order (id bigint);

\echo Q5.1 Успешная транзакция: заказ и позиции сохраняются
BEGIN;
INSERT INTO demo_order SELECT checkout(1, 1, '[{"product_id":1,"quantity":2},{"product_id":2,"quantity":1}]');
COMMIT;
SELECT o.status, count(i.product_id) AS items, d.stock_one - s.quantity AS deducted_from_stock
FROM demo_order b JOIN orders o ON o.order_id = b.id JOIN order_items i USING (order_id)
CROSS JOIN checkout_demo d JOIN stock s ON s.product_id = 1
GROUP BY o.status, d.stock_one, s.quantity;

\echo Q5.2 Нехватка второго товара: первый товар и запись заказа откатываются
BEGIN;
UPDATE products SET price = price + 1 WHERE product_id = 1;
DO $$
DECLARE
    before_orders bigint;
    before_items bigint;
    before_stock integer;
BEGIN
    SELECT count(*) INTO before_orders FROM orders;
    SELECT count(*) INTO before_items FROM order_items;
    SELECT quantity INTO before_stock FROM stock WHERE product_id = 1;
    BEGIN
        PERFORM checkout(1, 1, '[{"product_id":1,"quantity":1},{"product_id":2,"quantity":9999999}]');
        RAISE EXCEPTION 'Ожидалась нехватка товара';
    EXCEPTION WHEN SQLSTATE 'P1002' THEN
        RAISE NOTICE 'Ожидаемая ошибка: %', SQLERRM;
    END;
    IF before_orders <> (SELECT count(*) FROM orders)
       OR before_items <> (SELECT count(*) FROM order_items)
       OR before_stock <> (SELECT quantity FROM stock WHERE product_id = 1) THEN
        RAISE EXCEPTION 'Неатомарный checkout';
    END IF;
END;
$$;
ROLLBACK;
SELECT (SELECT count(*) FROM orders) - order_count AS new_orders,
       (SELECT count(*) FROM order_items) - item_count AS new_items,
       stock_one - (SELECT quantity FROM stock WHERE product_id = 1) AS deducted_from_stock,
       (SELECT count(*) FROM price_audit) - audit_count AS audit_after_rollback
FROM checkout_demo;

\echo Q5.3 Серверная функция выручки за полуоткрытый период
SELECT revenue_for_seller(1, '2025-02-01', '2025-03-01') AS seller_revenue_february;

\echo Q5.4 Аудит изменения цены и пересчёт рейтинга
BEGIN;
UPDATE products SET price = price + 10 WHERE product_id = 1;
SELECT product_id, old_price, new_price FROM price_audit ORDER BY audit_id DESC LIMIT 1;
INSERT INTO reviews (product_id, user_id, rating) VALUES (30000, 1, 5), (30000, 2, 3);
SELECT product_id, avg_rating FROM products WHERE product_id = 30000;
UPDATE reviews SET rating = 1 WHERE product_id = 30000 AND user_id = 1;
SELECT product_id, avg_rating FROM products WHERE product_id = 30000;
DELETE FROM reviews WHERE product_id = 30000;
SELECT product_id, avg_rating FROM products WHERE product_id = 30000;
ROLLBACK;

-- Возвращаем исходное учебное состояние для повторной демонстрации.
BEGIN;
UPDATE stock SET quantity = stock.quantity + i.quantity
FROM order_items i JOIN demo_order b ON b.id = i.order_id
WHERE stock.product_id = i.product_id;
DELETE FROM orders WHERE order_id IN (SELECT id FROM demo_order);
COMMIT;
DROP TABLE demo_order, checkout_demo;
