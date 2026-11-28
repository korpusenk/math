\ir views.sql

\echo Q4.1 Три вида ранга: одинаковые цены делят ранг
WITH ranked AS (
    SELECT category_id, product_id, price,
           row_number() OVER (PARTITION BY category_id ORDER BY price DESC, product_id) AS row_no,
           rank() OVER (PARTITION BY category_id ORDER BY price DESC) AS rank_no,
           dense_rank() OVER (PARTITION BY category_id ORDER BY price DESC) AS dense_no
    FROM products
)
SELECT * FROM ranked WHERE category_id = 4 ORDER BY row_no LIMIT 36;

\echo Q4.2 Ровно три товара на категорию при наличии хотя бы трёх
WITH ranked AS (
    SELECT category_id, product_id, name, price,
           row_number() OVER (PARTITION BY category_id ORDER BY price DESC, product_id) AS rn
    FROM products
)
SELECT * FROM ranked WHERE rn <= 3 ORDER BY category_id, rn;

\echo Q4.3 Нарастающий итог
SELECT day, revenue, sum(revenue) OVER (
    ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS running_total
FROM daily_revenue ORDER BY day LIMIT 8;

\echo Q4.4 Доля продавца в выручке категории
WITH sales AS (
    SELECT p.category_id, p.seller_id, sum(i.quantity * i.unit_price) AS revenue
    FROM order_items i JOIN orders o USING (order_id) JOIN products p USING (product_id)
    WHERE o.status = 'paid'
    GROUP BY p.category_id, p.seller_id
)
SELECT category_id, seller_id, revenue,
       round(100 * revenue / NULLIF(sum(revenue) OVER (PARTITION BY category_id), 0), 2)
           AS percent_of_category
FROM sales ORDER BY category_id, revenue DESC, seller_id LIMIT 8;

\echo Q4.5 Соседние дни и прирост
WITH nearby AS (
    SELECT day, revenue, lag(revenue) OVER (ORDER BY day) AS previous_revenue,
           lead(revenue) OVER (ORDER BY day) AS next_revenue
    FROM daily_revenue
)
SELECT *, revenue - previous_revenue AS change
FROM nearby ORDER BY day LIMIT 8;

\echo Q4.6 Окно сохраняет каждый товар, группировка требует JOIN обратно
SELECT category_id, product_id, price,
       round(avg(price) OVER (PARTITION BY category_id), 2) AS category_average
FROM products ORDER BY product_id LIMIT 5;

WITH averages AS (
    SELECT category_id, round(avg(price), 2) AS category_average
    FROM products GROUP BY category_id
)
SELECT p.category_id, p.product_id, p.price, a.category_average
FROM products p JOIN averages a USING (category_id)
ORDER BY p.product_id LIMIT 5;
