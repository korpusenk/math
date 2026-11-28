\ir attributes.sql
DROP INDEX IF EXISTS ix_products_category_price, ix_orders_paid_ordered_at, ix_products_attributes;
\ir fill_attributes.sql
ANALYZE orders;
ANALYZE order_items;

\echo Q6.1 И JSONB, и текст из одного поля
SELECT product_id, attributes -> 'memory_gb' AS memory_json,
       attributes ->> 'memory_gb' AS memory_text
FROM products WHERE category_id = 4 ORDER BY product_id LIMIT 5;

\echo Q6.2 Включение JSONB-фрагмента
SELECT product_id, name FROM products WHERE attributes @> '{"edition":"limited"}'
ORDER BY product_id LIMIT 5;

\echo === Планы до индексов ===
\ir plans.sql
\ir indexes.sql
\echo === Планы после индексов ===
\ir plans.sql

\echo Q6.3 Цена индексов: 5 повторов вставки одного набора из 30000 строк
CREATE TEMP TABLE insert_control (category_id bigint, price numeric(12,2), attributes jsonb);
CREATE TEMP TABLE insert_indexed (LIKE insert_control);
CREATE INDEX ON insert_indexed (category_id, price);
CREATE INDEX ON insert_indexed USING gin (attributes jsonb_path_ops);
CREATE TEMP TABLE insertion_times (trial integer, with_indexes boolean, elapsed_ms numeric);
DO $$
DECLARE
    trial integer;
    indexed boolean;
    target regclass;
    started timestamptz;
BEGIN
    FOR trial IN 0..5 LOOP
        FOREACH indexed IN ARRAY ARRAY[trial % 2 = 0, trial % 2 <> 0] LOOP
            target := CASE WHEN indexed THEN 'insert_indexed'::regclass ELSE 'insert_control'::regclass END;
            EXECUTE format('TRUNCATE %s', target);
            started := clock_timestamp();
            EXECUTE format('INSERT INTO %s SELECT category_id, price, attributes FROM products', target);
            IF trial > 0 THEN
                INSERT INTO insertion_times VALUES (
                    trial, indexed, extract(epoch FROM clock_timestamp() - started) * 1000
                );
            END IF;
        END LOOP;
    END LOOP;
END;
$$;
SELECT with_indexes, count(*) AS repeats,
       round(percentile_cont(0.5) WITHIN GROUP (ORDER BY elapsed_ms)::numeric, 3) AS median_ms
FROM insertion_times GROUP BY with_indexes ORDER BY with_indexes;
DROP TABLE insert_control, insert_indexed, insertion_times;
