SET search_path TO marketplace, public;
\echo Q7.1 Размеры каталога, заказов, позиций и платежей
SELECT (SELECT count(*) FROM products) AS products,
       (SELECT count(*) FROM orders) AS orders,
       (SELECT count(*) FROM order_items) AS order_items,
       (SELECT count(*) FROM payments) AS payments,
       (SELECT count(*) FROM reviews) AS reviews;
DO $$
BEGIN
    IF (SELECT count(*) FROM products) <> 30000 OR (SELECT count(*) FROM orders) <> 20000 THEN
        RAISE EXCEPTION 'Неожиданный размер набора данных';
    END IF;
    IF EXISTS (SELECT 1 FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id)) THEN
        RAISE EXCEPTION 'Найден пустой заказ';
    END IF;
    IF EXISTS (
        SELECT 1 FROM orders o LEFT JOIN payments p USING (order_id)
        LEFT JOIN (SELECT order_id, sum(quantity * unit_price) AS total FROM order_items GROUP BY order_id) i USING (order_id)
        WHERE (o.status = 'paid' AND (p.amount IS NULL OR p.amount IS DISTINCT FROM i.total))
           OR (o.status <> 'paid' AND p.payment_id IS NOT NULL)
    ) THEN
        RAISE EXCEPTION 'Суммы оплаты не совпадают с позициями';
    END IF;
    IF EXISTS (
        SELECT 1 FROM products p LEFT JOIN (
            SELECT product_id, round(avg(rating), 2) AS rating FROM reviews GROUP BY product_id
        ) r USING (product_id)
        WHERE p.avg_rating IS DISTINCT FROM r.rating OR p.attributes = '{}'
    ) THEN
        RAISE EXCEPTION 'Характеристики или рейтинг не заполнены корректно';
    END IF;
    IF (SELECT sum(revenue) FROM daily_revenue) IS DISTINCT FROM (SELECT sum(amount) FROM payments)
       OR (SELECT sum(revenue) FROM seller_revenue) IS DISTINCT FROM (SELECT sum(amount) FROM payments)
       OR (SELECT count(*) FROM catalog) <> (SELECT count(*) FROM products) THEN
        RAISE EXCEPTION 'Представления не согласованы с базовыми таблицами';
    END IF;
END;
$$;
\echo Проверки пройдены: позиции, платежи, рейтинги, JSONB и представления согласованы.
