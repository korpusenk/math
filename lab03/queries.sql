\ir views.sql

\echo Q3.1 Внутреннее соединение товара, категории и магазина
SELECT * FROM catalog ORDER BY product_id LIMIT 6;

\echo Q3.2 Товары, у которых нет отзывов
SELECT p.product_id, p.name FROM products p
LEFT JOIN reviews r USING (product_id)
WHERE r.review_id IS NULL ORDER BY p.product_id LIMIT 6;

\echo Q3.3 Количество товаров и средняя цена по категориям
SELECT c.name, count(p.product_id) AS products, round(avg(p.price), 2) AS avg_price
FROM categories c LEFT JOIN products p USING (category_id)
GROUP BY c.category_id, c.name ORDER BY c.category_id;

\echo Q3.4 Магазины с выручкой больше 1 млн
SELECT s.seller_id, s.name, sum(i.quantity * i.unit_price) AS revenue
FROM sellers s JOIN products p USING (seller_id)
JOIN order_items i USING (product_id) JOIN orders o USING (order_id)
WHERE o.status = 'paid'
GROUP BY s.seller_id, s.name
HAVING sum(i.quantity * i.unit_price) > 1000000
ORDER BY revenue DESC, s.seller_id LIMIT 6;

\echo Q3.5 Скалярный подзапрос: выше средней цены
SELECT product_id, name, price FROM products
WHERE price > (SELECT avg(price) FROM products) ORDER BY product_id LIMIT 6;

\echo Q3.6 IN: товары дочерних категорий электроники
SELECT product_id, name FROM products
WHERE category_id IN (SELECT category_id FROM categories WHERE parent_id = 1)
ORDER BY product_id LIMIT 6;

\echo Q3.7 EXISTS: у товара есть отзыв на 5
SELECT p.product_id, p.name FROM products p
WHERE EXISTS (SELECT 1 FROM reviews r WHERE r.product_id = p.product_id AND r.rating = 5)
ORDER BY p.product_id LIMIT 6;

\echo Q3.8 CTE: сначала выручка по дням, затем дни выше среднего
WITH daily AS (
    SELECT (o.ordered_at AT TIME ZONE 'UTC')::date AS day,
           sum(i.quantity * i.unit_price) AS revenue
    FROM orders o JOIN order_items i USING (order_id)
    WHERE o.status = 'paid' GROUP BY 1
)
SELECT day, revenue FROM daily WHERE revenue > (SELECT avg(revenue) FROM daily)
ORDER BY day LIMIT 6;

\echo Q3.9 Рекурсивный CTE: дерево категорий
WITH RECURSIVE tree AS (
    SELECT category_id, parent_id, name AS path, 0 AS depth
    FROM categories WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, c.parent_id, t.path || ' / ' || c.name, t.depth + 1
    FROM categories c JOIN tree t ON c.parent_id = t.category_id
)
SELECT depth, path FROM tree ORDER BY path;

\echo Q3.10 Второе представление: выручка продавцов
SELECT * FROM seller_revenue ORDER BY revenue DESC, seller_id LIMIT 6;
