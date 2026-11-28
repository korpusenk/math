SET search_path TO marketplace, public;

\echo Q2.1 Уникальные цены и доступность
SELECT DISTINCT price AS price_rub, active AS available
FROM products ORDER BY price_rub, available LIMIT 8;

\echo Q2.2 Скобки в комбинированном фильтре
SELECT product_id, name, price FROM products
WHERE active AND (category_id = 4 OR category_id = 5) AND price < 1000
ORDER BY product_id LIMIT 8;

\echo Q2.3 Диапазон, список и шаблон
SELECT product_id, name, price FROM products
WHERE price BETWEEN 700 AND 1400 AND category_id IN (4, 5) AND name ILIKE 'Смартфон%'
ORDER BY product_id LIMIT 8;

\echo Q2.4 Отсутствующие описания
SELECT product_id, name, description FROM products
WHERE description IS NULL ORDER BY product_id LIMIT 8;

\echo Q2.5 Сортировка по цене вверх и по ID вниз
SELECT product_id, name, price FROM products
ORDER BY price ASC, product_id DESC LIMIT 8;

\echo Q2.6 Вторая страница по пять товаров
SELECT product_id, name, price FROM products
ORDER BY price ASC, product_id DESC LIMIT 5 OFFSET 5;
